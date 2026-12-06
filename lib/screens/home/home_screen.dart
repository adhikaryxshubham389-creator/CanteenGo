import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:canteengomain/providers/auth_provider.dart';
import 'package:canteengomain/providers/food_provider.dart';
import 'package:canteengomain/models/food_model.dart';
import 'package:canteengomain/core/constants/app_constants.dart';
import 'package:canteengomain/core/utils/currency_formatter.dart';
import 'package:canteengomain/widgets/cart_icon_button.dart';
import 'package:canteengomain/widgets/custom_button.dart';
import 'package:canteengomain/widgets/custom_textfield.dart';
import 'package:canteengomain/widgets/loading_widget.dart';
import 'package:canteengomain/widgets/empty_state.dart';
import 'package:canteengomain/widgets/food_image.dart';
import 'package:canteengomain/navigation/app_routes.dart';

/// Customer home screen
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),
            const SizedBox(height: 16),
            // Search bar
            _buildSearchBar(),
            const SizedBox(height: 16),
            // Categories
            _buildCategories(),
            const SizedBox(height: 16),
            // Food sections
            Expanded(
              child: Consumer<FoodProvider>(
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

                  if (foodProvider.filteredFoods.isEmpty) {
                    return const EmptyState(
                      icon: Icons.restaurant_outlined,
                      title: 'No food found',
                      subtitle:
                          'Try adjusting your search or category filter.',
                    );
                  }

                  final popular = foodProvider.availableFoods.take(5).toList();

                  // A single scroll view keeps the popular row and the
                  // recommended list from overflowing on short screens.
                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (popular.isNotEmpty) ...[
                          _buildSectionHeader('Popular'),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 220,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: popular.length,
                              itemBuilder: (context, index) {
                                return _buildFoodCard(popular[index]);
                              },
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                        _buildSectionHeader('Recommended for You'),
                        const SizedBox(height: 12),
                        ...foodProvider.filteredFoods.map(
                          (food) => Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16),
                            child: _buildFoodCard(food),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppConstants.textPrimaryColor,
              fontFamily: 'Poppins',
            ),
          ),
          CustomTextButton(
            text: 'View All',
            onPressed: () {
              Navigator.of(context).pushNamed(AppRoutes.menu);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final user = authProvider.user;
        final firstName = user != null && user.fullName.trim().isNotEmpty
            ? user.fullName.trim().split(' ').first
            : null;
        final greeting = firstName != null ? 'Hi $firstName!' : 'Hi!';
        final initial = user != null && user.fullName.trim().isNotEmpty
            ? user.fullName.trim()[0].toUpperCase()
            : 'U';

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      greeting,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppConstants.textPrimaryColor,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'What would you like to eat today?',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppConstants.textSecondaryColor,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ),
              const CartIconButton(),
              const SizedBox(width: 4),
              InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () {
                  Navigator.of(context).pushNamed(AppRoutes.profile);
                },
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: AppConstants.primaryColor,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: CustomTextField(
        controller: _searchController,
        hint: 'Search food...',
        prefixIcon: Icons.search,
        onChanged: (value) {
          context.read<FoodProvider>().searchFoods(value);
        },
        textInputAction: TextInputAction.search,
      ),
    );
  }

  Widget _buildCategories() {
    return Consumer<FoodProvider>(
      builder: (context, foodProvider, child) {
        return SizedBox(
          height: 60,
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
        );
      },
    );
  }

  Widget _buildCategoryChip(String name, bool isSelected, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppConstants.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppConstants.primaryColor : AppConstants.dividerColor,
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

  Widget _buildFoodCard(FoodModel food) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pushNamed(
          AppRoutes.foodDetails,
          arguments: food,
        );
      },
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  FoodImage(
                    food: food,
                    height: 140,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                  if (!food.isAvailable)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppConstants.errorColor.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Unavailable',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              food.name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppConstants.textPrimaryColor,
                fontFamily: 'Poppins',
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              CurrencyFormatter.format(food.price),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppConstants.primaryColor,
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
