import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:canteengomain/providers/food_provider.dart';
import 'package:canteengomain/providers/auth_provider.dart';
import 'package:canteengomain/models/food_model.dart';
import 'package:canteengomain/core/constants/app_constants.dart';
import 'package:canteengomain/core/utils/currency_formatter.dart';
import 'package:canteengomain/services/api_service.dart';
import 'package:canteengomain/widgets/custom_button.dart';
import 'package:canteengomain/widgets/food_image.dart';
import 'package:canteengomain/widgets/empty_state.dart';
import 'package:canteengomain/navigation/app_routes.dart';

/// Staff menu management screen for managing food items
class StaffMenuManagementScreen extends StatefulWidget {
  const StaffMenuManagementScreen({super.key});

  @override
  State<StaffMenuManagementScreen> createState() => _StaffMenuManagementScreenState();
}

class _StaffMenuManagementScreenState extends State<StaffMenuManagementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FoodProvider>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text('Menu Management'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<FoodProvider>().refresh();
            },
          ),
          Consumer<AuthProvider>(
            builder: (context, authProvider, child) {
              if (!authProvider.isStaff) {
                return const SizedBox.shrink();
              }
              return IconButton(
                icon: const Icon(Icons.add),
                onPressed: () {
                  Navigator.of(context).pushNamed(AppRoutes.staffAddFood);
                },
              );
            },
          ),
        ],
      ),
      body: Consumer<FoodProvider>(
        builder: (context, foodProvider, child) {
          if (foodProvider.isLoading && foodProvider.foods.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (foodProvider.errorMessage != null &&
              foodProvider.foods.isEmpty) {
            return EmptyState(
              icon: Icons.cloud_off_outlined,
              title: 'Could not load the menu',
              subtitle: foodProvider.errorMessage!,
              buttonText: 'Retry',
              onButtonPressed: () => foodProvider.refresh(),
            );
          }

          if (foodProvider.foods.isEmpty) {
            return const Center(
              child: Text('No food items found'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: foodProvider.foods.length,
            itemBuilder: (context, index) {
              final food = foodProvider.foods[index];
              return _buildFoodItemCard(food, foodProvider);
            },
          );
        },
      ),
    );
  }

  Widget _buildFoodItemCard(
    FoodModel food,
    FoodProvider foodProvider,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: FoodImage(
            food: food,
            width: 48,
            height: 48,
            fit: BoxFit.cover,
          ),
        ),
        title: Text(
          food.name,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppConstants.textPrimaryColor,
            fontFamily: 'Poppins',
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '${food.categoryName} \u2022 ${CurrencyFormatter.format(food.price)}',
              style: const TextStyle(
                fontSize: 12,
                color: AppConstants.textSecondaryColor,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: food.isAvailable
                        ? AppConstants.successColor.withValues(alpha: 0.1)
                        : AppConstants.errorColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    food.isAvailable ? 'Available' : 'Unavailable',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: food.isAvailable
                          ? AppConstants.successColor
                          : AppConstants.errorColor,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(
                Icons.edit,
                color: AppConstants.primaryColor,
              ),
              onPressed: () {
                Navigator.of(context).pushNamed(
                  AppRoutes.staffEditFood,
                  arguments: food,
                );
              },
            ),
            IconButton(
              icon: const Icon(
                Icons.delete_outline,
                color: AppConstants.errorColor,
              ),
              onPressed: () {
                _confirmDelete(food, foodProvider);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    FoodModel food,
    FoodProvider foodProvider,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Food Item'),
        content: Text('Are you sure you want to delete "${food.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          CustomButton(
            text: 'Delete',
            onPressed: () => Navigator.of(context).pop(true),
            isSecondary: true,
            isFullWidth: false,
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final messenger = ScaffoldMessenger.of(context);
      try {
        await foodProvider.deleteFood(food.id);
        if (!mounted) return;
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Food item deleted successfully'),
            backgroundColor: AppConstants.successColor,
          ),
        );
      } catch (e) {
        if (!mounted) return;
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              e is ApiException ? e.message : 'Failed to delete food item',
            ),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    }
  }
}
