import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  final _formKey = GlobalKey<FormState>();

  String fullName = '';
  String nstpProgram = 'CWTS';
  String sex = 'Male';
  String contactNumber = '';
  String barangay = '';
  String municipality = '';
  bool isLoading = true;

  final List<String> _programs = ['CWTS', 'ROTC', 'LTS'];
  final List<String> _sexOptions = ['Male', 'Female'];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() async {
    final user = _auth.currentUser;
    if (user != null) {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        if (mounted) {
          setState(() {
            fullName = doc.data()?['fullName'] ?? '';
            nstpProgram = doc.data()?['nstpProgram'] ?? 'CWTS';
            sex = doc.data()?['sex'] ?? 'Male';
            contactNumber = doc.data()?['contactNumber'] ?? '';
            barangay = doc.data()?['barangay'] ?? '';
            municipality = doc.data()?['municipality'] ?? '';
            isLoading = false;
          });
        }
      }
    }
  }

  void _updateProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() => isLoading = true);
      try {
        await _firestore.collection('users').doc(_auth.currentUser!.uid).update({
          'fullName': fullName,
          'nstpProgram': nstpProgram,
          'sex': sex,
          'contactNumber': contactNumber,
          'barangay': barangay,
          'municipality': municipality,
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated successfully')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error updating profile: $e')),
          );
        }
      } finally {
        if (mounted) setState(() => isLoading = false);
      }
    }
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF1565C0)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Personal Profile"),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 50,
                      backgroundColor: Color(0xFF1565C0),
                      child: Icon(Icons.person, size: 50, color: Colors.white),
                    ),
                    const SizedBox(height: 25),
                    TextFormField(
                      initialValue: fullName,
                      decoration: _inputDecoration("Full Name", Icons.person),
                      onChanged: (value) => fullName = value,
                      validator: (value) => value!.isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<String>(
                      value: nstpProgram,
                      decoration: _inputDecoration("NSTP Program", Icons.school),
                      items: _programs.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                      onChanged: (value) => setState(() => nstpProgram = value!),
                    ),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<String>(
                      value: sex,
                      decoration: _inputDecoration("Sex", Icons.person_outline),
                      items: _sexOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                      onChanged: (value) => setState(() => sex = value!),
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      initialValue: contactNumber,
                      decoration: _inputDecoration("Contact Number", Icons.phone),
                      keyboardType: TextInputType.phone,
                      onChanged: (value) => contactNumber = value,
                      validator: (value) => value!.isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      initialValue: barangay,
                      decoration: _inputDecoration("Barangay", Icons.location_city),
                      onChanged: (value) => barangay = value,
                      validator: (value) => value!.isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      initialValue: municipality,
                      decoration: _inputDecoration("Municipality", Icons.map),
                      onChanged: (value) => municipality = value,
                      validator: (value) => value!.isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1565C0),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        ),
                        onPressed: _updateProfile,
                        child: const Text("UPDATE PROFILE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
