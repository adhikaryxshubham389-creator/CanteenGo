from django.contrib import admin, messages
from .models import FoodCategory, FoodItem


@admin.register(FoodCategory)
class FoodCategoryAdmin(admin.ModelAdmin):
    list_display = ['name', 'created_at']
    search_fields = ['name']

    def delete_model(self, request, obj):
        if obj.foods.exists():
            self.message_user(
                request,
                f'"{obj.name}" still has food items. Delete or move them first.',
                messages.ERROR,
            )
            return
        super().delete_model(request, obj)

    def delete_queryset(self, request, queryset):
        for obj in queryset:
            if obj.foods.exists():
                self.message_user(
                    request,
                    f'"{obj.name}" still has food items and was not deleted.',
                    messages.ERROR,
                )
            else:
                obj.delete()


@admin.register(FoodItem)
class FoodItemAdmin(admin.ModelAdmin):
    list_display = ['name', 'category', 'price', 'is_available', 'created_at']
    list_filter = ['category', 'is_available', 'created_at']
    search_fields = ['name', 'description']
    list_editable = ['is_available', 'price']

    def delete_model(self, request, obj):
        if obj.order_items.exists():
            self.message_user(
                request,
                f'"{obj.name}" is part of existing orders and cannot be '
                'deleted. Mark it unavailable instead.',
                messages.ERROR,
            )
            return
        super().delete_model(request, obj)

    def delete_queryset(self, request, queryset):
        for obj in queryset:
            if obj.order_items.exists():
                self.message_user(
                    request,
                    f'"{obj.name}" is part of existing orders and was not deleted.',
                    messages.ERROR,
                )
            else:
                obj.delete()
