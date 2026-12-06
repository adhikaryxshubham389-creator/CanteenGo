import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:canteengomain/providers/food_provider.dart';
import 'package:canteengomain/models/category_model.dart';
import 'package:canteengomain/models/food_model.dart';
import 'package:canteengomain/core/constants/app_constants.dart';
import 'package:canteengomain/widgets/custom_button.dart';
import 'package:canteengomain/widgets/custom_textfield.dart';

/// Staff screen for adding a new food item
class StaffAddFoodScreen extends StatefulWidget {
  const StaffAddFoodScreen({super.key});

  @override
  State<StaffAddFoodScreen> createState() => _StaffAddFoodScreenState();
}

class _StaffAddFoodScreenState extends State<StaffAddFoodScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  CategoryModel? _selectedCategory;
  bool _isAvailable = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<FoodProvider>();
      if (provider.categories.isEmpty && !provider.isLoading) {
        provider.loadCategories();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a category'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
      return;
    }

    final foodProvider = context.read<FoodProvider>();
    try {
      await foodProvider.createFood(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        price: double.parse(_priceController.text),
        categoryId: _selectedCategory!.id,
        isAvailable: _isAvailable,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Food item created successfully'),
            backgroundColor: AppConstants.successColor,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to create food item: $e'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text('Add Food Item'),
      ),
      body: Consumer<FoodProvider>(
        builder: (context, foodProvider, child) {
          if (foodProvider.categories.isEmpty) {
            if (foodProvider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_outlined,
                      size: 48,
                      color: AppConstants.textSecondaryColor,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      foodProvider.errorMessage ??
                          'Could not load food categories.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppConstants.textPrimaryColor,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const SizedBox(height: 16),
                    CustomButton(
                      text: 'Retry',
                      onPressed: () => foodProvider.loadCategories(),
                      isFullWidth: false,
                    ),
                  ],
                ),
              ),
            );
          }

          return Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CustomTextField(
                    controller: _nameController,
                    label: 'Food Name',
                    hint: 'Enter food name',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter food name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _descriptionController,
                    label: 'Description',
                    hint: 'Enter description',
                    maxLines: 3,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter description';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _priceController,
                    label: 'Price (NPR)',
                    hint: 'Enter price',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter price';
                      }
                      final price = double.tryParse(value);
                      if (price == null || price <= 0) {
                        return 'Please enter a valid price greater than 0';
                      }
                      if (price > 999999) {
                        return 'Price is too large';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Category',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppConstants.textPrimaryColor,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<CategoryModel>(
                    initialValue: _selectedCategory,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppConstants.surfaceColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppConstants.dividerColor),
                      ),
                    ),
                    items: foodProvider.categories.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(category.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedCategory = value);
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Please select a category';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Checkbox(
                        value: _isAvailable,
                        onChanged: (value) {
                          setState(() => _isAvailable = value ?? true);
                        },
                      ),
                      const Text(
                        'Available',
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  CustomButton(
                    text: 'Create Food Item',
                    onPressed: _handleSubmit,
                    isLoading: foodProvider.isLoading,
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

/// Staff screen for editing a food item
class StaffEditFoodScreen extends StatefulWidget {
  const StaffEditFoodScreen({super.key});

  @override
  State<StaffEditFoodScreen> createState() => _StaffEditFoodScreenState();
}

class _StaffEditFoodScreenState extends State<StaffEditFoodScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  CategoryModel? _selectedCategory;
  bool _isAvailable = true;
  bool _hasLoadedFood = false;
  FoodModel? _food;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasLoadedFood) return;
    // Safely resolve the food passed as route arguments.
    //
    // The previous `ModalRoute.of(context)!.settings.arguments as FoodModel`
    // crashed with `type 'Null' is not a subtype of type 'FoodModel' in type
    // cast` on a null / invalid argument. FoodModel.tryParse returns null
    // instead, which we handle gracefully below.
    final food =
        FoodModel.tryParse(ModalRoute.of(context)?.settings.arguments);
    _food = food;
    if (food != null) {
      _nameController.text = food.name;
      _descriptionController.text = food.description;
      _priceController.text = _formatPriceInput(food.price);
      _isAvailable = food.isAvailable;

      // Categories may not be loaded yet (e.g. deep link into this screen).
      // Load them, then preselect the category this food already belongs to.
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        final provider = context.read<FoodProvider>();
        if (provider.categories.isEmpty) {
          await provider.loadCategories();
        }
        if (!mounted) return;
        CategoryModel? match;
        for (final category in provider.categories) {
          if (category.id == food.categoryId) {
            match = category;
            break;
          }
        }
        if (match != null && mounted) {
          setState(() => _selectedCategory = match);
        }
      });
    }
    _hasLoadedFood = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a category'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
      return;
    }

    // Safely use the food resolved in didChangeDependencies; never cast a
    // possibly-null route argument to FoodModel.
    final food = _food;
    if (food == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Food item could not be loaded.'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
      return;
    }
    final foodProvider = context.read<FoodProvider>();
    try {
      await foodProvider.updateFood(
        foodId: food.id,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        price: double.parse(_priceController.text),
        categoryId: _selectedCategory!.id,
        isAvailable: _isAvailable,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Food item updated successfully'),
            backgroundColor: AppConstants.successColor,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update food item: $e'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Gracefully handle a missing / invalid food argument instead of crashing.
    if (_food == null) {
      return Scaffold(
        backgroundColor: AppConstants.backgroundColor,
        appBar: AppBar(title: const Text('Edit Food Item')),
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
        title: const Text('Edit Food Item'),
      ),
      body: Consumer<FoodProvider>(
        builder: (context, foodProvider, child) {
          if (foodProvider.categories.isEmpty) {
            if (foodProvider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_outlined,
                      size: 48,
                      color: AppConstants.textSecondaryColor,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      foodProvider.errorMessage ??
                          'Could not load food categories.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppConstants.textPrimaryColor,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const SizedBox(height: 16),
                    CustomButton(
                      text: 'Retry',
                      onPressed: () => foodProvider.loadCategories(),
                      isFullWidth: false,
                    ),
                  ],
                ),
              ),
            );
          }

          return Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CustomTextField(
                    controller: _nameController,
                    label: 'Food Name',
                    hint: 'Enter food name',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter food name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _descriptionController,
                    label: 'Description',
                    hint: 'Enter description',
                    maxLines: 3,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter description';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _priceController,
                    label: 'Price (NPR)',
                    hint: 'Enter price',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter price';
                      }
                      final price = double.tryParse(value);
                      if (price == null || price <= 0) {
                        return 'Please enter a valid price greater than 0';
                      }
                      if (price > 999999) {
                        return 'Price is too large';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Category',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppConstants.textPrimaryColor,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<CategoryModel>(
                    initialValue: _selectedCategory,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppConstants.surfaceColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppConstants.dividerColor),
                      ),
                    ),
                    items: foodProvider.categories.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(category.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedCategory = value);
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Please select a category';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Checkbox(
                        value: _isAvailable,
                        onChanged: (value) {
                          setState(() => _isAvailable = value ?? true);
                        },
                      ),
                      const Text(
                        'Available',
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  CustomButton(
                    text: 'Update Food Item',
                    onPressed: _handleSubmit,
                    isLoading: foodProvider.isLoading,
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

/// Keeps the exact price when editing: 100 -> "100", 8.99 -> "8.99".
String _formatPriceInput(double value) {
  return value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(2);
}
