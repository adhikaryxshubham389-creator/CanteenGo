import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:canteengomain/providers/cart_provider.dart';
import 'package:canteengomain/providers/order_provider.dart';
import 'package:canteengomain/providers/auth_provider.dart';
import 'package:canteengomain/models/cart_item_model.dart';
import 'package:canteengomain/core/constants/app_constants.dart';
import 'package:canteengomain/core/utils/currency_formatter.dart';
import 'package:canteengomain/widgets/custom_button.dart';
import 'package:canteengomain/widgets/food_image.dart';
import 'package:canteengomain/navigation/app_routes.dart';

/// Checkout screen for placing an order
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _fulfilmentType = 'PICKUP';
  String _paymentMethod = 'CASH';
  bool _isSubmitting = false;
  final TextEditingController _deliveryLocationController = TextEditingController();

  @override
  void dispose() {
    _deliveryLocationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: Consumer2<CartProvider, AuthProvider>(
        builder: (context, cartProvider, authProvider, child) {
          if (cartProvider.isEmpty) {
            return const Center(
              child: Text('Your cart is empty'),
            );
          }

          final user = authProvider.user;

          return Column(
            children: [
              // Order summary
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Customer info
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Order Summary',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppConstants.textPrimaryColor,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: AppConstants.primaryColor,
                                  child: Text(
                                    user != null && user.fullName.trim().isNotEmpty
                                        ? user.fullName.trim()[0].toUpperCase()
                                        : 'U',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        user != null ? user.fullName : 'Customer',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: AppConstants.textPrimaryColor,
                                          fontFamily: 'Poppins',
                                        ),
                                      ),
                                      Text(
                                        user != null ? user.email : '',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppConstants.textSecondaryColor,
                                          fontFamily: 'Poppins',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 16),
                            const Text(
                              'How would you like to receive your food?',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppConstants.textSecondaryColor,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            RadioGroup<String>(
                              groupValue: _fulfilmentType,
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _fulfilmentType = value);
                                }
                              },
                              child: const Column(
                                children: [
                                  RadioListTile<String>(
                                    contentPadding: EdgeInsets.zero,
                                    value: 'PICKUP',
                                    title: Text('Pickup at canteen'),
                                    secondary: Icon(Icons.storefront),
                                  ),
                                  RadioListTile<String>(
                                    contentPadding: EdgeInsets.zero,
                                    value: 'CAMPUS_DELIVERY',
                                    title: Text('Delivery within college'),
                                    secondary: Icon(Icons.delivery_dining),
                                  ),
                                ],
                              ),
                            ),
                            if (_fulfilmentType == 'CAMPUS_DELIVERY') ...[
                              const SizedBox(height: 8),
                              TextField(
                                controller: _deliveryLocationController,
                                textInputAction: TextInputAction.done,
                                maxLength: 255,
                                decoration: const InputDecoration(
                                  labelText: 'College delivery location',
                                  hintText: 'Example: Block A, Room 204',
                                  prefixIcon: Icon(Icons.location_on_outlined),
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            const Text(
                              'Payment method',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppConstants.textSecondaryColor,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            RadioGroup<String>(
                              groupValue: _paymentMethod,
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _paymentMethod = value);
                                }
                              },
                              child: const Column(
                                children: [
                                  RadioListTile<String>(
                                    contentPadding: EdgeInsets.zero,
                                    value: 'CASH',
                                    title: Text('Cash on pickup / delivery'),
                                    secondary: Icon(Icons.payments_outlined),
                                  ),
                                  RadioListTile<String>(
                                    contentPadding: EdgeInsets.zero,
                                    value: 'ESEWA',
                                    title: Text('eSewa'),
                                    subtitle: Text(
                                      'Not available yet: online payment setup is required before live transactions.',
                                    ),
                                    secondary: Icon(
                                      Icons.account_balance_wallet_outlined,
                                    ),
                                    // Deliberately disabled until a verified
                                    // gateway exists - no fake payments.
                                    enabled: false,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Items list
                    const Text(
                      'Your Items',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppConstants.textPrimaryColor,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...cartProvider.items.map((item) => _buildOrderItem(item)),
                    const SizedBox(height: 16),
                    const Divider(),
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
                  ],
                ),
              ),
              // Place order button
              Consumer<OrderProvider>(
                builder: (context, orderProvider, child) {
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
                      child: CustomButton(
                        text: 'Place Order - ${CurrencyFormatter.format(cartProvider.subtotal)}',
                        onPressed: cartProvider.isEmpty ||
                                orderProvider.isLoading ||
                                _isSubmitting
                            ? null
                            : () async {
                                if (_isSubmitting) return;

                                final items = cartProvider.items.map((item) {
                                  return {
                                    'food': item.food.id,
                                    'quantity': item.quantity,
                                  };
                                }).toList();

                                final messenger =
                                    ScaffoldMessenger.of(context);
                                final navigator = Navigator.of(context);

                                if (_fulfilmentType == 'CAMPUS_DELIVERY' &&
                                    _deliveryLocationController.text
                                        .trim()
                                        .isEmpty) {
                                  messenger.showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Enter your delivery location inside the college.',
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                if (_paymentMethod == 'ESEWA') {
                                  messenger.showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'eSewa checkout is not live yet. Please choose cash until merchant payment verification is configured.',
                                      ),
                                    ),
                                  );
                                  return;
                                }

                                setState(() => _isSubmitting = true);
                                try {
                                  final order =
                                      await orderProvider.placeOrder(
                                    items: items,
                                    fulfilmentType: _fulfilmentType,
                                    deliveryLocation:
                                        _deliveryLocationController.text.trim(),
                                    paymentMethod: _paymentMethod,
                                  );

                                  if (!mounted) return;

                                  if (order != null) {
                                    cartProvider.clearCart();
                                    // Leave the checkout/cart screens behind so
                                    // the back button never returns to an
                                    // empty checkout after a successful order.
                                    navigator.pushNamedAndRemoveUntil(
                                      AppRoutes.orderConfirmation,
                                      (route) => route.isFirst,
                                      arguments: order,
                                    );
                                  } else {
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          orderProvider.errorMessage ??
                                              'Could not place the order. Please try again.',
                                        ),
                                        backgroundColor:
                                            AppConstants.errorColor,
                                      ),
                                    );
                                  }
                                } finally {
                                  if (mounted) {
                                    setState(() => _isSubmitting = false);
                                  }
                                }
                              },
                        isLoading: orderProvider.isLoading || _isSubmitting,
                        isFullWidth: true,
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOrderItem(CartItemModel item) {
    final food = item.food;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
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
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppConstants.textPrimaryColor,
            fontFamily: 'Poppins',
          ),
        ),
        subtitle: Text(
          '${item.quantity} x ${CurrencyFormatter.format(food.price)}',
          style: const TextStyle(
            fontSize: 12,
            color: AppConstants.textSecondaryColor,
            fontFamily: 'Poppins',
          ),
        ),
        trailing: Text(
          CurrencyFormatter.format(item.subtotal),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppConstants.textPrimaryColor,
            fontFamily: 'Poppins',
          ),
        ),
      ),
    );
  }
}
