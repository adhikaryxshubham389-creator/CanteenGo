from django.db import models
from django.conf import settings
from menu.models import FoodItem


class Order(models.Model):
    """Order model."""
    
    STATUS_CHOICES = [
        ('RECEIVED', 'Received'),
        ('PREPARING', 'Preparing'),
        ('READY_FOR_PICKUP', 'Ready for Pickup'),
        ('READY_FOR_DELIVERY', 'Ready for Delivery'),
        ('COLLECTED', 'Collected'),
        ('DELIVERED', 'Delivered'),
        ('CANCELLED', 'Cancelled'),
    ]
    FULFILMENT_CHOICES = [
        ('PICKUP', 'Pickup at canteen'),
        ('CAMPUS_DELIVERY', 'Delivery within college'),
    ]
    PAYMENT_METHOD_CHOICES = [
        ('CASH', 'Cash'),
        ('ESEWA', 'eSewa'),
    ]
    PAYMENT_STATUS_CHOICES = [
        ('PENDING', 'Pending'),
        ('PAID', 'Paid'),
        ('FAILED', 'Failed'),
    ]
    
    order_number = models.CharField(max_length=20, unique=True)
    customer = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='orders',
    )
    total_amount = models.DecimalField(max_digits=10, decimal_places=2)
    status = models.CharField(
        max_length=24,
        choices=STATUS_CHOICES,
        default='RECEIVED',
    )
    fulfilment_type = models.CharField(
        max_length=20, choices=FULFILMENT_CHOICES, default='PICKUP'
    )
    delivery_location = models.CharField(max_length=255, blank=True, default='')
    payment_method = models.CharField(
        max_length=10, choices=PAYMENT_METHOD_CHOICES, default='CASH'
    )
    payment_status = models.CharField(
        max_length=10, choices=PAYMENT_STATUS_CHOICES, default='PENDING'
    )
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    class Meta:
        db_table = 'orders_order'
        verbose_name = 'Order'
        verbose_name_plural = 'Orders'
        ordering = ['-created_at']
    
    def __str__(self):
        return f'{self.order_number} - {self.customer.full_name}'


class OrderItem(models.Model):
    """Order item model."""
    
    order = models.ForeignKey(
        Order,
        on_delete=models.CASCADE,
        related_name='items',
    )
    food = models.ForeignKey(
        FoodItem,
        on_delete=models.CASCADE,
        related_name='order_items',
    )
    quantity = models.PositiveIntegerField(default=1)
    price = models.DecimalField(max_digits=10, decimal_places=2)
    subtotal = models.DecimalField(max_digits=10, decimal_places=2)
    
    class Meta:
        db_table = 'orders_orderitem'
        verbose_name = 'Order Item'
        verbose_name_plural = 'Order Items'
    
    def __str__(self):
        return f'{self.food.name} x {self.quantity}'
    
    def save(self, *args, **kwargs):
        # Calculate subtotal
        self.subtotal = self.price * self.quantity
        super().save(*args, **kwargs)
