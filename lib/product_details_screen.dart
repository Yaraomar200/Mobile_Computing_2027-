import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import 'cart_provider.dart';
import 'cart_screen.dart';
import 'models.dart';
import 'shared_widgets.dart';

class ProductDetailsScreen extends StatelessWidget {
  final String equipmentId;

  const ProductDetailsScreen({super.key, required this.equipmentId});

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Details'),
        actions: const [CartIconButton()],
      ),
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
              const SizedBox(height: 20),
              AddToCartSection(
                key: ValueKey(equipment.id),
                equipment: equipment,
              ),
            ],
          );
        },
      ),
    );
  }
}

class AddToCartSection extends StatefulWidget {
  final Equipment equipment;

  const AddToCartSection({super.key, required this.equipment});

  @override
  State<AddToCartSection> createState() => _AddToCartSectionState();
}

class _AddToCartSectionState extends State<AddToCartSection> {
  int _qty = 1;

  void _addToCart(CartProvider cart, int qty) {
    final added = cart.add(widget.equipment, qty);
    if (added == 0) {
      showMessage(context, 'No more stock available for this item.');
    } else if (added < qty) {
      showMessage(context, 'Only $added more could be added (stock limit).');
    } else {
      showMessage(context, 'Added $added x ${widget.equipment.name} to cart.');
    }
    setState(() => _qty = 1);
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final inCart = cart.quantityOf(widget.equipment.id);
    final room = widget.equipment.availableQuantity - inCart;
    final qty = room <= 0 ? 0 : (_qty > room ? room : _qty);

    if (widget.equipment.availableQuantity <= 0) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.block),
          title: Text('Out of stock right now. Please check back later.'),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (inCart > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'In your cart: $inCart',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        Row(
          children: [
            const Text('Quantity', style: TextStyle(fontSize: 16)),
            const Spacer(),
            QuantityStepper(
              value: qty,
              onMinus: qty > 1 ? () => setState(() => _qty = qty - 1) : null,
              onPlus: qty < room ? () => setState(() => _qty = qty + 1) : null,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Subtotal: ${formatMoney(widget.equipment.rentalPrice * qty)}',
          textAlign: TextAlign.end,
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 48,
          child: ElevatedButton.icon(
            onPressed: room > 0 ? () => _addToCart(cart, qty) : null,
            icon: const Icon(Icons.add_shopping_cart),
            label: Text(
              room > 0 ? 'Add to cart' : 'All available stock is in your cart',
            ),
          ),
        ),
      ],
    );
  }
}
