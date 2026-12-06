from django.urls import path
from . import views

urlpatterns = [
    # Admin endpoints re-use staff order views
    path('orders/', views.list_staff_orders, name='admin_list_orders'),
]
