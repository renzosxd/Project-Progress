import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'home_screen.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  final _formKey = GlobalKey<FormState>();

  // Form fields
  String email = '';
  String password = '';
  String fullName = '';
  String nstpProgram = 'CWTS'; 
  String sex = 'Male';
  String contactNumber = '';
  String barangay = '';
  String municipality = 'Prosperidad';

  bool isLoading = false;
  bool obscurePassword = true;

  final List<String> _programs = ['CWTS', 'ROTC', 'LTS'];
  final List<String> _sexOptions = ['Male', 'Female'];
  
  final List<String> _municipalities = [
    'Bayugan City', 'Bunawan', 'Esperanza', 'La Paz', 'Loreto', 
    'Prosperidad', 'Rosario', 'San Francisco', 'San Luis', 
    'Santa Josefa', 'Sibagat', 'Talacogon', 'Trento', 'Veruela'
  ];

  void _register() async {
    if (_formKey.currentState!.validate()) {
      setState(() => isLoading = true);
      try {
        UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );

        await _firestore.collection('users').doc(userCredential.user!.uid).set({
          'fullName': fullName,
          'email': email.trim(),
          'nstpProgram': nstpProgram,
          'sex': sex,
          'contactNumber': contactNumber,
          'barangay': barangay,
          'municipality': municipality,
          'role': 'graduate',
          'createdAt': FieldValue.serverTimestamp(),
        });

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      } finally {
        if (mounted) setState(() => isLoading = false);
      }
    }
  }

  InputDecoration _inputDecoration(String label, IconData icon, {Widget? suffixIcon}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF1565C0)),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.grey.shade100,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Color(0xFF1565C0), width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1565C0), Color(0xFF2E7D32)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: isLoading
              ? const Center(child: CircularProgressIndicator(color: Colors.white))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      const Text(
                        "Create Account",
                        style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 10),
                      const Text("NSTP-CONNECT Agusan del Sur",
                          style: TextStyle(color: Colors.white70, fontSize: 16)),
                      const SizedBox(height: 30),
                      Container(
                        padding: const EdgeInsets.all(25),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 15, offset: Offset(0, 10))],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              TextFormField(
                                decoration: _inputDecoration("Full Name", Icons.person),
                                textCapitalization: TextCapitalization.words,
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
                                decoration: _inputDecoration("Contact Number", Icons.phone),
                                keyboardType: TextInputType.phone,
                                onChanged: (value) => contactNumber = value,
                                validator: (value) => value!.isEmpty ? "Required" : null,
                              ),
                              const SizedBox(height: 15),
                              TextFormField(
                                decoration: _inputDecoration("Email Address", Icons.email),
                                keyboardType: TextInputType.emailAddress,
                                onChanged: (value) => email = value,
                                validator: (value) => value!.contains('@') ? null : "Invalid email",
                              ),
                              const SizedBox(height: 15),
                              DropdownButtonFormField<String>(
                                value: municipality,
                                decoration: _inputDecoration("Municipality", Icons.map),
                                items: _municipalities.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                                onChanged: (value) => setState(() => municipality = value!),
                              ),
                              const SizedBox(height: 15),
                              TextFormField(
                                decoration: _inputDecoration("Barangay", Icons.location_city),
                                textCapitalization: TextCapitalization.words,
                                onChanged: (value) => barangay = value,
                                validator: (value) => value!.isEmpty ? "Required" : null,
                              ),
                              const SizedBox(height: 15),
                              TextFormField(
                                obscureText: obscurePassword,
                                decoration: _inputDecoration(
                                  "Password",
                                  Icons.lock,
                                  suffixIcon: IconButton(
                                    icon: Icon(obscurePassword ? Icons.visibility : Icons.visibility_off),
                                    onPressed: () => setState(() => obscurePassword = !obscurePassword),
                                  ),
                                ),
                                onChanged: (value) => password = value,
                                validator: (value) => value!.length < 6 ? "Min 6 characters" : null,
                              ),
                              const SizedBox(height: 25),
                              SizedBox(
                                width: double.infinity,
                                height: 55,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF1565C0),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                  ),
                                  onPressed: _register,
                                  child: const Text("REGISTER",
                                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                                ),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text("Already have an account? Login",
                                    style: TextStyle(color: Color(0xFF1565C0), fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
