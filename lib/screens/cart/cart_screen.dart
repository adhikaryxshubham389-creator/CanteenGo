import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:canteengomain/providers/cart_provider.dart';
import 'package:canteengomain/providers/order_provider.dart';
import 'package:canteengomain/models/cart_item_model.dart';
import 'package:canteengomain/core/constants/app_constants.dart';
import 'package:canteengomain/core/utils/currency_formatter.dart';
import 'package:canteengomain/widgets/custom_button.dart';
import 'package:canteengomain/widgets/empty_state.dart';
import 'package:canteengomain/widgets/food_image.dart';
import 'package:canteengomain/navigation/app_routes.dart';

/// Shopping cart screen
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text('Shopping Cart'),
      ),
      body: Consumer<CartProvider>(
        builder: (context, cartProvider, child) {
          if (cartProvider.isEmpty) {
            return EmptyCartState(
              onContinueShopping: () {
                final navigator = Navigator.of(context);
                if (navigator.canPop()) {
                  navigator.pop();
                } else {
                  navigator.pushNamed(AppRoutes.home);
                }
              },
            );
          }

          return Column(
            children: [
              // Cart items list
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cartProvider.items.length,
                  itemBuilder: (context, index) {
                    final cartItem = cartProvider.items[index];
                    return _buildCartItem(cartItem, cartProvider);
                  },
                ),
              ),
              // Checkout summary
              _buildCheckoutSummary(cartProvider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCartItem(
    CartItemModel cartItem,
    CartProvider cartProvider,
  ) {
    final food = cartItem.food;
    final atMax = cartItem.quantity >= CartProvider.maxQuantityPerItem;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: FoodImage(
                    food: food,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        food.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppConstants.textPrimaryColor,
                          fontFamily: 'Poppins',
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        CurrencyFormatter.format(food.price),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppConstants.textSecondaryColor,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remove item',
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppConstants.errorColor,
                  ),
                  onPressed: () => cartProvider.removeItem(food.id),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildQuantityButton(
                  Icons.remove,
                  () => cartProvider.decreaseQuantity(food.id),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    '${cartItem.quantity}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
                _buildQuantityButton(
                  Icons.add,
                  atMax
                      ? null
                      : () => cartProvider.increaseQuantity(food.id),
                ),
                const Spacer(),
                Text(
                  CurrencyFormatter.format(cartItem.subtotal),
                  style: const TextStyle(
                    fontSize: 15,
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
    );
  }

  Widget _buildQuantityButton(IconData icon, VoidCallback? onPressed) {
    return SizedBox(
      width: 34,
      height: 34,
      child: IconButton(
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        style: IconButton.styleFrom(
          backgroundColor: AppConstants.primaryColor.withValues(alpha: 0.08),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        icon: Icon(
          icon,
          size: 18,
          color: onPressed == null
              ? AppConstants.dividerColor
              : AppConstants.primaryColor,
        ),
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildCheckoutSummary(CartProvider cartProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppConstants.surfaceColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Subtotal',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppConstants.textSecondaryColor,
                    fontFamily: 'Poppins',
                  ),
                ),
                Text(
                  CurrencyFormatter.format(cartProvider.subtotal),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppConstants.textPrimaryColor,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppConstants.textPrimaryColor,
                    fontFamily: 'Poppins',
                  ),
                ),
                Text(
                  CurrencyFormatter.format(cartProvider.subtotal),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppConstants.primaryColor,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Consumer<OrderProvider>(
              builder: (context, orderProvider, child) {
                return CustomButton(
                  text: 'Proceed to Checkout',
                  onPressed: cartProvider.isEmpty
                      ? null
                      : () {
                          Navigator.of(context).pushNamed(AppRoutes.checkout);
                        },
                  isLoading: orderProvider.isLoading,
                );
              },
            ),
            const SizedBox(height: 16),
            CustomTextButton(
              text: 'Clear Cart',
              onPressed: () => _confirmClearCart(cartProvider),
              color: AppConstants.errorColor,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmClearCart(CartProvider cartProvider) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear cart?'),
        content: const Text('All items will be removed from your cart.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Clear',
              style: TextStyle(color: AppConstants.errorColor),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      cartProvider.clearCart();
    }
  }
}

