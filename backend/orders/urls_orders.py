from django.urls import path
from . import views

urlpatterns = [
    path('', views.customer_orders, name='customer_orders'),
    path('<int:order_id>/', views.order_detail, name='order_detail'),
]
