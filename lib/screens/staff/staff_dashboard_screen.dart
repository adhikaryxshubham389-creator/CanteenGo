import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:canteengomain/providers/order_provider.dart';
import 'package:canteengomain/providers/auth_provider.dart';
import 'package:canteengomain/models/order_model.dart';
import 'package:canteengomain/core/constants/app_constants.dart';
import 'package:canteengomain/core/utils/currency_formatter.dart';
import 'package:canteengomain/widgets/loading_widget.dart';
import 'package:canteengomain/widgets/empty_state.dart';
import 'package:canteengomain/navigation/app_routes.dart';

/// Staff dashboard for managing orders
class StaffDashboardScreen extends StatefulWidget {
  const StaffDashboardScreen({super.key});

  @override
  State<StaffDashboardScreen> createState() => _StaffDashboardScreenState();
}

class _StaffDashboardScreenState extends State<StaffDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().loadAllOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text('Staff Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<OrderProvider>().loadAllOrders();
            },
          ),
        ],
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
              onButtonPressed: () => orderProvider.loadAllOrders(),
            );
          }

          final now = DateTime.now();
          final totalToday = orderProvider.orders.where((order) {
            final created = order.createdAt?.toLocal();
            return created != null && created.year == now.year &&
                created.month == now.month && created.day == now.day;
          }).length;
          final pendingCount = orderProvider.pendingOrders.length;
          final preparingCount = orderProvider
              .getOrdersByStatus('PREPARING')
              .length;
          final readyCount = orderProvider.readyForPickupOrders.length;
          final completedCount =
              orderProvider.getOrdersByStatus('COLLECTED').length +
                  orderProvider.getOrdersByStatus('DELIVERED').length;
          final cancelledCount =
              orderProvider.getOrdersByStatus('CANCELLED').length;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome header
                Text(
                  'Welcome, ${context.watch<AuthProvider>().user?.fullName ?? 'Canteen Staff'}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppConstants.textPrimaryColor,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Manage incoming orders here',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppConstants.textSecondaryColor,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 24),
                // Stats cards
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Total Today',
                        totalToday.toString(),
                        AppConstants.primaryColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'Pending',
                        pendingCount.toString(),
                        AppConstants.warningColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Preparing',
                        preparingCount.toString(),
                        AppConstants.warningColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'Ready',
                        readyCount.toString(),
                        AppConstants.successColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Completed',
                        completedCount.toString(),
                        AppConstants.successColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'Cancelled',
                        cancelledCount.toString(),
                        AppConstants.errorColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Quick actions
                Row(
                  children: [
                    Expanded(
                      child: _buildQuickAction(
                        Icons.restaurant_menu,
                        'Menu Management',
                        () {
                          Navigator.of(context).pushNamed(
                            AppRoutes.staffMenuManagement,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildQuickAction(
                        Icons.person_outline,
                        'My Profile',
                        () {
                          Navigator.of(context).pushNamed(AppRoutes.profile);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Incoming orders section
                const Text(
                  'Incoming Orders',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppConstants.textPrimaryColor,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 16),
                if (orderProvider.orders.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Text(
                        'No orders yet',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppConstants.textSecondaryColor,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: orderProvider.orders.length,
                    itemBuilder: (context, index) {
                      final order = orderProvider.orders[index];
                      return _buildOrderCard(order, orderProvider);
                    },
                  ),
                const SizedHeightBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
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
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: AppConstants.textSecondaryColor,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: color,
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAction(
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: AppConstants.surfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppConstants.dividerColor),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppConstants.primaryColor),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppConstants.textPrimaryColor,
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(
    OrderModel order,
    OrderProvider orderProvider,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        onTap: () {
          Navigator.of(context).pushNamed(
            AppRoutes.staffOrderDetails,
            arguments: order,
          );
        },
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppConstants.getStatusColor(order.status).withValues(alpha: 0.1),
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
          order.customerName,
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
              'Total: ${CurrencyFormatter.format(order.totalAmount)}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppConstants.textPrimaryColor,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 4),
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
            const SizedBox(height: 4),
            Text(
              '${order.fulfilmentType == 'CAMPUS_DELIVERY' ? 'Delivery' : 'Pickup'}'
              ' \u2022 ${order.paymentMethod} ${order.paymentStatus}',
              style: const TextStyle(
                fontSize: 10,
                color: AppConstants.textSecondaryColor,
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}

/// Sized height box helper
class SizedHeightBox extends StatelessWidget {
  final double height;
  const SizedHeightBox({super.key, required this.height});

  @override
  Widget build(BuildContext context) {
    return SizedBox(height: height);
  }
}
