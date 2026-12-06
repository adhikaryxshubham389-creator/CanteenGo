import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:canteengomain/providers/cart_provider.dart';
import 'package:canteengomain/core/constants/app_constants.dart';
import 'package:canteengomain/navigation/app_routes.dart';

/// Reusable cart icon with a live item-count badge.
class CartIconButton extends StatelessWidget {
  final Color? color;

  const CartIconButton({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? AppConstants.textPrimaryColor;
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        final count = cart.totalQuantity;
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            IconButton(
              tooltip: 'Cart',
              icon: Icon(Icons.shopping_cart_outlined, color: iconColor),
              onPressed: () {
                Navigator.of(context).pushNamed(AppRoutes.cart);
              },
            ),
            if (count > 0)
              Positioned(
                right: 2,
                top: 2,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    constraints: const BoxConstraints(minWidth: 16),
                    decoration: BoxDecoration(
                      color: AppConstants.primaryColor,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white, width: 1),
                    ),
                    child: Text(
                      count > 99 ? '99+' : '$count',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
