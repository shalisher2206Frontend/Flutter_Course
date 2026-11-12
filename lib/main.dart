import 'package:flutter/material.dart';

import 'countdown_screen.dart';
import 'students_future_screen.dart';
import 'students_screen.dart';

void main() => runApp(const MaterialApp(home: HomeScreen()));

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Future<void> open(Widget screen) async {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => screen),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Practice 10')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: () => open(const StudentsScreen()),
              child: const Text('By hand'),
            ),
            ElevatedButton(
              onPressed: () => open(const StudentsFutureScreen()),
              child: const Text('FutureBuilder'),
            ),
            ElevatedButton(
              onPressed: () => open(const CountdownScreen()),
              child: const Text('Countdown'),
            ),
          ],
        ),
      ),
    );
  }
}