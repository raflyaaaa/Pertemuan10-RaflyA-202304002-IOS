import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  Map<String, CartItem> get items => _items;

  int get itemCount {
    int count = 0;
    _items.forEach((key, cartItem) {
      count += cartItem.quantity;
    });
    return count;
  }

  double get totalPrice {
    double total = 0.0;
    _items.forEach((key, cartItem) {
      total += cartItem.product.price * cartItem.quantity;
    });
    return total;
  }

  Future<void> saveCart() async {
    final prefs = await SharedPreferences.getInstance();

    List<String> cartData = [];

    _items.forEach((key, item) {
      cartData.add(
        '${item.product.id}|'
        '${item.product.name}|'
        '${item.product.price}|'
        '${item.quantity}',
      );
    });

    await prefs.setStringList('cart_items', cartData);
  }

  Future<void> loadCart() async {
    final prefs = await SharedPreferences.getInstance();

    final cartData = prefs.getStringList('cart_items');

    if (cartData == null) return;

    _items.clear();

    for (var item in cartData) {
      final parts = item.split('|');

      final product = Product(
        id: parts[0],
        name: parts[1],
        price: double.parse(parts[2]),
      );

      _items.putIfAbsent(
        product.id,
        () => CartItem(
          product: product,
          quantity: int.parse(parts[3]),
        ),
      );
    }

    notifyListeners();
  }

  Future<void> addToCart(Product product) async {
  if (_items.containsKey(product.id)) {
    _items[product.id]!.quantity += 1;
  } else {
    _items.putIfAbsent(
      product.id,
      () => CartItem(product: product, quantity: 1),
    );
  }

    await saveCart();
    notifyListeners();
  }

  Future<void> decrementQuantity(String productId) async {
  if (!_items.containsKey(productId)) return;

  if (_items[productId]!.quantity > 1) {
    _items[productId]!.quantity -= 1;
  } else {
    _items.remove(productId);
  }

    await saveCart();
    notifyListeners();
  }

  Future<void> clearCart() async {
  _items.clear();

    await saveCart();
    notifyListeners();
  }

}