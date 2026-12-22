import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import 'cart_provider.dart';
import 'rental_confirmation_screen.dart';
import 'rental_service.dart';
import 'shared_widgets.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _submitting = false;

  Future<void> _submit(CartProvider cart) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      showMessage(context, 'Please log in again.');
      return;
    }
    final ok = await confirmDialog(
      context,
      title: 'Confirm rental',
      message:
          'Rent ${cart.totalPieces} piece(s) for ${formatMoney(cart.totalCost)}?',
      confirmText: 'Submit',
    );
    if (!ok || !mounted) return;

    setState(() => _submitting = true);
    try {
      final rental = await RentalService().submitRental(user.uid, cart.items);
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => RentalConfirmationScreen(rental: rental),
          ),
        );
      }
      cart.clear();
    } on RentalException catch (e) {
      if (mounted) showMessage(context, e.message);
    } catch (e) {
      if (mounted) {
        showMessage(context, 'Could not submit the rental. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Rental Cart')),
      body: cart.isEmpty
          ? EmptyMessage(
              icon: Icons.shopping_cart_outlined,
              text: 'Your cart is empty.',
              action: FilledButton.tonal(
                onPressed: () => Navigator.pop(context),
                child: const Text('Browse equipment'),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: cart.items.length,
                    itemBuilder: (context, index) =>
                        _CartItemCard(item: cart.items[index]),
                  ),
                ),
                _CartSummary(
                  cart: cart,
                  submitting: _submitting,
                  onSubmit: () => _submit(cart),
                ),
              ],
            ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final CartItem item;

  const _CartItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();
    final equipment = item.equipment;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            EquipmentImage(url: equipment.imageUrl, width: 64, height: 64),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    equipment.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${formatMoney(equipment.rentalPrice)} x ${item.qty} = ${formatMoney(item.subtotal)}',
                  ),
                  if (item.atStockLimit)
                    Text(
                      'Max available: ${equipment.availableQuantity}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  const SizedBox(height: 8),
                  QuantityStepper(
                    value: item.qty,
                    onMinus: item.qty > 1
                        ? () => cart.decrease(equipment.id)
                        : null,
                    onPlus: item.atStockLimit
                        ? null
                        : () => cart.increase(equipment.id),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Remove',
              onPressed: () {
                cart.remove(equipment.id);
                showMessage(context, '${equipment.name} removed from cart.');
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CartSummary extends StatelessWidget {
  final CartProvider cart;
  final bool submitting;
  final VoidCallback onSubmit;

  const _CartSummary({
    required this.cart,
    required this.submitting,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8,
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Items'),
                  Text('${cart.items.length}'),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total pieces'),
                  Text('${cart.totalPieces}'),
                ],
              ),
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total rental cost',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    formatMoney(cart.totalCost),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: submitting ? null : onSubmit,
                  child: submitting
                      ? const CircularProgressIndicator()
                      : const Text('Submit rental'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CartIconButton extends StatelessWidget {
  const CartIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CartProvider>().totalPieces;
    return IconButton(
      tooltip: 'Cart',
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.shopping_cart_outlined),
      ),
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CartScreen()),
      ),
    );
  }
}
