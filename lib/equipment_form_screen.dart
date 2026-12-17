import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'models.dart';
import 'shared_widgets.dart';

class EquipmentFormScreen extends StatefulWidget {
  final Equipment? equipment;

  const EquipmentFormScreen({super.key, this.equipment});

  @override
  State<EquipmentFormScreen> createState() => _EquipmentFormScreenState();
}

class _EquipmentFormScreenState extends State<EquipmentFormScreen> {
  final _db = FirebaseFirestore.instance;
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _barcode = TextEditingController();
  final _price = TextEditingController();
  final _quantity = TextEditingController();
  final _imageUrl = TextEditingController();
  String? _categoryId;
  bool _saving = false;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _categoriesStream =
      _db.collection('categories').orderBy('name').snapshots();

  bool get _isEditing => widget.equipment != null;

  @override
  void initState() {
    super.initState();
    final e = widget.equipment;
    if (e != null) {
      _name.text = e.name;
      _barcode.text = e.barcode;
      _price.text = e.rentalPrice.toStringAsFixed(2);
      _quantity.text = e.availableQuantity.toString();
      _imageUrl.text = e.imageUrl;
      _categoryId = e.categoryId;
    }
  }

  Future<bool> _barcodeTaken(String barcode) async {
    final result = await _db
        .collection('equipment')
        .where('barcode', isEqualTo: barcode)
        .get();
    return result.docs.any((doc) => doc.id != widget.equipment?.id);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final barcode = _barcode.text.trim();
      if (await _barcodeTaken(barcode)) {
        if (mounted) {
          showMessage(context, 'Another item already uses this barcode.');
        }
        return;
      }
      final ref = _isEditing
          ? _db.collection('equipment').doc(widget.equipment!.id)
          : _db.collection('equipment').doc();
      final equipment = Equipment(
        id: ref.id,
        name: _name.text.trim(),
        categoryId: _categoryId!,
        barcode: barcode,
        rentalPrice: double.parse(_price.text.trim()),
        availableQuantity: int.parse(_quantity.text.trim()),
        imageUrl: _imageUrl.text.trim(),
      );
      if (_isEditing) {
        await ref.update(equipment.toMap());
      } else {
        await ref.set(equipment.toMap());
      }
      if (!mounted) return;
      showMessage(
        context,
        _isEditing ? 'Equipment updated.' : 'Equipment added.',
      );
      Navigator.pop(context);
    } catch (e) {
      if (mounted) showMessage(context, 'Could not save the equipment.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _barcode.dispose();
    _price.dispose();
    _quantity.dispose();
    _imageUrl.dispose();
    super.dispose();
  }

  Widget _categoryDropdown() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _categoriesStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const LinearProgressIndicator();
        final categories = snapshot.data!.docs
            .map(EquipmentCategory.fromDoc)
            .toList();
        if (categories.isEmpty) {
          return const Text(
            'No categories yet. Create one from the Categories screen first.',
          );
        }
        final selected = categories.any((c) => c.id == _categoryId)
            ? _categoryId
            : null;
        return DropdownButtonFormField<String>(
          initialValue: selected,
          decoration: const InputDecoration(
            labelText: 'Category',
            border: OutlineInputBorder(),
          ),
          items: categories
              .map(
                (c) => DropdownMenuItem(
                  value: c.id,
                  child: Row(
                    children: [
                      Icon(categoryIcon(c.name), size: 20),
                      const SizedBox(width: 8),
                      Text(c.name),
                    ],
                  ),
                ),
              )
              .toList(),
          onChanged: (v) => setState(() => _categoryId = v),
          validator: (v) => v == null ? 'Choose a category' : null,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Equipment' : 'Add Equipment'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: EquipmentImage(
                url: _imageUrl.text,
                width: 140,
                height: 140,
                radius: 16,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
            ),
            const SizedBox(height: 12),
            _categoryDropdown(),
            const SizedBox(height: 12),
            TextFormField(
              controller: _barcode,
              decoration: const InputDecoration(
                labelText: 'Barcode',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.qr_code),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a barcode' : null,
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _price,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Rental price (EGP)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final value = double.tryParse(v?.trim() ?? '');
                      if (value == null) return 'Enter a number';
                      if (value <= 0) return 'Must be above 0';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _quantity,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Available quantity',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final value = int.tryParse(v?.trim() ?? '');
                      if (value == null) return 'Enter a whole number';
                      if (value < 0) return 'Cannot be negative';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _imageUrl,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Image URL (optional)',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.image_outlined),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const CircularProgressIndicator()
                    : Text(_isEditing ? 'Save changes' : 'Add equipment'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
