import 'package:flutter/material.dart';

class TutorsScreen extends StatelessWidget {
  const TutorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tutors')),
      body: const Center(
        child: Text('Find Tutors', style: TextStyle(fontSize: 24)),
      ),
    );
  }
}
