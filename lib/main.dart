import 'package:material_ui/material_ui.dart';

import 'booking_form_page.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: Colors.indigo,
      secondary: const Color(0xFFFFB300), // amber gold
    );
    return MaterialApp(
      title: 'Hotel Reservation App',
      theme: ThemeData(colorScheme: scheme, useMaterial3: true),
      home: const BookingFormPage(),
    );
  }
}
