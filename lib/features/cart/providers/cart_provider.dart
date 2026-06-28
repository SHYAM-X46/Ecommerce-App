import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../products/models/product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  Map<String, dynamic> toJson() {
    return {
      'product': product.toJson(),
      'quantity': quantity,
    };
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      product: Product.fromJson(json['product'] as Map<String, dynamic>),
      quantity: json['quantity'] as int,
    );
  }
}

class CartProvider extends ChangeNotifier {
  static const String _cartKey = 'cart_items';
  final Map<int, CartItem> _items = {};

  CartProvider() {
    _loadCart();
  }

  Map<int, CartItem> get items => _items;

  List<CartItem> get cartList => _items.values.toList();

  int get totalItems {
    return _items.values.fold(0, (sum, item) => sum + item.quantity);
  }

  double get totalPrice {
    return _items.values.fold(0.0, (sum, item) => sum + (item.product.price * item.quantity));
  }

  Future<void> _loadCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stringList = prefs.getStringList(_cartKey);
      if (stringList != null) {
        _items.clear();
        for (final itemStr in stringList) {
          try {
            final itemJson = jsonDecode(itemStr) as Map<String, dynamic>;
            final item = CartItem.fromJson(itemJson);
            _items[item.product.id] = item;
          } catch (e) {
            // ignore malformed entry
          }
        }
        notifyListeners();
      }
    } catch (e) {
      // ignore shared preferences storage read issues
    }
  }

  Future<void> _saveCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stringList = _items.values.map((item) => jsonEncode(item.toJson())).toList();
      await prefs.setStringList(_cartKey, stringList);
    } catch (e) {
      // ignore shared preferences storage write issues
    }
  }

  void addToCart(Product product) {
    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity += 1;
    } else {
      _items[product.id] = CartItem(product: product);
    }
    notifyListeners();
    _saveCart();
  }

  void removeFromCart(int productId) {
    if (!_items.containsKey(productId)) return;

    if (_items[productId]!.quantity > 1) {
      _items[productId]!.quantity -= 1;
    } else {
      _items.remove(productId);
    }
    notifyListeners();
    _saveCart();
  }

  void removeProductCompletely(int productId) {
    _items.remove(productId);
    notifyListeners();
    _saveCart();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
    _saveCart();
  }
}
