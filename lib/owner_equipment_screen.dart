import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'equipment_form_screen.dart';
import 'models.dart';
import 'shared_widgets.dart';

class OwnerEquipmentScreen extends StatelessWidget {
  const OwnerEquipmentScreen({super.key});

  Future<void> _delete(BuildContext context, Equipment equipment) async {
    final ok = await confirmDialog(
      context,
      title: 'Delete equipment',
      message: 'Delete "${equipment.name}"? This cannot be undone.',
      confirmText: 'Delete',
      destructive: true,
    );
    if (!ok) return;
    try {
      await FirebaseFirestore.instance
          .collection('equipment')
          .doc(equipment.id)
          .delete();
      if (context.mounted) showMessage(context, '"${equipment.name}" deleted.');
    } catch (e) {
      if (context.mounted) showMessage(context, 'Could not delete the item.');
    }
  }

  void _openForm(BuildContext context, [Equipment? equipment]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EquipmentFormScreen(equipment: equipment),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Equipment')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add equipment'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: db.collection('categories').snapshots(),
        builder: (context, categorySnap) {
          final categoryDocs =
              categorySnap.data?.docs ??
              <QueryDocumentSnapshot<Map<String, dynamic>>>[];
          final categoryNames = <String, String>{
            for (final doc in categoryDocs)
              doc.id: (doc.data()['name'] ?? '') as String,
          };
          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: db.collection('equipment').orderBy('name').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const EmptyMessage(
                  icon: Icons.error_outline,
                  text: 'Could not load equipment.',
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final items = snapshot.data!.docs.map(Equipment.fromDoc).toList();
              if (items.isEmpty) {
                return const EmptyMessage(
                  icon: Icons.inventory_2_outlined,
                  text: 'No equipment yet.\nTap "Add equipment" to create one.',
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final e = items[index];
                  final categoryName =
                      categoryNames[e.categoryId] ?? 'No category';
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                      leading: EquipmentImage(url: e.imageUrl),
                      title: Text(e.name),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('$categoryName  •  Barcode ${e.barcode}'),
                          Text('${formatMoney(e.rentalPrice)} / rental'),
                          StockText(quantity: e.availableQuantity),
                        ],
                      ),
                      isThreeLine: true,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            tooltip: 'Edit',
                            onPressed: () => _openForm(context, e),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            tooltip: 'Delete',
                            onPressed: () => _delete(context, e),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
