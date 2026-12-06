import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:canteengomain/providers/order_provider.dart';
import 'package:canteengomain/models/order_model.dart';
import 'package:canteengomain/core/constants/app_constants.dart';
import 'package:canteengomain/core/utils/currency_formatter.dart';

/// Order tracking screen with status timeline
class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({super.key});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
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

  Future<void> _refresh(OrderProvider provider, int orderId) async {
    final order = await provider.loadOrderById(orderId);
    if (!mounted) return;
    if (order == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.errorMessage ?? 'Could not refresh the order.',
          ),
        ),
      );
    }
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
                TextButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: const Text('Go Back'),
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
        title: Text('Order #${routeOrder.orderNumber}'),
        actions: [
          IconButton(
            tooltip: 'Refresh status',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _refresh(context.read<OrderProvider>(), routeOrder.id);
            },
          ),
        ],
      ),
      body: Consumer<OrderProvider>(
        builder: (context, orderProvider, child) {
          final currentOrder = orderProvider.currentOrder?.id == routeOrder.id
              ? orderProvider.currentOrder!
              : routeOrder;

          return RefreshIndicator(
            onRefresh: () => _refresh(orderProvider, currentOrder.id),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                _buildOrderInfoCard(currentOrder),
                const SizedBox(height: 20),
                const Text(
                  'Order Status',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppConstants.textPrimaryColor,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 16),
                if (currentOrder.status.toUpperCase() == 'CANCELLED')
                  _buildCancelledBanner()
                else
                  _buildStatusTimeline(currentOrder),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderInfoCard(OrderModel order) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppConstants.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Order Details',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppConstants.textPrimaryColor,
                  fontFamily: 'Poppins',
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppConstants.getStatusColor(order.status)
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  order.statusLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppConstants.getStatusColor(order.status),
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Token number',
                style: TextStyle(
                  fontSize: 14,
                  color: AppConstants.textSecondaryColor,
                  fontFamily: 'Poppins',
                ),
              ),
              Text(
                order.orderNumber,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppConstants.primaryColor,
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
                'Ordered on',
                style: TextStyle(
                  fontSize: 14,
                  color: AppConstants.textSecondaryColor,
                  fontFamily: 'Poppins',
                ),
              ),
              Text(
                order.createdAt != null
                    ? DateFormatter.formatDateTime(order.createdAt!)
                    : '--',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppConstants.textPrimaryColor,
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              order.fulfilmentType == 'CAMPUS_DELIVERY'
                  ? 'Delivery location: ${order.deliveryLocation}'
                  : 'Collection: College canteen counter',
              style: const TextStyle(
                fontSize: 13,
                color: AppConstants.textSecondaryColor,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Payment: ${order.paymentMethod} (${order.paymentStatus})',
              style: const TextStyle(
                fontSize: 13,
                color: AppConstants.textSecondaryColor,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Amount',
                style: TextStyle(
                  fontSize: 14,
                  color: AppConstants.textSecondaryColor,
                  fontFamily: 'Poppins',
                ),
              ),
              Text(
                CurrencyFormatter.format(order.totalAmount),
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
    );
  }

  Widget _buildCancelledBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppConstants.errorColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppConstants.errorColor.withValues(alpha: 0.3),
        ),
      ),
      child: const Row(
        children: [
          Icon(Icons.cancel_outlined, color: AppConstants.errorColor),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'This order was cancelled by the canteen.',
              style: TextStyle(
                fontSize: 14,
                color: AppConstants.textPrimaryColor,
                fontFamily: 'Poppins',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusTimeline(OrderModel order) {
    final isDelivery = order.fulfilmentType == 'CAMPUS_DELIVERY';
    final statuses = [
      {'key': 'RECEIVED', 'label': 'Received'},
      {'key': 'PREPARING', 'label': 'Preparing'},
      {
        'key': isDelivery ? 'READY_FOR_DELIVERY' : 'READY_FOR_PICKUP',
        'label': isDelivery ? 'Ready for Delivery' : 'Ready for Pickup',
      },
      {
        'key': isDelivery ? 'DELIVERED' : 'COLLECTED',
        'label': isDelivery ? 'Delivered' : 'Collected',
      },
    ];

    final currentIndex = statuses.indexWhere(
      (s) => s['key'] == order.status.toUpperCase(),
    );

    return Column(
      children: statuses.asMap().entries.map((entry) {
        final index = entry.key;
        final status = entry.value;
        final isCompleted = currentIndex >= 0 && index < currentIndex;
        final isCurrent = index == currentIndex;

        return Column(
          children: [
            Row(
              children: [
                // Connector line (before)
                if (index > 0)
                  Expanded(
                    child: Container(
                      height: 2,
                      color: index <= currentIndex
                          ? AppConstants.successColor
                          : AppConstants.dividerColor,
                    ),
                  ),
                // Status circle
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? AppConstants.successColor
                        : (isCurrent
                            ? AppConstants.primaryColor
                            : AppConstants.dividerColor),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: isCompleted
                        ? const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 16,
                          )
                        : isCurrent
                            ? const Icon(
                                Icons.circle,
                                color: Colors.white,
                                size: 10,
                              )
                            : const Icon(
                                Icons.radio_button_unchecked,
                                color: AppConstants.textSecondaryColor,
                                size: 16,
                              ),
                  ),
                ),
                // Connector line (after)
                if (index < statuses.length - 1)
                  Expanded(
                    child: Container(
                      height: 2,
                      color: index < currentIndex
                          ? AppConstants.successColor
                          : AppConstants.dividerColor,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    status['label'] as String,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isCurrent || isCompleted
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: isCompleted
                          ? AppConstants.successColor
                          : (isCurrent
                              ? AppConstants.primaryColor
                              : AppConstants.textSecondaryColor),
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
                if (isCurrent)
                  Flexible(
                    child: Text(
                      _getStatusDescription(status['key'] as String),
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppConstants.textSecondaryColor,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        );
      }).toList(),
    );
  }

  String _getStatusDescription(String statusKey) {
    switch (statusKey) {
      case 'RECEIVED':
        return 'The canteen has received your order';
      case 'PREPARING':
        return 'The canteen is preparing your food';
      case 'READY_FOR_PICKUP':
        return 'Your food is ready. Collect it from the counter';
      case 'READY_FOR_DELIVERY':
        return 'Your food is ready and will be delivered';
      case 'COLLECTED':
        return 'Your order has been collected';
      case 'DELIVERED':
        return 'Your order has been delivered';
      default:
        return '';
    }
  }
}
