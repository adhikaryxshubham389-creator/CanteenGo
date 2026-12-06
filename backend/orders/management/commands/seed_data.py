from django.core.management.base import BaseCommand
from menu.models import FoodCategory, FoodItem


class Command(BaseCommand):
    help = 'Seed the database with initial categories and food items'

    def handle(self, *args, **options):
        self.stdout.write('Seeding data...')

        # Categories
        categories_data = [
            {'name': 'Momo', 'description': 'Steamed and fried dumplings'},
            {'name': 'Snacks', 'description': 'Quick snacks and street food'},
            {'name': 'Meals', 'description': 'Full meals and rice dishes'},
            {'name': 'Noodles', 'description': 'Noodle dishes'},
            {'name': 'Fast Food', 'description': 'Burgers, fries, and sandwiches'},
            {'name': 'Drinks', 'description': 'Tea, coffee, and cold drinks'},
        ]

        categories = {}
        for cat_data in categories_data:
            category, created = FoodCategory.objects.get_or_create(
                name=cat_data['name'],
                defaults={'description': cat_data['description'], 'image': f"category_images/{cat_data['name'].lower().replace(' ', '_')}.jpg"},
            )
            categories[cat_data['name']] = category
            if created:
                self.stdout.write(f'  Created category: {category.name}')

        # Food items
        foods_data = [
            # Momo
            {'name': 'Veg Momo', 'description': 'Steamed vegetable dumplings served with spicy sauce', 'price': 100.00, 'category': 'Momo', 'is_available': True, 'image': 'food_images/veg_momo.jpg'},
            {'name': 'Chicken Momo', 'description': 'Steamed chicken dumplings served with spicy sauce', 'price': 150.00, 'category': 'Momo', 'is_available': True, 'image': 'food_images/chicken_momo.jpg'},
            {'name': 'Buff Momo', 'description': 'Steamed buffalo meat dumplings served with spicy sauce', 'price': 140.00, 'category': 'Momo', 'is_available': True, 'image': 'food_images/buff_momo.jpg'},
            {'name': 'Fried Momo', 'description': 'Deep-fried dumplings with spicy dipping sauce', 'price': 120.00, 'category': 'Momo', 'is_available': True, 'image': 'food_images/fried_momo.jpg'},
            {'name': 'C Momo', 'description': 'Chili momo with spicy gravy', 'price': 160.00, 'category': 'Momo', 'is_available': True, 'image': 'food_images/c_momo.jpg'},
            # Snacks
            {'name': 'Samosa', 'description': 'Crispy fried pastry with spiced potato filling', 'price': 30.00, 'category': 'Snacks', 'is_available': True, 'image': 'food_images/samosa.jpg'},
            {'name': 'Chatpate', 'description': 'Spicy puffed rice snack with vegetables', 'price': 50.00, 'category': 'Snacks', 'is_available': True, 'image': 'food_images/chatpate.jpg'},
            {'name': 'Pani Puri', 'description': 'Hollow crispy puri with spicy tamarind water', 'price': 60.00, 'category': 'Snacks', 'is_available': True, 'image': 'food_images/pani_puri.jpg'},
            {'name': 'Wai Wai Sadheko', 'description': 'Spicy instant noodle salad', 'price': 60.00, 'category': 'Snacks', 'is_available': True, 'image': 'food_images/wai_wai_sadheko.jpg'},
            {'name': 'Spring Roll', 'description': 'Crispy vegetable spring rolls with dipping sauce', 'price': 80.00, 'category': 'Snacks', 'is_available': True, 'image': 'food_images/spring_roll.jpg'},
            # Meals
            {'name': 'Dal Bhat', 'description': 'Traditional Nepali meal with rice, lentils, and vegetables', 'price': 120.00, 'category': 'Meals', 'is_available': True, 'image': 'food_images/dal_bhat.jpg'},
            {'name': 'Chicken Chowmein', 'description': 'Stir-fried noodles with chicken and vegetables', 'price': 120.00, 'category': 'Meals', 'is_available': True, 'image': 'food_images/chicken_chowmein.jpg'},
            {'name': 'Veg Chowmein', 'description': 'Stir-fried noodles with mixed vegetables', 'price': 100.00, 'category': 'Meals', 'is_available': True, 'image': 'food_images/veg_chowmein.jpg'},
            {'name': 'Fried Rice', 'description': 'Seasoned fried rice with vegetables', 'price': 90.00, 'category': 'Meals', 'is_available': True, 'image': 'food_images/fried_rice.jpg'},
            {'name': 'Chicken Fried Rice', 'description': 'Fried rice with chicken pieces', 'price': 120.00, 'category': 'Meals', 'is_available': True, 'image': 'food_images/chicken_fried_rice.jpg'},
            # Fast Food
            {'name': 'Chicken Burger', 'description': 'Grilled chicken burger with lettuce and mayo', 'price': 150.00, 'category': 'Fast Food', 'is_available': True, 'image': 'food_images/chicken_burger.jpg'},
            {'name': 'Veg Burger', 'description': 'Vegetable patty burger with lettuce and mayo', 'price': 120.00, 'category': 'Fast Food', 'is_available': True, 'image': 'food_images/veg_burger.jpg'},
            {'name': 'French Fries', 'description': 'Crispy golden french fries', 'price': 80.00, 'category': 'Fast Food', 'is_available': True, 'image': 'food_images/french_fries.jpg'},
            {'name': 'Sandwich', 'description': 'Grilled vegetable sandwich', 'price': 90.00, 'category': 'Fast Food', 'is_available': True, 'image': 'food_images/sandwich.jpg'},
            # Drinks
            {'name': 'Milk Tea', 'description': 'Traditional Nepali milk tea', 'price': 25.00, 'category': 'Drinks', 'is_available': True, 'image': 'food_images/milk_tea.jpg'},
            {'name': 'Black Tea', 'description': 'Plain black tea', 'price': 15.00, 'category': 'Drinks', 'is_available': True, 'image': 'food_images/black_tea.jpg'},
            {'name': 'Coffee', 'description': 'Hot coffee', 'price': 40.00, 'category': 'Drinks', 'is_available': True, 'image': 'food_images/coffee.jpg'},
            {'name': 'Cold Drinks', 'description': 'Bottled cold drinks', 'price': 40.00, 'category': 'Drinks', 'is_available': True, 'image': 'food_images/cold_drinks.jpg'},
            {'name': 'Lemon Soda', 'description': 'Fresh lemon soda', 'price': 50.00, 'category': 'Drinks', 'is_available': True, 'image': 'food_images/lemon_soda.jpg'},
        ]

        for food_data in foods_data:
            category = categories[food_data['category']]
            food, created = FoodItem.objects.get_or_create(
                name=food_data['name'],
                defaults={
                    'description': food_data['description'],
                    'price': food_data['price'],
                    'category': category,
                    'is_available': food_data['is_available'],
                    'image': food_data.get('image', ''),
                },
            )
            if not food.image and food_data.get('image'):
                food.image = food_data['image']; food.save(update_fields=['image'])
            if created:
                self.stdout.write(f'  Created food: {food.name}')

        self.stdout.write(
            self.style.SUCCESS('Database seeded successfully!')
        )
