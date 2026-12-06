from django.urls import path
from . import views

urlpatterns = [
    path('', views.list_staff_orders, name='list_staff_orders'),
    path('<int:order_id>/status/', views.update_order_status, name='update_order_status'),
    path('<int:order_id>/payment/', views.update_cash_payment_status, name='update_cash_payment_status'),
]
