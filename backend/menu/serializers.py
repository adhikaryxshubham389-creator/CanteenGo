from rest_framework import serializers
from .models import FoodCategory, FoodItem


class FoodCategorySerializer(serializers.ModelSerializer):
    """Serializer for food categories."""
    
    class Meta:
        model = FoodCategory
        fields = ['id', 'name', 'description', 'image', 'created_at']


class FoodItemSerializer(serializers.ModelSerializer):
    """Serializer for food items."""
    
    category_name = serializers.CharField(source='category.name', read_only=True)
    image_url = serializers.SerializerMethodField()
    
    class Meta:
        model = FoodItem
        fields = [
            'id', 'name', 'description', 'price', 'image',
            'image_url', 'category', 'category_name',
            'is_available', 'created_at', 'updated_at',
        ]
        read_only_fields = ['id', 'created_at', 'updated_at', 'category_name']
    
    def get_image_url(self, obj):
        if obj.image:
            request = self.context.get('request')
            if request:
                return request.build_absolute_uri(obj.image.url)
            return obj.image.url
        return None


class FoodItemCreateSerializer(serializers.ModelSerializer):
    """Serializer for creating/updating food items (staff/admin)."""
    
    class Meta:
        model = FoodItem
        fields = [
            'name', 'description', 'price', 'image',
            'category', 'is_available',
        ]
