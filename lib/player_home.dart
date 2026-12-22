import 'package:flutter/material.dart';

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
      appBar: AppBar(title: const Text('Player Home')),
      body: const Center(child: Text('Welcome, Player!')),
    );
  }
}
