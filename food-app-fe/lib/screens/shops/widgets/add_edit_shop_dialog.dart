import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../utils/constants.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/gradient_button.dart';
import '../../../providers/shop_provider.dart';
import '../../../providers/food_beverage_provider.dart';
import '../../../models/shop_model.dart';
import '../../../models/shop_item.dart';

class AddEditShopDialog extends StatefulWidget {
  final ShopModel? shop;

  const AddEditShopDialog({super.key, this.shop});

  @override
  State<AddEditShopDialog> createState() => _AddEditShopDialogState();
}

class _AddEditShopDialogState extends State<AddEditShopDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final Map<int, TextEditingController> _priceControllers = {};
  final Set<int> _selectedFBIds = {};
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.shop != null) {
      _nameController.text = widget.shop!.name;
      for (var item in widget.shop!.foodBeverages) {
        _selectedFBIds.add(item.foodBeverageId);
        _priceControllers[item.foodBeverageId] = TextEditingController(
          text: item.price.toStringAsFixed(2),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    for (var controller in _priceControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _toggleFBItem(int fbId) {
    setState(() {
      if (_selectedFBIds.contains(fbId)) {
        _selectedFBIds.remove(fbId);
        _priceControllers[fbId]?.dispose();
        _priceControllers.remove(fbId);
      } else {
        _selectedFBIds.add(fbId);
        _priceControllers[fbId] = TextEditingController(text: '0.00');
      }
    });
  }

  Future<void> _saveShop() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedFBIds.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select at least one item'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      setState(() => _isSaving = true);

      final fbProvider =
          Provider.of<FoodBeverageProvider>(context, listen: false);
      final shopItems = _selectedFBIds.map((fbId) {
        final fb = fbProvider.findById(fbId);
        final price =
            double.tryParse(_priceControllers[fbId]?.text ?? '0') ?? 0.0;
        return ShopItem(
          foodBeverageId: fbId,
          name: fb?.name ?? '',
          price: price,
        );
      }).toList();

      final shopProvider = Provider.of<ShopProvider>(context, listen: false);

      try {
        if (widget.shop == null) {
          await shopProvider.addShop(_nameController.text.trim(), shopItems);
        } else {
          await shopProvider.updateShop(
            widget.shop!.id,
            _nameController.text.trim(),
            shopItems,
          );
        }

        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(widget.shop == null
                  ? 'Shop added successfully!'
                  : 'Shop updated successfully!'),
              backgroundColor: AppColors.darkBlue,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to save shop: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isSaving = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title:
          Text(widget.shop == null ? AppStrings.addShop : AppStrings.editShop),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextField(
                label: AppStrings.shopName,
                controller: _nameController,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a shop name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              const Text(
                'Select Food & Beverages:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Consumer<FoodBeverageProvider>(
                builder: (context, fbProvider, _) {
                  if (fbProvider.items.isEmpty) {
                    return const Text(
                      'No items available. Add food/beverage items first.',
                      style: TextStyle(color: AppColors.grey),
                    );
                  }

                  return Column(
                    children: fbProvider.items.map((fb) {
                      final isSelected = _selectedFBIds.contains(fb.id);
                      return Column(
                        children: [
                          CheckboxListTile(
                            title: Text(fb.name),
                            value: isSelected,
                            activeColor: AppColors.darkBlue,
                            onChanged: _isSaving ? null : (value) => _toggleFBItem(fb.id),
                            controlAffinity: ListTileControlAffinity.leading,
                          ),
                          if (isSelected)
                            Padding(
                              padding: const EdgeInsets.only(
                                  left: 16, right: 16, bottom: 8),
                              child: TextFormField(
                                controller: _priceControllers[fb.id],
                                decoration: InputDecoration(
                                  labelText: 'Price (${AppStrings.rs})',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  isDense: true,
                                ),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                        decimal: true),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'^\d*\.?\d{0,2}')),
                                ],
                                enabled: !_isSaving,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Enter price';
                                  }
                                  final price = double.tryParse(value);
                                  if (price == null || price <= 0) {
                                    return 'Invalid price';
                                  }
                                  return null;
                                },
                              ),
                            ),
                        ],
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text(
            AppStrings.cancel,
            style: TextStyle(color: AppColors.grey),
          ),
        ),
        _isSaving
            ? const Padding(
                padding: EdgeInsets.all(8.0),
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            : GradientButton(
                text: AppStrings.save,
                onPressed: _saveShop,
              ),
      ],
    );
  }
}
