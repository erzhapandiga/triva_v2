import 'package:material_ui/material_ui.dart';
import 'product.dart';

class CartItem {
  CartItem({
    required this.id,
    required this.product,
    required this.selectedStorage,
    required this.selectedColorName,
    required this.selectedColor,
    this.quantity = 1,
    this.isSelected = true,
  });

  final String id;
  final IPhoneProduct product;
  final String selectedStorage;
  final String selectedColorName;
  final Color selectedColor;
  int quantity;
  bool isSelected;

  int get unitPrice => product.price;
  int get lineTotal => unitPrice * quantity;
}
