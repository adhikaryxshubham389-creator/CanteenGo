import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:canteengomain/providers/order_provider.dart';
import 'package:canteengomain/providers/cart_provider.dart';
import 'package:canteengomain/services/food_service.dart';
import 'package:canteengomain/models/order_model.dart';
import 'package:canteengomain/core/constants/app_constants.dart';
import 'package:canteengomain/core/utils/currency_formatter.dart';
import 'package:canteengomain/navigation/app_routes.dart';
import 'package:canteengomain/widgets/custom_button.dart';
import 'package:canteengomain/widgets/loading_widget.dart';
import 'package:canteengomain/widgets/empty_state.dart';

/// Order history screen showing past orders
class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().loadCustomerOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text('Order History'),
      ),
      body: Consumer<OrderProvider>(
        builder: (context, orderProvider, child) {
          if (orderProvider.isLoading && orderProvider.orders.isEmpty) {
            return const LoadingWidget(message: 'Loading orders...');
          }

          if (orderProvider.errorMessage != null &&
              orderProvider.orders.isEmpty) {
            return EmptyState(
              icon: Icons.cloud_off_outlined,
              title: 'Could not load orders',
              subtitle: orderProvider.errorMessage!,
              buttonText: 'Retry',
              onButtonPressed: () => orderProvider.loadCustomerOrders(),
            );
          }

          if (orderProvider.orders.isEmpty) {
            return EmptyState(
              icon: Icons.receipt_outlined,
              title: 'No orders yet',
              subtitle: 'Place your first order from the menu.',
              buttonText: 'Browse Menu',
              onButtonPressed: () => Navigator.of(context).pushNamed(AppRoutes.menu),
            );
          }

          return RefreshIndicator(
            onRefresh: () => orderProvider.loadCustomerOrders(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: orderProvider.orders.length,
              itemBuilder: (context, index) {
                final order = orderProvider.orders[index];
                return _buildOrderCard(order);
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _reorder(OrderModel order) async {
    final cart = context.read<CartProvider>();
    var addedCount = 0;
    try {
      for (final item in order.items) {
        final food = await FoodService.instance.getFoodById(item.foodId);
        if (food.isAvailable) {
          cart.addItem(food, quantity: item.quantity);
          addedCount++;
        }
      }
      if (!mounted) return;
      if (addedCount == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('None of the items in this order are currently available.')),
        );
        return;
      }
      Navigator.of(context).pushNamed(AppRoutes.cart);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not reorder: $error')),
      );
    }
  }

  Widget _buildOrderCard(OrderModel order) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppConstants.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              '#${order.orderNumber.replaceAll('CG-', '')}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppConstants.primaryColor,
                fontFamily: 'Poppins',
              ),
            ),
          ),
        ),
        title: Text(
          'Order #${order.orderNumber}',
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
              order.createdAt != null
                  ? DateFormatter.formatDateTime(order.createdAt!)
                  : '--',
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
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppConstants.getStatusColor(
                      order.status,
                    ).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    order.statusLabel,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppConstants.getStatusColor(order.status),
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  order.fulfilmentType == 'CAMPUS_DELIVERY'
                      ? Icons.delivery_dining
                      : Icons.storefront,
                  size: 12,
                  color: AppConstants.textSecondaryColor,
                ),
                const SizedBox(width: 2),
                Text(
                  order.fulfilmentType == 'CAMPUS_DELIVERY'
                      ? 'Delivery'
                      : 'Pickup',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppConstants.textSecondaryColor,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              CurrencyFormatter.format(order.totalAmount),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppConstants.textPrimaryColor,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 8),
            if (order.status.toUpperCase() == 'COLLECTED' ||
                order.status.toUpperCase() == 'DELIVERED')
              CustomButton(
                text: 'Reorder',
                onPressed: () => _reorder(order),
                isFullWidth: false,
                height: 32,
              ),
          ],
        ),
        onTap: () {
          Navigator.of(context).pushNamed(
            AppRoutes.orderTracking,
            arguments: order,
          );
        },
      ),
    );
  }
}
