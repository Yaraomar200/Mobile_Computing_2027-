import 'package:material_ui/material_ui.dart';

import 'logout_button.dart';

class PlayerHome extends StatelessWidget {
  const PlayerHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Player Home'),
        actions: const [LogoutButton()],
      ),
      body: const Center(child: Text('Welcome, Player!')),
    );
  }
}
