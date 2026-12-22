import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'cart_screen.dart';
import 'models.dart';
import 'product_details_screen.dart';
import 'shared_widgets.dart';

class CategoryProductsScreen extends StatelessWidget {
  final EquipmentCategory category;

  const CategoryProductsScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(category.name),
        actions: const [CartIconButton()],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('equipment')
            .where('categoryId', isEqualTo: category.id)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const EmptyMessage(
              icon: Icons.error_outline,
              text: 'Could not load products.',
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data!.docs.map(Equipment.fromDoc).toList()
            ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
          if (items.isEmpty) {
            return EmptyMessage(
              icon: categoryIcon(category.name),
              text: 'No products in ${category.name} yet.',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final equipment = items[index];
              return EquipmentListTile(
                equipment: equipment,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        ProductDetailsScreen(equipmentId: equipment.id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
