from django.urls import path
from . import views

urlpatterns = [
    path('', views.list_foods, name='list_foods'),
    path('<int:food_id>/', views.food_detail, name='food_detail'),
    path('create/', views.create_food, name='create_food'),
    path('<int:food_id>/update/', views.update_food, name='update_food'),
    path('<int:food_id>/delete/', views.delete_food, name='delete_food'),
    path('search/', views.search_foods, name='search_foods'),
]
