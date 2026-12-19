import 'package:flutter/foundation.dart';

import 'models.dart';

class CartItem {
  final Equipment equipment;
  final int qty;

  const CartItem({required this.equipment, required this.qty});

  double get subtotal => equipment.rentalPrice * qty;

  bool get atStockLimit => qty >= equipment.availableQuantity;
}

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => List.unmodifiable(_items.values);

  bool get isEmpty => _items.isEmpty;

  int get totalPieces =>
      _items.values.fold<int>(0, (sum, item) => sum + item.qty);

  double get totalCost =>
      _items.values.fold<double>(0, (sum, item) => sum + item.subtotal);

  int quantityOf(String equipmentId) => _items[equipmentId]?.qty ?? 0;

  int add(Equipment equipment, int qty) {
    final current = quantityOf(equipment.id);
    final room = equipment.availableQuantity - current;
    if (qty <= 0 || room <= 0) return 0;
    final added = qty > room ? room : qty;
    _items[equipment.id] = CartItem(equipment: equipment, qty: current + added);
    notifyListeners();
    return added;
  }

  bool increase(String equipmentId) {
    final item = _items[equipmentId];
    if (item == null || item.atStockLimit) return false;
    _items[equipmentId] = CartItem(equipment: item.equipment, qty: item.qty + 1);
    notifyListeners();
    return true;
  }

  void decrease(String equipmentId) {
    final item = _items[equipmentId];
    if (item == null || item.qty <= 1) return;
    _items[equipmentId] = CartItem(equipment: item.equipment, qty: item.qty - 1);
    notifyListeners();
  }

  void remove(String equipmentId) {
    if (_items.remove(equipmentId) != null) notifyListeners();
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }
}
