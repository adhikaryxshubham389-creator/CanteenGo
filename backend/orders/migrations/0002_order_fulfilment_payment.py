from django.db import migrations, models


class Migration(migrations.Migration):
    dependencies = [('orders', '0001_initial')]

    operations = [
        migrations.AddField(
            model_name='order', name='fulfilment_type',
            field=models.CharField(choices=[('PICKUP', 'Pickup at canteen'), ('CAMPUS_DELIVERY', 'Delivery within college')], default='PICKUP', max_length=20),
        ),
        migrations.AddField(
            model_name='order', name='delivery_location',
            field=models.CharField(blank=True, default='', max_length=255),
        ),
        migrations.AddField(
            model_name='order', name='payment_method',
            field=models.CharField(choices=[('CASH', 'Cash'), ('ESEWA', 'eSewa')], default='CASH', max_length=10),
        ),
        migrations.AddField(
            model_name='order', name='payment_status',
            field=models.CharField(choices=[('PENDING', 'Pending'), ('PAID', 'Paid'), ('FAILED', 'Failed')], default='PENDING', max_length=10),
        ),
        migrations.AlterField(
            model_name='order', name='status',
            field=models.CharField(choices=[('RECEIVED', 'Received'), ('PREPARING', 'Preparing'), ('READY_FOR_PICKUP', 'Ready for Pickup'), ('READY_FOR_DELIVERY', 'Ready for Delivery'), ('COLLECTED', 'Collected'), ('DELIVERED', 'Delivered'), ('CANCELLED', 'Cancelled')], default='RECEIVED', max_length=24),
        ),
    ]
