import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'cart_screen.dart';
import 'category_products_screen.dart';
import 'logout_button.dart';
import 'models.dart';
import 'player_history_screen.dart';
import 'search_screen.dart';
import 'shared_widgets.dart';

class PlayerHome extends StatelessWidget {
  const PlayerHome({super.key});

  void _openSearch(BuildContext context, {bool scan = false}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SearchScreen(startWithScanner: scan)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Player Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            tooltip: 'Scan barcode',
            onPressed: () => _openSearch(context, scan: true),
          ),
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'My rentals',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PlayerHistoryScreen()),
            ),
          ),
          const CartIconButton(),
          const LogoutButton(),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(4),
              onTap: () => _openSearch(context),
              child: const InputDecorator(
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.search),
                  suffixIcon: Icon(Icons.mic_none),
                ),
                child: Text('Search rackets, balls, shoes...'),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(
              'Categories',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('categories')
                  .orderBy('name')
                  .snapshots(),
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
                  return const EmptyMessage(
                    icon: Icons.category_outlined,
                    text: 'No categories yet. Check back soon!',
                  );
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.1,
                  ),
                  itemCount: categories.length,
                  itemBuilder: (context, index) =>
                      CategoryCard(category: categories[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class CategoryCard extends StatelessWidget {
  final EquipmentCategory category;

  const CategoryCard({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      color: scheme.primaryContainer,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CategoryProductsScreen(category: category),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              categoryIcon(category.name),
              size: 48,
              color: scheme.onPrimaryContainer,
            ),
            const SizedBox(height: 12),
            Text(
              category.name,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: scheme.onPrimaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
