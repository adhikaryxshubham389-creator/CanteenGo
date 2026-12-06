import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:canteengomain/providers/food_provider.dart';
import 'package:canteengomain/providers/cart_provider.dart';
import 'package:canteengomain/core/constants/app_constants.dart';
import 'package:canteengomain/widgets/food_card.dart';
import 'package:canteengomain/widgets/cart_icon_button.dart';
import 'package:canteengomain/widgets/custom_textfield.dart';
import 'package:canteengomain/widgets/loading_widget.dart';
import 'package:canteengomain/widgets/empty_state.dart';
import 'package:canteengomain/navigation/app_routes.dart';

/// Food menu screen with categories and filtering
class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FoodProvider>().initialize();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text('Menu'),
        actions: const [
          CartIconButton(),
          SizedBox(width: 8),
        ],
      ),
      body: Consumer<FoodProvider>(
        builder: (context, foodProvider, child) {
          if (foodProvider.isLoading && foodProvider.foods.isEmpty) {
            return const LoadingWidget(message: 'Loading menu...');
          }

          if (foodProvider.errorMessage != null &&
              foodProvider.foods.isEmpty) {
            return EmptyState(
              icon: Icons.cloud_off_outlined,
              title: 'Could not load menu',
              subtitle: foodProvider.errorMessage!,
              buttonText: 'Retry',
              onButtonPressed: () => foodProvider.initialize(),
            );
          }

          return Column(
            children: [
              // Search bar
              Padding(
                padding: const EdgeInsets.all(16),
                child: CustomTextField(
                  controller: _searchController,
                  hint: 'Search food items...',
                  prefixIcon: Icons.search,
                  onChanged: (value) {
                    foodProvider.searchFoods(value);
                  },
                ),
              ),
              // Categories
              if (foodProvider.categories.isNotEmpty)
                SizedBox(
                  height: 50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: foodProvider.categories.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return _buildCategoryChip(
                          'All',
                          foodProvider.selectedCategory == null,
                          onTap: () {
                            _searchController.clear();
                            foodProvider.selectCategory(null);
                          },
                        );
                      }
                      final category = foodProvider.categories[index - 1];
                      return _buildCategoryChip(
                        category.name,
                        foodProvider.selectedCategory?.id == category.id,
                        onTap: () {
                          _searchController.clear();
                          foodProvider.selectCategory(category);
                        },
                      );
                    },
                  ),
                ),
              // Food list
              Expanded(
                child: foodProvider.filteredFoods.isEmpty
                    ? const EmptyState(
                        icon: Icons.restaurant_outlined,
                        title: 'No food found',
                        subtitle:
                            'Try adjusting your search or category filter.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: foodProvider.filteredFoods.length,
                        itemBuilder: (context, index) {
                          final food = foodProvider.filteredFoods[index];
                          return FoodCard(
                            food: food,
                            onTap: () {
                              Navigator.of(context).pushNamed(
                                AppRoutes.foodDetails,
                                arguments: food,
                              );
                            },
                            onAddToCart: () {
                              context.read<CartProvider>().addItem(food);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${food.name} added to cart',
                                  ),
                                  backgroundColor: AppConstants.successColor,
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                            showAddButton: true,
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCategoryChip(
    String name,
    bool isSelected, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppConstants.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppConstants.primaryColor
                : AppConstants.dividerColor,
          ),
        ),
        child: Center(
          child: Text(
            name,
            style: TextStyle(
              color: isSelected ? Colors.white : AppConstants.textPrimaryColor,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              fontFamily: 'Poppins',
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
