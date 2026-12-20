import 'package:flutter/material.dart';

import 'screens/map_screen.dart';

void main() {
  runApp(const MchinaApp());
}

class MchinaApp extends StatelessWidget {
  const MchinaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mchina',
      theme: ThemeData(primarySwatch: Colors.yellow),
      home: const MapScreen(),
    );
  }
}
