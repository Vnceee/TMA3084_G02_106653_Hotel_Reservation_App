import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'firestore_service.dart';
import 'room_list_page.dart';
import 'room_type.dart';
import 'validators.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key});

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _firestoreService = FirestoreService();

  DateTime? _checkIn;
  double _guests = 2;
  RoomPreference _room = RoomPreference.double;
  bool _breakfast = false;
  bool _accepted = false;
  bool _isSaving = false;
  String? _dateError;
  String? _policyError;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _checkIn ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (!mounted || picked == null) return;
    setState(() {
      _checkIn = picked;
      _dateError = null;
    });
  }

  double _calculateRate() {
    final base = switch (_room) {
      RoomPreference.single => 120.0,
      RoomPreference.double => 180.0,
      RoomPreference.family => 260.0,
    };
    return _breakfast ? base + (25.0 * _guests.round()) : base;
  }

  Future<void> _submit() async {
    final formIsValid = _formKey.currentState!.validate();
    final dateError = validateCheckIn(_checkIn);
    final policyError = validateAgreement(_accepted);

    setState(() {
      _dateError = dateError;
      _policyError = policyError;
    });

    if (!formIsValid || dateError != null || policyError != null) return;

    final guest = _nameController.text.trim();
    final checkInText = MaterialLocalizations.of(context)
        .formatShortDate(_checkIn!);

    setState(() => _isSaving = true);
    try {
      await _firestoreService.createReservation(
        hotelId: 'grand-kuching-hotel',
        hotelName: 'Grand Kuching Hotel (${_room.name})',
        nights: 1,
        guests: _guests.round(),
        totalPrice: _calculateRate(),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Firestore sync note: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Booking saved for $guest')));

    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => RoomListPage(
          preferred: _room,
          guests: _guests.round(),
          checkIn: checkInText,
        ),
      ),
    );
  }

  Widget _section(List<Widget> children) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }

  Widget _banner(ColorScheme scheme) {
    return Card(
      elevation: 4,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [scheme.primary, scheme.primaryContainer],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.hotel, size: 40, color: scheme.secondary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Grand Kuching Hotel',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: List.generate(
                      5,
                      (_) =>
                          Icon(Icons.star, size: 20, color: scheme.secondary),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final errorStyle = TextStyle(color: scheme.error, fontSize: 12);
    final policyBorder = _policyError != null
        ? scheme.error
        : (_accepted ? scheme.secondary : scheme.outlineVariant);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book a Room'),
        actions: [
          IconButton(
            tooltip: 'Sign Out',
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _banner(scheme),
              const SizedBox(height: 16),
              _section([
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Guest name',
                    prefixIcon: const Icon(Icons.person),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: validateName,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Phone number',
                    prefixIcon: const Icon(Icons.phone),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: validatePhone,
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_month),
                  label: Text(
                    _checkIn == null
                        ? 'Choose check-in date'
                        : MaterialLocalizations.of(context)
                              .formatShortDate(_checkIn!),
                  ),
                ),
                if (_dateError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: 12),
                    child: Text(_dateError!, style: errorStyle),
                  ),
              ]),
              const SizedBox(height: 16),
              _section([
                Text('Guests: ${_guests.round()}'),
                Slider(
                  value: _guests,
                  min: 1,
                  max: 6,
                  divisions: 5,
                  label: _guests.round().toString(),
                  onChanged: (double value) => setState(() => _guests = value),
                ),
                const SizedBox(height: 8),
                SegmentedButton<RoomPreference>(
                  segments: const [
                    ButtonSegment(
                      value: RoomPreference.single,
                      label: Text('Single'),
                      icon: Icon(Icons.single_bed),
                    ),
                    ButtonSegment(
                      value: RoomPreference.double,
                      label: Text('Double'),
                      icon: Icon(Icons.bed),
                    ),
                    ButtonSegment(
                      value: RoomPreference.family,
                      label: Text('Family'),
                      icon: Icon(Icons.family_restroom),
                    ),
                  ],
                  selected: {_room},
                  onSelectionChanged: (Set<RoomPreference> next) =>
                      setState(() => _room = next.first),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  title: const Text('Include breakfast'),
                  value: _breakfast,
                  onChanged: (bool value) => setState(() => _breakfast = value),
                ),
              ]),
              const SizedBox(height: 16),
              AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeInOut,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: policyBorder, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(_accepted ? 60 : 15),
                      blurRadius: _accepted ? 14 : 2,
                      offset: Offset(0, _accepted ? 6 : 1),
                    ),
                  ],
                ),
                child: CheckboxListTile(
                  title: const Text('I accept the hotel policy'),
                  value: _accepted,
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (bool? value) {
                    setState(() {
                      _accepted = value ?? false;
                      _policyError = null;
                    });
                  },
                ),
              ),
              if (_policyError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 12),
                  child: Text(_policyError!, style: errorStyle),
                ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _isSaving ? null : _submit,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Reserve'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
