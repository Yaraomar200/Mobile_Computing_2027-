import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'models.dart';
import 'shared_widgets.dart';

class ProductDetailsScreen extends StatelessWidget {
  final String equipmentId;

  const ProductDetailsScreen({super.key, required this.equipmentId});

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Product Details')),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: db.collection('equipment').doc(equipmentId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const EmptyMessage(
              icon: Icons.error_outline,
              text: 'Could not load this product.',
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.data!.exists) {
            return const EmptyMessage(
              icon: Icons.inventory_2_outlined,
              text: 'This product is no longer available.',
            );
          }
          final equipment = Equipment.fromDoc(snapshot.data!);
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              EquipmentImage(
                url: equipment.imageUrl,
                width: double.infinity,
                height: 240,
                radius: 16,
              ),
              const SizedBox(height: 20),
              Text(
                equipment.name,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: db
                    .collection('categories')
                    .doc(equipment.categoryId.isEmpty
                        ? '_none'
                        : equipment.categoryId)
                    .snapshots(),
                builder: (context, categorySnap) {
                  final name =
                      (categorySnap.data?.data()?['name'] ?? '') as String;
                  if (name.isEmpty) return const SizedBox.shrink();
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Chip(
                      avatar: Icon(categoryIcon(name), size: 18),
                      label: Text(name),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.payments_outlined),
                      title: const Text('Rental price'),
                      trailing: Text(
                        formatMoney(equipment.rentalPrice),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.inventory_2_outlined),
                      title: const Text('Availability'),
                      trailing: StockText(
                        quantity: equipment.availableQuantity,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.qr_code),
                      title: const Text('Barcode'),
                      trailing: Text(equipment.barcode),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
