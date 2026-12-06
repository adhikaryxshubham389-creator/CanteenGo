"""config URL Configuration"""

from django.contrib import admin
from django.urls import path, include
from django.conf import settings
from django.conf.urls.static import static

urlpatterns = [
    path('admin/', admin.site.urls),
    
    # Authentication API
    path('api/auth/', include('accounts.urls')),
    
    # Menu API
    path('api/categories/', include('menu.urls_categories')),
    path('api/foods/', include('menu.urls_foods')),
    
    # Orders API
    path('api/orders/', include('orders.urls_orders')),
    path('api/staff/orders/', include('orders.urls_staff_orders')),
    
    # Admin API
    path('api/admin/', include('orders.urls_admin')),
] + static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)
