import 'package:flutter/material.dart';

class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Credits')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.dangerous_rounded, size: 64),
              SizedBox(height: 16),
              Text('BLIND BOMB', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 2)),
              SizedBox(height: 8),
              Text('A local, offline 3-player party game.', textAlign: TextAlign.center),
              SizedBox(height: 24),
              Text('Built with Flutter & Riverpod.', textAlign: TextAlign.center),
              SizedBox(height: 4),
              Text('No internet. No server. No data leaves your device.', textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
