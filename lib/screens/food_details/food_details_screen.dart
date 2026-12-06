import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:canteengomain/providers/cart_provider.dart';
import 'package:canteengomain/models/food_model.dart';
import 'package:canteengomain/core/constants/app_constants.dart';
import 'package:canteengomain/core/utils/currency_formatter.dart';
import 'package:canteengomain/widgets/custom_button.dart';
import 'package:canteengomain/widgets/cart_icon_button.dart';
import 'package:canteengomain/widgets/food_image.dart';

/// Food details screen with quantity selector and add to cart
class FoodDetailsScreen extends StatefulWidget {
  const FoodDetailsScreen({super.key});

  @override
  State<FoodDetailsScreen> createState() => _FoodDetailsScreenState();
}

class _FoodDetailsScreenState extends State<FoodDetailsScreen> {
  static const int _maxQuantity = 99;
  int _quantity = 1;
  bool _initializedQuantity = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initializedQuantity) return;
    _initializedQuantity = true;
    final food = FoodModel.tryParse(ModalRoute.of(context)?.settings.arguments);
    if (food != null) {
      final existing = context.read<CartProvider>().getQuantity(food.id);
      if (existing > 0) _quantity = existing;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Safely resolve the food passed as route arguments.
    //
    // The previous `ModalRoute.of(context)!.settings.arguments as FoodModel`
    // crashed with `type 'Null' is not a subtype of type 'FoodModel' in type
    // cast` whenever no (or an invalid) argument was supplied. We now handle
    // null / malformed arguments gracefully. FoodModel.tryParse accepts a
    // FoodModel instance or a JSON map and returns null otherwise.
    final food =
        FoodModel.tryParse(ModalRoute.of(context)?.settings.arguments);

    if (food == null) {
      return Scaffold(
        backgroundColor: AppConstants.backgroundColor,
        appBar: AppBar(title: const Text('Food Details')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                  color: AppConstants.textSecondaryColor,
                ),
                const SizedBox(height: 12),
                const Text(
                  'This food item could not be loaded.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppConstants.textPrimaryColor,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 16),
                CustomButton(
                  text: 'Go Back',
                  onPressed: () => Navigator.of(context).maybePop(),
                  isFullWidth: false,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: Text(food.name),
        actions: const [
          CartIconButton(),
          SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Food image
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(24),
                ),
                child: FoodImage(
                  food: food,
                  height: 240,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              if (!food.isAvailable)
                Positioned(
                  top: 16,
                  left: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppConstants.errorColor.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Not Available',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                ),
            ],
          ),
          // Details
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: AppConstants.surfaceColor,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              food.name,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: AppConstants.textPrimaryColor,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: food.isAvailable
                                    ? AppConstants.successColor.withValues(alpha: 0.1)
                                    : AppConstants.errorColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                food.isAvailable ? 'Available' : 'Unavailable',
                                style: TextStyle(
                                  color: food.isAvailable
                                      ? AppConstants.successColor
                                      : AppConstants.errorColor,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        CurrencyFormatter.format(food.price),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppConstants.primaryColor,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    food.description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppConstants.textSecondaryColor,
                      fontFamily: 'Poppins',
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Quantity selector
                  const Text(
                    'Quantity',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppConstants.textPrimaryColor,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildQuantityButton(
                        icon: Icons.remove,
                        onPressed: food.isAvailable
                            ? () {
                                if (_quantity > 1) {
                                  setState(() => _quantity--);
                                }
                              }
                            : null,
                      ),
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppConstants.surfaceColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppConstants.dividerColor,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '$_quantity',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppConstants.textPrimaryColor,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                      ),
                      _buildQuantityButton(
                        icon: Icons.add,
                        onPressed: food.isAvailable && _quantity < _maxQuantity
                            ? () {
                                setState(() => _quantity++);
                              }
                            : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  // Total
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppConstants.textSecondaryColor,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      Text(
                        CurrencyFormatter.format(food.price * _quantity),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppConstants.textPrimaryColor,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Add to cart button
          Consumer<CartProvider>(
            builder: (context, cartProvider, child) {
              final isInCart = cartProvider.isInCart(food.id);
              return Padding(
                padding: const EdgeInsets.all(24),
                child: CustomButton(
                  text: food.isAvailable
                      ? (isInCart ? 'Update Cart Quantity' : 'Add to Cart')
                      : 'Not Available',
                  onPressed: food.isAvailable
                      ? () {
                          if (isInCart) {
                            cartProvider.setQuantity(food.id, _quantity);
                          } else {
                            cartProvider.addItem(food, quantity: _quantity);
                          }
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isInCart
                                    ? '${food.name} quantity updated in cart'
                                    : '${food.name} added to cart',
                              ),
                              backgroundColor: AppConstants.successColor,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                          Navigator.of(context).pop();
                        }
                      : null,
                  isLoading: false,
                  isFullWidth: true,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityButton({
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: onPressed != null
            ? AppConstants.primaryColor
            : AppConstants.dividerColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconButton(
        icon: Icon(
          icon,
          color: Colors.white,
          size: 20,
        ),
        onPressed: onPressed,
      ),
    );
  }
}
