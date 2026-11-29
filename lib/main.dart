import 'package:flutter/material.dart';

import 'booking_form_page.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hotel Reservation App',
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const BookingFormPage(),
    );
  }
}
