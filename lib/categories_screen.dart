import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'models.dart';
import 'seed_data.dart';
import 'shared_widgets.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _db = FirebaseFirestore.instance;
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  bool _saving = false;
  bool _seeding = false;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _categoriesStream =
      _db.collection('categories').orderBy('name').snapshots();

  Future<void> _addCategory() async {
    if (!_formKey.currentState!.validate()) return;
    final name = _name.text.trim();
    setState(() => _saving = true);
    try {
      final existing = await _db.collection('categories').get();
      final duplicate = existing.docs.any(
        (doc) =>
            (doc.data()['name'] ?? '').toString().toLowerCase() ==
            name.toLowerCase(),
      );
      if (duplicate) {
        if (mounted) showMessage(context, '"$name" already exists.');
        return;
      }
      final ref = _db.collection('categories').doc();
      await ref.set(EquipmentCategory(id: ref.id, name: name).toMap());
      _name.clear();
      if (mounted) showMessage(context, 'Category "$name" added.');
    } catch (e) {
      if (mounted) showMessage(context, 'Could not add the category.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteCategory(EquipmentCategory category) async {
    final used = await _db
        .collection('equipment')
        .where('categoryId', isEqualTo: category.id)
        .limit(1)
        .get();
    if (!mounted) return;
    if (used.docs.isNotEmpty) {
      showMessage(
        context,
        'Move or delete the equipment in "${category.name}" first.',
      );
      return;
    }
    final ok = await confirmDialog(
      context,
      title: 'Delete category',
      message: 'Delete "${category.name}"?',
      confirmText: 'Delete',
      destructive: true,
    );
    if (!ok) return;
    await _db.collection('categories').doc(category.id).delete();
    if (mounted) showMessage(context, 'Category deleted.');
  }

  Future<void> _seed() async {
    setState(() => _seeding = true);
    try {
      await seedSampleData();
      if (mounted) showMessage(context, 'Sample categories and equipment added.');
    } catch (e) {
      if (mounted) showMessage(context, 'Could not load sample data.');
    } finally {
      if (mounted) setState(() => _seeding = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'New category name',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter a category name'
                          : null,
                      onFieldSubmitted: (_) => _saving ? null : _addCategory(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    height: 56,
                    child: FilledButton.icon(
                      onPressed: _saving ? null : _addCategory,
                      icon: const Icon(Icons.add),
                      label: const Text('Add'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _categoriesStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const EmptyMessage(
                    icon: Icons.error_outline,
                    text: 'Could not load categories.',
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final categories = snapshot.data!.docs
                    .map(EquipmentCategory.fromDoc)
                    .toList();
                if (categories.isEmpty) {
                  return EmptyMessage(
                    icon: Icons.category_outlined,
                    text: 'No categories yet.\nAdd one above or load the sample data.',
                    action: FilledButton.tonalIcon(
                      onPressed: _seeding ? null : _seed,
                      icon: const Icon(Icons.download),
                      label: Text(_seeding ? 'Loading...' : 'Load sample data'),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: categories.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return ListTile(
                      leading: CircleAvatar(
                        child: Icon(categoryIcon(category.name)),
                      ),
                      title: Text(category.name),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Delete',
                        onPressed: () => _deleteCategory(category),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
