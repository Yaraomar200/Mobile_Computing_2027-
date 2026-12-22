import 'package:cloud_firestore/cloud_firestore.dart';

import 'cart_provider.dart';
import 'models.dart';

class RentalException implements Exception {
  final String message;

  RentalException(this.message);

  @override
  String toString() => message;
}

class RentalService {
  final _db = FirebaseFirestore.instance;

  Future<Rental> submitRental(String userId, List<CartItem> cart) async {
    if (cart.isEmpty) throw RentalException('Your cart is empty.');
    final rentalRef = _db.collection('rentals').doc();
    String? problem;
    var items = <RentalItem>[];
    var total = 0.0;

    await _db.runTransaction((tx) async {
      problem = null;
      items = [];
      total = 0;

      final snaps = <DocumentSnapshot<Map<String, dynamic>>>[];
      for (final cartItem in cart) {
        final ref = _db.collection('equipment').doc(cartItem.equipment.id);
        snaps.add(await tx.get(ref));
      }

      final stock = <int>[];
      for (var i = 0; i < cart.length; i++) {
        if (!snaps[i].exists) {
          problem = '${cart[i].equipment.name} is no longer available.';
          return;
        }
        final equipment = Equipment.fromDoc(snaps[i]);
        if (equipment.availableQuantity < cart[i].qty) {
          problem = equipment.availableQuantity == 0
              ? '${equipment.name} is out of stock.'
              : 'Only ${equipment.availableQuantity} left of ${equipment.name}.';
          return;
        }
        stock.add(equipment.availableQuantity);
        items.add(
          RentalItem(
            equipmentId: equipment.id,
            name: equipment.name,
            qty: cart[i].qty,
            price: equipment.rentalPrice,
          ),
        );
        total += equipment.rentalPrice * cart[i].qty;
      }

      for (var i = 0; i < cart.length; i++) {
        tx.update(snaps[i].reference, {
          'availableQuantity': stock[i] - cart[i].qty,
        });
      }

      tx.set(rentalRef, {
        'id': rentalRef.id,
        'userId': userId,
        'items': items.map((item) => item.toMap()).toList(),
        'totalCost': total,
        'createdAt': FieldValue.serverTimestamp(),
        'returnedAt': null,
        'status': Rental.statusRented,
      });
    });

    final error = problem;
    if (error != null) throw RentalException(error);

    return Rental(
      id: rentalRef.id,
      userId: userId,
      items: items,
      totalCost: total,
      createdAt: DateTime.now(),
      returnedAt: null,
      status: Rental.statusRented,
    );
  }

  Future<void> markReturned(String rentalId) async {
    final rentalRef = _db.collection('rentals').doc(rentalId);
    String? problem;

    await _db.runTransaction((tx) async {
      problem = null;

      final rentalSnap = await tx.get(rentalRef);
      if (!rentalSnap.exists) {
        problem = 'This rental no longer exists.';
        return;
      }
      final rental = Rental.fromDoc(rentalSnap);
      if (rental.isReturned) {
        problem = 'This rental was already returned.';
        return;
      }

      final equipmentRefs = rental.items
          .map((item) => _db.collection('equipment').doc(item.equipmentId))
          .toList();
      final equipmentSnaps = <DocumentSnapshot<Map<String, dynamic>>>[];
      for (final ref in equipmentRefs) {
        equipmentSnaps.add(await tx.get(ref));
      }

      for (var i = 0; i < rental.items.length; i++) {
        if (equipmentSnaps[i].exists) {
          tx.update(equipmentRefs[i], {
            'availableQuantity': FieldValue.increment(rental.items[i].qty),
          });
        }
      }

      tx.update(rentalRef, {
        'status': Rental.statusReturned,
        'returnedAt': FieldValue.serverTimestamp(),
      });
    });

    final error = problem;
    if (error != null) throw RentalException(error);
  }
}
