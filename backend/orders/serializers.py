from rest_framework import serializers
from django.db import transaction
from decimal import Decimal
import uuid

from .models import Order, OrderItem
from menu.models import FoodItem
from accounts.serializers import UserSerializer


class OrderItemSerializer(serializers.ModelSerializer):
    """Serializer for order items."""
    
    food_name = serializers.CharField(source='food.name', read_only=True)
    
    class Meta:
        model = OrderItem
        fields = [
            'id', 'food', 'food_name', 'quantity', 'price', 'subtotal',
        ]
        read_only_fields = ['id', 'food_name', 'price', 'subtotal']


class OrderSerializer(serializers.ModelSerializer):
    """Serializer for orders."""
    
    customer_name = serializers.CharField(
        source='customer.full_name', read_only=True
    )
    items = OrderItemSerializer(many=True, read_only=True)
    
    class Meta:
        model = Order
        fields = [
            'id', 'order_number', 'customer', 'customer_name',
            'total_amount', 'status', 'fulfilment_type', 'delivery_location',
            'payment_method', 'payment_status', 'items', 'created_at', 'updated_at',
        ]
        read_only_fields = [
            'id', 'order_number', 'customer', 'customer_name',
            'total_amount', 'status', 'fulfilment_type', 'delivery_location',
            'payment_method', 'payment_status', 'items', 'created_at', 'updated_at',
        ]


class OrderItemInputSerializer(serializers.Serializer):
    food = serializers.IntegerField(min_value=1)
    quantity = serializers.IntegerField(min_value=1, max_value=100, default=1)


class OrderCreateSerializer(serializers.Serializer):
    """Serializer for creating orders."""

    items = OrderItemInputSerializer(
        many=True, required=True, allow_empty=False, max_length=50
    )
    fulfilment_type = serializers.ChoiceField(choices=['PICKUP', 'CAMPUS_DELIVERY'], default='PICKUP')
    delivery_location = serializers.CharField(required=False, allow_blank=True, max_length=255)
    payment_method = serializers.ChoiceField(choices=['CASH', 'ESEWA'], default='CASH')

    def validate(self, attrs):
        fulfilment = attrs.get('fulfilment_type', 'PICKUP')
        location = (attrs.get('delivery_location') or '').strip()
        if fulfilment == 'CAMPUS_DELIVERY' and not location:
            raise serializers.ValidationError({'delivery_location': 'Enter a delivery location inside the college.'})
        if attrs.get('payment_method') == 'ESEWA':
            raise serializers.ValidationError({'payment_method': 'eSewa is not configured yet. Choose cash until the verified merchant gateway is connected.'})
        if fulfilment == 'PICKUP':
            attrs['delivery_location'] = ''
        else:
            attrs['delivery_location'] = location
        return attrs

    def validate_items(self, value):
        # Merge duplicate lines for the same food so one food can never be
        # charged twice as separate order items with an inflated total.
        merged = {}
        for item in value:
            food_id = item.get('food')
            if not food_id:
                raise serializers.ValidationError('Food ID is required for each item.')
            merged[food_id] = merged.get(food_id, 0) + item.get('quantity', 1)

        normalized = []
        for food_id, quantity in merged.items():
            if quantity > 100:
                raise serializers.ValidationError(
                    f'Quantity for food ID {food_id} cannot exceed 100.'
                )
            try:
                food = FoodItem.objects.get(id=food_id)
            except FoodItem.DoesNotExist:
                raise serializers.ValidationError(
                    f'Food item with ID {food_id} does not exist.'
                )
            if not food.is_available:
                raise serializers.ValidationError(f'{food.name} is not available.')
            normalized.append({'food': food_id, 'quantity': quantity})
        return normalized

    @transaction.atomic
    def create(self, validated_data):
        items_data = validated_data.pop('items')
        fulfilment_type = validated_data.pop('fulfilment_type', 'PICKUP')
        delivery_location = validated_data.pop('delivery_location', '')
        payment_method = validated_data.pop('payment_method', 'CASH')
        customer = self.context['request'].user

        # Calculate total from database prices (never trust client prices).
        total_amount = Decimal('0.00')
        order_items = []

        for item_data in items_data:
            food_id = item_data['food']
            quantity = item_data.get('quantity', 1)
            food = FoodItem.objects.get(id=food_id)
            subtotal = food.price * quantity
            total_amount += subtotal

            order_items.append({
                'food': food,
                'quantity': quantity,
                'price': food.price,
                'subtotal': subtotal,
            })

        if total_amount > Decimal('99999999.99'):
            raise serializers.ValidationError(
                {'items': 'Order total is too large.'}
            )

        # Create the order first, then derive the public token from the
        # database primary key. The PK is unique, so two orders can never
        # receive the same token, even under concurrent requests. A temporary
        # unique value satisfies the unique constraint during the insert.
        order = Order.objects.create(
            order_number=f'TMP-{uuid.uuid4().hex}',
            customer=customer,
            total_amount=total_amount,
            status='RECEIVED',
            fulfilment_type=fulfilment_type,
            delivery_location=delivery_location,
            payment_method=payment_method,
            payment_status='PENDING',
        )

        token = f'CG-{order.id:04d}'
        if Order.objects.exclude(pk=order.pk).filter(order_number=token).exists():
            token = f'CG-{order.id:04d}-{uuid.uuid4().hex[:4].upper()}'
        order.order_number = token
        order.save(update_fields=['order_number'])

        # Create order items
        for item_data in order_items:
            OrderItem.objects.create(
                order=order,
                food=item_data['food'],
                quantity=item_data['quantity'],
                price=item_data['price'],
                subtotal=item_data['subtotal'],
            )

        return order


class OrderStatusUpdateSerializer(serializers.Serializer):
    """Serializer for updating order status."""
    
    status = serializers.ChoiceField(
        choices=[
            ('RECEIVED', 'Received'),
            ('PREPARING', 'Preparing'),
            ('READY_FOR_PICKUP', 'Ready for Pickup'),
            ('READY_FOR_DELIVERY', 'Ready for Delivery'),
            ('COLLECTED', 'Collected'),
            ('DELIVERED', 'Delivered'),
            ('CANCELLED', 'Cancelled'),
        ]
    )


class CashPaymentUpdateSerializer(serializers.Serializer):
    payment_status = serializers.ChoiceField(choices=['PAID'])
