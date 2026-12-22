import 'package:material_ui/material_ui.dart';

import 'models.dart';
import 'shared_widgets.dart';

class RentalConfirmationScreen extends StatelessWidget {
  final Rental rental;

  const RentalConfirmationScreen({super.key, required this.rental});

  @override
  Widget build(BuildContext context) {
    final date = rental.createdAt ?? DateTime.now();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rental Confirmed'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 96),
          const SizedBox(height: 12),
          const Text(
            'Your rental was submitted!',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Pick up your equipment from the facility desk.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.outline),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Rental ID: ${rental.id}'),
                  Text('Date: ${formatDate(date)} at ${formatTime(date)}'),
                  const Divider(height: 24),
                  for (final item in rental.items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(child: Text('${item.name} x ${item.qty}')),
                          Text(formatMoney(item.subtotal)),
                        ],
                      ),
                    ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        formatMoney(rental.totalCost),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
              child: const Text('Back to home'),
            ),
          ),
        ],
      ),
    );
  }
}
