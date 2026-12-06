from rest_framework import status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from django.shortcuts import get_object_or_404
from django.db.models import Q

from .models import Order
from .serializers import (
    OrderSerializer,
    OrderCreateSerializer,
    OrderStatusUpdateSerializer,
    CashPaymentUpdateSerializer,
)
from accounts.models import User


@api_view(['GET', 'POST'])
@permission_classes([IsAuthenticated])
def customer_orders(request):
    """List customer orders (GET) or place a new order (POST)."""
    if request.method == 'GET':
        orders = Order.objects.filter(customer=request.user).select_related('customer')
        serializer = OrderSerializer(orders, many=True, context={'request': request})
        return Response(serializer.data, status=status.HTTP_200_OK)
    
    elif request.method == 'POST':
        serializer = OrderCreateSerializer(
            data=request.data, context={'request': request}
        )
        if serializer.is_valid():
            order = serializer.save()
            return Response({
                'success': True,
                'order': OrderSerializer(order, context={'request': request}).data,
                'message': 'Order placed successfully.',
            }, status=status.HTTP_201_CREATED)
        return Response({
            'success': False,
            'message': 'Failed to place order.',
            'errors': serializer.errors,
        }, status=status.HTTP_400_BAD_REQUEST)


@api_view(['GET'])
@permission_classes([IsAuthenticated])
def order_detail(request, order_id):
    """Get a single order by ID."""
    order = get_object_or_404(Order, id=order_id)
    
    # Users can only access their own orders unless staff/admin
    if request.user.role not in ('staff', 'admin') and order.customer != request.user:
        return Response({
            'success': False,
            'message': 'You do not have permission to view this order.',
        }, status=status.HTTP_403_FORBIDDEN)
    
    serializer = OrderSerializer(order, context={'request': request})
    return Response(serializer.data, status=status.HTTP_200_OK)


@api_view(['GET'])
@permission_classes([IsAuthenticated])
def list_staff_orders(request):
    """List all orders for staff/admin."""
    if request.user.role not in ('staff', 'admin'):
        return Response({
            'success': False,
            'message': 'Only staff can view all orders.',
        }, status=status.HTTP_403_FORBIDDEN)
    
    orders = Order.objects.all().select_related('customer')
    serializer = OrderSerializer(orders, many=True, context={'request': request})
    return Response(serializer.data, status=status.HTTP_200_OK)


@api_view(['PATCH'])
@permission_classes([IsAuthenticated])
def update_order_status(request, order_id):
    """Update order status (staff/admin only)."""
    if request.user.role not in ('staff', 'admin'):
        return Response({
            'success': False,
            'message': 'Only staff can update order status.',
        }, status=status.HTTP_403_FORBIDDEN)
    
    order = get_object_or_404(Order, id=order_id)
    serializer = OrderStatusUpdateSerializer(data=request.data)
    
    if serializer.is_valid():
        new_status = serializer.validated_data['status']
        
        # Validate status transitions
        ready_status = 'READY_FOR_DELIVERY' if order.fulfilment_type == 'CAMPUS_DELIVERY' else 'READY_FOR_PICKUP'
        valid_transitions = {
            'RECEIVED': ['PREPARING', 'CANCELLED'],
            'PREPARING': [ready_status, 'CANCELLED'],
            'READY_FOR_PICKUP': ['COLLECTED'],
            'READY_FOR_DELIVERY': ['DELIVERED'],
            'COLLECTED': [],
            'DELIVERED': [],
            'CANCELLED': [],
        }
        
        current_status = order.status
        if new_status not in valid_transitions.get(current_status, []):
            return Response({
                'success': False,
                'message': f'Cannot transition from {current_status} to {new_status}.',
            }, status=status.HTTP_400_BAD_REQUEST)
        
        order.status = new_status
        order.save()
        
        return Response({
            'success': True,
            'order': OrderSerializer(order, context={'request': request}).data,
            'message': f'Order status updated to {new_status}.',
        }, status=status.HTTP_200_OK)
    
    return Response({
        'success': False,
        'message': 'Invalid status.',
        'errors': serializer.errors,
    }, status=status.HTTP_400_BAD_REQUEST)


@api_view(['PATCH'])
@permission_classes([IsAuthenticated])
def update_cash_payment_status(request, order_id):
    """Record cash received by an authorised staff member."""
    if request.user.role not in ('staff', 'admin'):
        return Response({'success': False, 'message': 'Only staff can confirm cash payments.'},
                        status=status.HTTP_403_FORBIDDEN)

    order = get_object_or_404(Order, id=order_id)
    if order.payment_method != 'CASH':
        return Response({'success': False, 'message': 'Online payments must be confirmed by the verified payment gateway.'},
                        status=status.HTTP_400_BAD_REQUEST)
    if order.payment_status == 'PAID':
        return Response({'success': True, 'order': OrderSerializer(order).data, 'message': 'Payment is already marked as paid.'},
                        status=status.HTTP_200_OK)

    serializer = CashPaymentUpdateSerializer(data=request.data)
    if not serializer.is_valid():
        return Response({'success': False, 'errors': serializer.errors},
                        status=status.HTTP_400_BAD_REQUEST)

    order.payment_status = 'PAID'
    order.save(update_fields=['payment_status', 'updated_at'])
    return Response({'success': True, 'order': OrderSerializer(order).data,
                     'message': 'Cash payment recorded.'}, status=status.HTTP_200_OK)
