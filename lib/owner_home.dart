import 'package:material_ui/material_ui.dart';

import 'categories_screen.dart';
import 'logout_button.dart';
import 'owner_equipment_screen.dart';

class OwnerHome extends StatelessWidget {
  const OwnerHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Owner Home'),
        actions: const [LogoutButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Text(
            'Welcome, Facility Owner!',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          OwnerMenuTile(
            icon: Icons.inventory_2_outlined,
            title: 'Equipment',
            subtitle: 'Add, edit and delete equipment, prices and stock',
            page: OwnerEquipmentScreen(),
          ),
          OwnerMenuTile(
            icon: Icons.category_outlined,
            title: 'Categories',
            subtitle: 'Create the categories players browse',
            page: CategoriesScreen(),
          ),
        ],
      ),
    );
  }
}

class OwnerMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget page;

  const OwnerMenuTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.page,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(radius: 24, child: Icon(icon)),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        ),
      ),
    );
  }
}
