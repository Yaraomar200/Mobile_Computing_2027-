import 'package:cloud_firestore/cloud_firestore.dart';

class EquipmentCategory {
  final String id;
  final String name;

  const EquipmentCategory({required this.id, required this.name});

  factory EquipmentCategory.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return EquipmentCategory(id: doc.id, name: (data['name'] ?? '') as String);
  }

  Map<String, dynamic> toMap() => {'id': id, 'name': name};
}

class Equipment {
  final String id;
  final String name;
  final String categoryId;
  final String barcode;
  final double rentalPrice;
  final int availableQuantity;
  final String imageUrl;

  const Equipment({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.barcode,
    required this.rentalPrice,
    required this.availableQuantity,
    required this.imageUrl,
  });

  factory Equipment.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Equipment(
      id: doc.id,
      name: (data['name'] ?? '') as String,
      categoryId: (data['categoryId'] ?? '') as String,
      barcode: (data['barcode'] ?? '') as String,
      rentalPrice: (data['rentalPrice'] as num?)?.toDouble() ?? 0,
      availableQuantity: (data['availableQuantity'] as num?)?.toInt() ?? 0,
      imageUrl: (data['imageUrl'] ?? '') as String,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'categoryId': categoryId,
    'barcode': barcode,
    'rentalPrice': rentalPrice,
    'availableQuantity': availableQuantity,
    'imageUrl': imageUrl,
  };
}

class RentalItem {
  final String equipmentId;
  final String name;
  final int qty;
  final double price;

  const RentalItem({
    required this.equipmentId,
    required this.name,
    required this.qty,
    required this.price,
  });

  factory RentalItem.fromMap(Map<String, dynamic> map) {
    return RentalItem(
      equipmentId: (map['equipmentId'] ?? '') as String,
      name: (map['name'] ?? '') as String,
      qty: (map['qty'] as num?)?.toInt() ?? 0,
      price: (map['price'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
    'equipmentId': equipmentId,
    'name': name,
    'qty': qty,
    'price': price,
  };

  double get subtotal => price * qty;
}

class Rental {
  static const String statusRented = 'rented';
  static const String statusReturned = 'returned';

  final String id;
  final String userId;
  final List<RentalItem> items;
  final double totalCost;
  final DateTime? createdAt;
  final DateTime? returnedAt;
  final String status;

  const Rental({
    required this.id,
    required this.userId,
    required this.items,
    required this.totalCost,
    required this.createdAt,
    required this.returnedAt,
    required this.status,
  });

  factory Rental.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final rawItems = (data['items'] as List<dynamic>?) ?? [];
    return Rental(
      id: doc.id,
      userId: (data['userId'] ?? '') as String,
      items: rawItems
          .map((e) => RentalItem.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      totalCost: (data['totalCost'] as num?)?.toDouble() ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      returnedAt: (data['returnedAt'] as Timestamp?)?.toDate(),
      status: (data['status'] ?? statusRented) as String,
    );
  }

  bool get isReturned => status == statusReturned;

  int get totalPieces => items.fold<int>(0, (count, item) => count + item.qty);
}
