import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LogServiceScreen extends StatefulWidget {
  @override
  _LogServiceScreenState createState() => _LogServiceScreenState();
}

class _LogServiceScreenState extends State<LogServiceScreen> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  final _formKey = GlobalKey<FormState>();

  String activityTitle = '';
  String description = '';
  double hours = 0;
  DateTime selectedDate = DateTime.now();
  bool isLoading = false;

  void _submitLog() async {
    if (_formKey.currentState!.validate()) {
      setState(() => isLoading = true);
      try {
        await _firestore.collection('service_logs').add({
          'userId': _auth.currentUser!.uid,
          'activityTitle': activityTitle,
          'description': description,
          'hours': hours,
          'date': selectedDate,
          'status': 'pending', // Pending approval by admin
          'createdAt': FieldValue.serverTimestamp(),
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Service activity logged successfully!')),
        );
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      } finally {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Log Service Activity"),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1565C0), Color(0xFF2E7D32)],
            ),
          ),
        ),
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Details of your service",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1565C0)),
                    ),
                    SizedBox(height: 20),
                    TextFormField(
                      decoration: _inputDecoration("Activity Title", Icons.title),
                      onChanged: (value) => activityTitle = value,
                      validator: (value) => value!.isEmpty ? "Enter title" : null,
                    ),
                    SizedBox(height: 15),
                    TextFormField(
                      decoration: _inputDecoration("Description", Icons.description),
                      maxLines: 3,
                      onChanged: (value) => description = value,
                      validator: (value) => value!.isEmpty ? "Enter description" : null,
                    ),
                    SizedBox(height: 15),
                    TextFormField(
                      decoration: _inputDecoration("Hours Served", Icons.timer),
                      keyboardType: TextInputType.number,
                      onChanged: (value) => hours = double.tryParse(value) ?? 0,
                      validator: (value) => (double.tryParse(value ?? '') ?? 0) <= 0 ? "Enter valid hours" : null,
                    ),
                    SizedBox(height: 15),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text("Date: ${selectedDate.toLocal()}".split(' ')[0]),
                      trailing: Icon(Icons.calendar_today, color: Color(0xFF1565C0)),
                      onTap: () async {
                        final DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) setState(() => selectedDate = picked);
                      },
                    ),
                    SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF1565C0),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        ),
                        onPressed: _submitLog,
                        child: Text("Submit Log", style: TextStyle(color: Colors.white, fontSize: 18)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Color(0xFF1565C0)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
    );
  }
}
