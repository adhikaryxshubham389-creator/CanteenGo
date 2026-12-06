import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:canteengomain/providers/order_provider.dart';
import 'package:canteengomain/models/order_model.dart';
import 'package:canteengomain/core/constants/app_constants.dart';
import 'package:canteengomain/core/utils/currency_formatter.dart';
import 'package:canteengomain/widgets/custom_button.dart';

/// Staff order details screen with status management
class StaffOrderDetailsScreen extends StatefulWidget {
  const StaffOrderDetailsScreen({super.key});

  @override
  State<StaffOrderDetailsScreen> createState() =>
      _StaffOrderDetailsScreenState();
}

class _StaffOrderDetailsScreenState extends State<StaffOrderDetailsScreen> {
  bool _initialized = false;
  OrderModel? _routeOrder;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final arguments = ModalRoute.of(context)?.settings.arguments;
    _routeOrder = arguments is OrderModel ? arguments : null;
  }

  Future<void> _runAction(
    Future<bool> Function(OrderProvider provider) action,
    String successMessage,
  ) async {
    final provider = context.read<OrderProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final success = await action(provider);
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          success
              ? successMessage
              : (provider.errorMessage ?? 'The action could not be completed.'),
        ),
        backgroundColor:
            success ? AppConstants.successColor : AppConstants.errorColor,
      ),
    );
  }

  String? _nextStatus(OrderModel order) {
    switch (order.status.toUpperCase()) {
      case 'RECEIVED':
        return 'PREPARING';
      case 'PREPARING':
        return order.fulfilmentType == 'CAMPUS_DELIVERY'
            ? 'READY_FOR_DELIVERY'
            : 'READY_FOR_PICKUP';
      case 'READY_FOR_PICKUP':
        return 'COLLECTED';
      case 'READY_FOR_DELIVERY':
        return 'DELIVERED';
      default:
        return null;
    }
  }

  String _nextLabel(OrderModel order, String nextStatus) {
    switch (nextStatus) {
      case 'PREPARING':
        return 'Mark as Preparing';
      case 'READY_FOR_PICKUP':
        return 'Mark as Ready for Pickup';
      case 'READY_FOR_DELIVERY':
        return 'Mark as Ready for Delivery';
      case 'COLLECTED':
        return 'Mark as Collected';
      case 'DELIVERED':
        return 'Mark as Delivered';
      default:
        return 'Update Status';
    }
  }

  Future<void> _confirmCancel(OrderModel order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel order?'),
        content: Text(
          'Order ${order.orderNumber} will be cancelled. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep order'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Cancel order',
              style: TextStyle(color: AppConstants.errorColor),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _runAction(
      (provider) => provider.updateOrderStatus(
        orderId: order.id,
        status: 'CANCELLED',
      ),
      'Order cancelled.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final routeOrder = _routeOrder;

    if (routeOrder == null) {
      return Scaffold(
        backgroundColor: AppConstants.backgroundColor,
        appBar: AppBar(title: const Text('Order Details')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.receipt_long_outlined,
                  size: 56,
                  color: AppConstants.textSecondaryColor,
                ),
                const SizedBox(height: 12),
                const Text(
                  'This order could not be loaded.',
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
        title: Text('Order ${routeOrder.orderNumber}'),
      ),
      body: Consumer<OrderProvider>(
        builder: (context, orderProvider, child) {
          final currentOrder = orderProvider.currentOrder?.id == routeOrder.id
              ? orderProvider.currentOrder!
              : routeOrder;

          return Column(
            children: [
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppConstants.surfaceColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            currentOrder.customerName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppConstants.textPrimaryColor,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppConstants.getStatusColor(
                              currentOrder.status,
                            ).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            currentOrder.statusLabel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppConstants.getStatusColor(
                                currentOrder.status,
                              ),
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Token: ${currentOrder.orderNumber}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppConstants.primaryColor,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 16,
                          color: AppConstants.textSecondaryColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          currentOrder.createdAt != null
                              ? DateFormatter.formatDateTime(
                                  currentOrder.createdAt!)
                              : '--',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppConstants.textSecondaryColor,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      currentOrder.fulfilmentType == 'CAMPUS_DELIVERY'
                          ? 'Campus delivery: ${currentOrder.deliveryLocation}'
                          : 'Pickup at canteen counter',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppConstants.textSecondaryColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Payment: ${currentOrder.paymentMethod} (${currentOrder.paymentStatus})',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppConstants.textSecondaryColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Amount',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppConstants.textPrimaryColor,
                            fontFamily: 'Poppins',
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(currentOrder.totalAmount),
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
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: currentOrder.items.length,
                  itemBuilder: (context, index) {
                    final item = currentOrder.items[index];
                    return ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppConstants.dividerColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            '${item.quantity}x',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                      ),
                      title: Text(
                        item.foodName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      trailing: Text(
                        CurrencyFormatter.format(item.subtotal),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: Consumer<OrderProvider>(
        builder: (context, orderProvider, child) {
          final currentOrder = orderProvider.currentOrder?.id == routeOrder.id
              ? orderProvider.currentOrder!
              : routeOrder;
          final nextStatus = _nextStatus(currentOrder);
          final canCancel = currentOrder.status.toUpperCase() == 'RECEIVED' ||
              currentOrder.status.toUpperCase() == 'PREPARING';
          final cashPending = currentOrder.paymentMethod == 'CASH' &&
              currentOrder.paymentStatus != 'PAID';
          final isLoading = orderProvider.isLoading;

          if (nextStatus == null && !canCancel && !cashPending) {
            return const SizedBox.shrink();
          }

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
                  if (nextStatus != null)
                    CustomButton(
                      text: _nextLabel(currentOrder, nextStatus),
                      onPressed: isLoading
                          ? null
                          : () => _runAction(
                                (provider) => provider.updateOrderStatus(
                                  orderId: currentOrder.id,
                                  status: nextStatus,
                                ),
                                'Order status updated.',
                              ),
                      isFullWidth: true,
                    ),
                  if (nextStatus != null && cashPending)
                    const SizedBox(height: 8),
                  if (cashPending)
                    CustomButton(
                      text: 'Mark Cash Payment as Received',
                      onPressed: isLoading
                          ? null
                          : () => _runAction(
                                (provider) => provider.markCashPaymentPaid(
                                  currentOrder.id,
                                ),
                                'Cash payment recorded.',
                              ),
                      isFullWidth: true,
                    ),
                  if ((nextStatus != null || cashPending) && canCancel)
                    const SizedBox(height: 8),
                  if (canCancel)
                    CustomButton(
                      text: 'Cancel Order',
                      onPressed:
                          isLoading ? null : () => _confirmCancel(currentOrder),
                      isSecondary: true,
                      isFullWidth: true,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
