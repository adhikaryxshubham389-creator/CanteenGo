import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:canteengomain/models/food_model.dart';
import 'package:canteengomain/core/constants/app_constants.dart';

/// Displays a food photo without ever crashing on a missing/broken image.
///
/// Resolution order (preserves the existing UI/design everywhere it is used):
/// 1. The Django media URL (`food.image`) when it is a non-empty http(s) URL —
///    this is the real server photo stored in `backend/mediafiles/food_images/`.
/// 2. The bundled local asset `assets/images/<slug-of-food-name>.jpg` — copied
///    from the same photo, so the app still shows the correct picture offline
///    or when the backend is temporarily unreachable.
/// 3. The bundled category asset `assets/images/category_<slug>.jpg`
///    (e.g. for a newly staff-added food with no bundled photo).
/// 4. The original grey fastfood-icon placeholder.
class FoodImage extends StatelessWidget {
  final FoodModel food;
  final double? height;
  final double? width;
  final BoxFit fit;

  const FoodImage({
    super.key,
    required this.food,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
  });

  static String slugify(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }

  String get _foodAsset => 'assets/images/${slugify(food.name)}.jpg';
  String get _categoryAsset =>
      'assets/images/category_${slugify(food.categoryName)}.jpg';

  Widget _placeholder(BuildContext context) {
    return Container(
      height: height,
      width: width,
      color: AppConstants.dividerColor,
      child: const Center(
        child: Icon(
          Icons.fastfood,
          size: 48,
          color: AppConstants.textSecondaryColor,
        ),
      ),
    );
  }

  Widget _assetImage(BuildContext context, String asset) {
    return Image.asset(
      asset,
      height: height,
      width: width,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        // Food asset missing (new staff item) -> try the category asset once.
        if (asset != _categoryAsset && food.categoryName.isNotEmpty) {
          return Image.asset(
            _categoryAsset,
            height: height,
            width: width,
            fit: fit,
            errorBuilder: (c, e, s) => _placeholder(c),
          );
        }
        return _placeholder(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = food.image?.trim() ?? '';
    final isNetworkUrl =
        url.startsWith('http://') || url.startsWith('https://');
    if (!isNetworkUrl) {
      return _assetImage(context, _foodAsset);
    }
    return CachedNetworkImage(
      imageUrl: url,
      height: height,
      width: width,
      fit: fit,
      // Show the identical bundled photo instantly while the network
      // photo loads (and offline) instead of a blank/grey box.
      placeholder: (context, _) => _assetImage(context, _foodAsset),
      errorWidget: (context, url, error) => _assetImage(context, _foodAsset),
    );
  }
}
