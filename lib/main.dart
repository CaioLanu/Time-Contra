import 'package:flutter/material.dart';

void main() {
  runApp(const TimeContraApp());
}

class TimeContraApp extends StatelessWidget {
  const TimeContraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(title: 'Time-Contra', home: Scaffold());
  }
}
