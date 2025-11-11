
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ASU Parking Finder',
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: const Color(0xFF8C1D40),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8C1D40),
          secondary: const Color(0xFFFFC627),
          background: const Color(0xFFF5F5F5),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
      ),
      home: const ParkingHomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ParkingHomePage extends StatefulWidget {
  const ParkingHomePage({super.key});

  @override
  State<ParkingHomePage> createState() => _ParkingHomePageState();
}

class _ParkingHomePageState extends State<ParkingHomePage> {
  String _selectedLocation = 'All Lots';
  final List<String> _locations = [
    'All Lots',
    'Memorial Union',
    'Hayden Library',
    'Sun Devil Stadium',
    'Engineering Center',
    'Barrett Honors',
    'Old Main'
  ];

  Stream<QuerySnapshot> _getParkingSpotsStream() {
    Query query = FirebaseFirestore.instance
        .collection('parking_spots')
        .where('expiresAt', isGreaterThan: Timestamp.now())
        .orderBy('expiresAt', descending: false);

    if (_selectedLocation != 'All Lots') {
      query = query.where('building', isEqualTo: _selectedLocation);
    }
    return query.snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🅿️ ASU Parking Finder'),
        backgroundColor: const Color(0xFF8C1D40),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _buildLocationFilter(),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _getParkingSpotsStream(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Something went wrong'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.data!.docs.isEmpty) {
                  return const Center(
                      child: Text('No available spots right now.'));
                }
                return ListView(
                  padding: const EdgeInsets.all(8.0),
                  children:
                      snapshot.data!.docs.map((DocumentSnapshot document) {
                    Map<String, dynamic> data =
                        document.data()! as Map<String, dynamic>;
                    return ParkingSpotCard(data: data);
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddSpotDialog(context),
        backgroundColor: const Color(0xFFFFC627),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildLocationFilter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      color: Colors.white,
      child: DropdownButtonFormField<String>(
        value: _selectedLocation,
        decoration: const InputDecoration(
          icon: Icon(Icons.location_pin),
          border: InputBorder.none,
          labelText: 'Filter by Location',
        ),
        items: _locations.map((String location) {
          return DropdownMenuItem<String>(
            value: location,
            child: Text(location),
          );
        }).toList(),
        onChanged: (newValue) {
          setState(() {
            _selectedLocation = newValue!;
          });
        },
      ),
    );
  }

  Future<void> _showAddSpotDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    String? building;
    String? spotNumber;
    int? minutes;

    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Post a Spot'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  hint: const Text('Select Building'),
                  items: _locations.where((l) => l != 'All Lots').map((l) {
                    return DropdownMenuItem(value: l, child: Text(l));
                  }).toList(),
                  onChanged: (val) => building = val,
                  validator: (val) => val == null ? 'Please select' : null,
                ),
                TextFormField(
                  decoration: const InputDecoration(hintText: 'Spot Number (e.g., A-12)'),
                  onChanged: (val) => spotNumber = val,
                  validator: (val) => val!.isEmpty ? 'Required' : null,
                ),
                DropdownButtonFormField<int>(
                  hint: const Text('Minutes until leaving'),
                  items: [5, 10, 15, 30]
                      .map((m) => DropdownMenuItem(value: m, child: Text('$m min')))
                      .toList(),
                  onChanged: (val) => minutes = val,
                   validator: (val) => val == null ? 'Please select' : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  _addParkingSpot(building!, spotNumber!, minutes!);
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Submit'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _addParkingSpot(
      String building, String spotNumber, int minutes) async {
    final now = DateTime.now();
    final expiresAt = now.add(Duration(minutes: minutes));

    await FirebaseFirestore.instance.collection('parking_spots').add({
      'building': building,
      'spotNumber': spotNumber,
      'minutesUntilLeaving': minutes,
      'postedAt': FieldValue.serverTimestamp(),
      'expiresAt': Timestamp.fromDate(expiresAt),
    });
  }
}

class ParkingSpotCard extends StatefulWidget {
  final Map<String, dynamic> data;
  const ParkingSpotCard({super.key, required this.data});

  @override
  State<ParkingSpotCard> createState() => _ParkingSpotCardState();
}

class _ParkingSpotCardState extends State<ParkingSpotCard> {
  late Timer _timer;
  late Duration _timeRemaining;

  @override
  void initState() {
    super.initState();
    final Timestamp expiresAt = widget.data['expiresAt'];
    _timeRemaining = expiresAt.toDate().difference(DateTime.now());
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _timeRemaining = expiresAt.toDate().difference(DateTime.now());
        if (_timeRemaining.isNegative) {
          timer.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Color getCardColor(int minutesLeft) {
    if (minutesLeft > 10) return Colors.green[100]!;
    if (minutesLeft > 5) return Colors.orange[100]!;
    return Colors.red[100]!;
  }

  @override
  Widget build(BuildContext context) {
    if (_timeRemaining.isNegative) {
      return const SizedBox.shrink();
    }
    final minutesLeft = _timeRemaining.inMinutes;

    return Card(
      elevation: 4.0,
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
      color: getCardColor(minutesLeft),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.data['building'],
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 18.0),
            ),
            const SizedBox(height: 8.0),
            Row(
              children: [
                const Icon(Icons.local_parking, size: 16.0),
                const SizedBox(width: 8.0),
                Text('Spot: ${widget.data['spotNumber']}'),
              ],
            ),
            const SizedBox(height: 8.0),
            Row(
              children: [
                const Icon(Icons.timer, size: 16.0),
                const SizedBox(width: 8.0),
                Text(
                    'Leaving in: $minutesLeft min ${_timeRemaining.inSeconds % 60} sec'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

