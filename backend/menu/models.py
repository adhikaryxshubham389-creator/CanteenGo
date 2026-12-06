from django.db import models


class FoodCategory(models.Model):
    """Food category model."""
    
    name = models.CharField(max_length=50, unique=True)
    description = models.TextField(blank=True, null=True)
    image = models.ImageField(upload_to='category_images/', blank=True, null=True)
    created_at = models.DateTimeField(auto_now_add=True)
    
    class Meta:
        db_table = 'menu_foodcategory'
        verbose_name = 'Food Category'
        verbose_name_plural = 'Food Categories'
        ordering = ['name']
    
    def __str__(self):
        return self.name


class FoodItem(models.Model):
    """Food item model."""
    
    name = models.CharField(max_length=100)
    description = models.TextField()
    price = models.DecimalField(max_digits=10, decimal_places=2)
    image = models.ImageField(upload_to='food_images/', blank=True, null=True)
    category = models.ForeignKey(
        FoodCategory,
        on_delete=models.CASCADE,
        related_name='foods',
    )
    is_available = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    class Meta:
        db_table = 'menu_fooditem'
        verbose_name = 'Food Item'
        verbose_name_plural = 'Food Items'
        ordering = ['category', 'name']
    
    def __str__(self):
        return f'{self.name} - {self.category.name}'
