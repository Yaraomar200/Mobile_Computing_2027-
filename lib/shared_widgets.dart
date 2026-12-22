import 'package:material_ui/material_ui.dart';

import 'models.dart';

String formatMoney(double value) => 'EGP ${value.toStringAsFixed(2)}';

String formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';

String formatTime(DateTime date) {
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

IconData categoryIcon(String name) {
  final n = name.toLowerCase();
  if (n.contains('racket')) return Icons.sports_tennis;
  if (n.contains('ball')) return Icons.sports_baseball;
  if (n.contains('shoe')) return Icons.directions_run;
  if (n.contains('bag')) return Icons.backpack;
  if (n.contains('access')) return Icons.watch;
  return Icons.category;
}

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmText = 'Yes',
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                  foregroundColor: Theme.of(context).colorScheme.onError,
                )
              : null,
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirmText),
        ),
      ],
    ),
  );
  return result ?? false;
}

class EquipmentImage extends StatelessWidget {
  final String url;
  final double width;
  final double height;
  final double radius;

  const EquipmentImage({
    super.key,
    required this.url,
    this.width = 56,
    this.height = 56,
    this.radius = 8,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final placeholder = Container(
      width: width,
      height: height,
      color: scheme.surfaceContainerHighest,
      child: Icon(
        Icons.sports_tennis,
        size: height * 0.45,
        color: scheme.onSurfaceVariant,
      ),
    );
    final link = url.trim();
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: link.isEmpty
          ? placeholder
          : Image.network(
              link,
              width: width,
              height: height,
              fit: BoxFit.cover,
              webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
              errorBuilder: (context, error, stackTrace) => placeholder,
            ),
    );
  }
}

class EmptyMessage extends StatelessWidget {
  final IconData icon;
  final String text;
  final Widget? action;

  const EmptyMessage({
    super.key,
    required this.icon,
    required this.text,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

class QuantityStepper extends StatelessWidget {
  final int value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  const QuantityStepper({
    super.key,
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove),
            tooltip: 'Decrease',
            onPressed: onMinus,
          ),
          SizedBox(
            width: 28,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Increase',
            onPressed: onPlus,
          ),
        ],
      ),
    );
  }
}

class StockText extends StatelessWidget {
  final int quantity;

  const StockText({super.key, required this.quantity});

  @override
  Widget build(BuildContext context) {
    final out = quantity <= 0;
    return Text(
      out ? 'Out of stock' : '$quantity available',
      style: TextStyle(
        color: out ? Theme.of(context).colorScheme.error : Colors.green[700],
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class EquipmentListTile extends StatelessWidget {
  final Equipment equipment;
  final VoidCallback onTap;

  const EquipmentListTile({
    super.key,
    required this.equipment,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: EquipmentImage(url: equipment.imageUrl),
        title: Text(equipment.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${formatMoney(equipment.rentalPrice)} / rental'),
            StockText(quantity: equipment.availableQuantity),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
