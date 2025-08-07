import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart'; // Make sure this file exists and is generated

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    runApp(DoctorApp());
  } catch (e, stackTrace) {
    print('❌ Firebase initialization failed: $e');
    print(stackTrace);
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(child: Text('Firebase init failed: $e')),
      ),
    ));
  }
}

class DoctorApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    print("🟢 App started and MaterialApp built");
    return MaterialApp(
      title: 'Doctor Clinic Web App',
      theme: ThemeData(primarySwatch: Colors.teal),
      home: ClinicFormPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ClinicFormPage extends StatefulWidget {
  @override
  _ClinicFormPageState createState() => _ClinicFormPageState();
}

class _ClinicFormPageState extends State<ClinicFormPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  final CollectionReference clinics =
      FirebaseFirestore.instance.collection('clinics');

  void _addClinic() async {
    if (_formKey.currentState!.validate()) {
      print("📤 Adding new clinic to Firestore...");
      await clinics.add({
        'name': _nameController.text,
        'phone': _phoneController.text,
        'address': _addressController.text,
        'createdAt': FieldValue.serverTimestamp(),
      });

      _nameController.clear();
      _phoneController.clear();
      _addressController.clear();
      print("✅ Clinic added.");
    }
  }

  @override
  Widget build(BuildContext context) {
    print("🛠 Building ClinicFormPage UI...");

    return Scaffold(
      appBar: AppBar(
        title: Text('Doctor Clinics (Firestore)'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Wrap(
                spacing: 20,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: 250,
                    child: TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(labelText: 'Clinic Name'),
                      validator: (value) =>
                          value!.isEmpty ? 'Enter name' : null,
                    ),
                  ),
                  SizedBox(
                    width: 250,
                    child: TextFormField(
                      controller: _phoneController,
                      decoration: InputDecoration(labelText: 'Phone Number'),
                      validator: (value) =>
                          value!.isEmpty ? 'Enter phone' : null,
                    ),
                  ),
                  SizedBox(
                    width: 300,
                    child: TextFormField(
                      controller: _addressController,
                      decoration: InputDecoration(labelText: 'Address'),
                      validator: (value) =>
                          value!.isEmpty ? 'Enter address' : null,
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _addClinic,
                    child: Text('Add Clinic'),
                  )
                ],
              ),
            ),
          ),

          Divider(),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: clinics
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                print("📡 Firestore snapshot state: ${snapshot.connectionState}");
                if (snapshot.hasError) {
                  print("❌ Error loading Firestore data: ${snapshot.error}");
                  return Text('Error: ${snapshot.error}');
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                final data = snapshot.data!;
                print("📄 Loaded ${data.docs.length} clinic(s) from Firestore");

                return ListView(
                  padding: EdgeInsets.all(12),
                  children: data.docs.map((doc) {
                    final clinic = doc.data() as Map<String, dynamic>;
                    return Card(
                      margin: EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        leading: Icon(Icons.local_hospital, color: Colors.teal),
                        title: Text(clinic['name'] ?? 'No Name'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("📞 ${clinic['phone'] ?? 'N/A'}"),
                            Text("📍 ${clinic['address'] ?? 'N/A'}"),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
