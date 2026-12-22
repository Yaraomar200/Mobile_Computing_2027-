import 'package:material_ui/material_ui.dart';

import 'logout_button.dart';

class OwnerHome extends StatelessWidget {
  const OwnerHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Owner Home'),
        actions: const [LogoutButton()],
      ),
      body: const Center(child: Text('Welcome, Facility Owner!')),
    );
  }
}
