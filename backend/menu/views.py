from rest_framework import status, viewsets
from rest_framework.decorators import api_view, permission_classes, action
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.response import Response
from django.shortcuts import get_object_or_404
from django.db.models import Q

from .models import FoodCategory, FoodItem
from .serializers import (
    FoodCategorySerializer,
    FoodItemSerializer,
    FoodItemCreateSerializer,
)
from accounts.models import User


@api_view(['GET'])
@permission_classes([AllowAny])
def list_categories(request):
    """List all food categories."""
    categories = FoodCategory.objects.all()
    serializer = FoodCategorySerializer(categories, many=True)
    return Response(serializer.data, status=status.HTTP_200_OK)


@api_view(['GET'])
@permission_classes([AllowAny])
def list_foods(request):
    """List all food items with optional filtering."""
    foods = FoodItem.objects.all().select_related('category')
    
    # Filter by category
    category_id = request.query_params.get('category')
    if category_id:
        foods = foods.filter(category_id=category_id)
    
    # Search by name or description
    search = request.query_params.get('search')
    if search:
        foods = foods.filter(
            Q(name__icontains=search) | Q(description__icontains=search)
        )
    
    serializer = FoodItemSerializer(
        foods, many=True, context={'request': request}
    )
    return Response(serializer.data, status=status.HTTP_200_OK)


@api_view(['GET'])
@permission_classes([AllowAny])
def food_detail(request, food_id):
    """Get a single food item by ID."""
    food = get_object_or_404(FoodItem, id=food_id)
    serializer = FoodItemSerializer(food, context={'request': request})
    return Response(serializer.data, status=status.HTTP_200_OK)


@api_view(['POST'])
@permission_classes([IsAuthenticated])
def create_food(request):
    """Create a new food item (staff/admin only)."""
    if request.user.role not in ('staff', 'admin'):
        return Response({
            'success': False,
            'message': 'Only staff can create food items.',
        }, status=status.HTTP_403_FORBIDDEN)
    
    serializer = FoodItemCreateSerializer(data=request.data)
    if serializer.is_valid():
        food = serializer.save()
        return Response({
            'success': True,
            'food': FoodItemSerializer(food, context={'request': request}).data,
            'message': 'Food item created successfully.',
        }, status=status.HTTP_201_CREATED)
    return Response({
        'success': False,
        'message': 'Failed to create food item.',
        'errors': serializer.errors,
    }, status=status.HTTP_400_BAD_REQUEST)


@api_view(['PATCH'])
@permission_classes([IsAuthenticated])
def update_food(request, food_id):
    """Update a food item (staff/admin only)."""
    if request.user.role not in ('staff', 'admin'):
        return Response({
            'success': False,
            'message': 'Only staff can update food items.',
        }, status=status.HTTP_403_FORBIDDEN)
    
    food = get_object_or_404(FoodItem, id=food_id)
    serializer = FoodItemCreateSerializer(
        food, data=request.data, partial=True
    )
    if serializer.is_valid():
        food = serializer.save()
        return Response({
            'success': True,
            'food': FoodItemSerializer(food, context={'request': request}).data,
            'message': 'Food item updated successfully.',
        }, status=status.HTTP_200_OK)
    return Response({
        'success': False,
        'message': 'Failed to update food item.',
        'errors': serializer.errors,
    }, status=status.HTTP_400_BAD_REQUEST)


@api_view(['DELETE'])
@permission_classes([IsAuthenticated])
def delete_food(request, food_id):
    """Delete a food item (staff/admin only)."""
    if request.user.role not in ('staff', 'admin'):
        return Response({
            'success': False,
            'message': 'Only staff can delete food items.',
        }, status=status.HTTP_403_FORBIDDEN)
    
    food = get_object_or_404(FoodItem, id=food_id)
    # Deleting a food that appears on an order would cascade-delete the
    # historical order items (OrderItem.food uses on_delete=CASCADE) and
    # corrupt past receipts. Keep the record and let staff mark it
    # unavailable instead.
    if food.order_items.exists():
        return Response({
            'success': False,
            'message': (
                f'{food.name} is part of existing orders and cannot be '
                'deleted. Mark it unavailable instead.'
            ),
        }, status=status.HTTP_400_BAD_REQUEST)
    food.delete()
    return Response({
        'success': True,
        'message': 'Food item deleted successfully.',
    }, status=status.HTTP_200_OK)


@api_view(['GET'])
@permission_classes([AllowAny])
def search_foods(request):
    """Search food items by keyword."""
    search = request.query_params.get('q', '')
    foods = FoodItem.objects.filter(
        Q(name__icontains=search) | Q(description__icontains=search)
    ).select_related('category')
    
    serializer = FoodItemSerializer(
        foods, many=True, context={'request': request}
    )
    return Response(serializer.data, status=status.HTTP_200_OK)
