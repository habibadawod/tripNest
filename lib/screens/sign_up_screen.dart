// Lab 3 Tasks 1-4 (form) + Lab 5 Tasks 2.6, 3, 5.3 (Firebase)
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../main.dart';
import '../services/presence_service.dart';
import '../validators.dart';
import 'welcome_screen.dart';

// Lab 3 Task 1 - form key + controllers
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _travelStyleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Lab 5 Task 2.6 - email comes from the signed-in account
    if (firebaseReady && FirebaseAuth.instance.currentUser != null) {
      _emailController.text = FirebaseAuth.instance.currentUser!.email ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _travelStyleController.dispose();
    super.dispose();
  }

  void _continue() {
    // Lab 3 Task 4 - validate first
    if (!_formKey.currentState!.validate()) return;

    final user = firebaseReady ? FirebaseAuth.instance.currentUser : null;
    if (user != null) {
      // Lab 5 Task 3 - save the profile, document id = uid, no await
      FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'userId': user.uid,
        'name': _nameController.text,
        'email': _emailController.text,
        'phone': _phoneController.text,
        'travelStyle': _travelStyleController.text,
        'createdAt': FieldValue.serverTimestamp(),
      }).catchError((e) => print('Save failed: $e'));
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => WelcomeScreen(name: _nameController.text)),
    );

    if (user != null) PresenceService.start(); // Lab 5 Task 5.3
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = firebaseReady && FirebaseAuth.instance.currentUser != null;
    return Scaffold(
      appBar: AppBar(title: const Text('Create Your Profile')),
      // Lab 3 Task 2 - Form + validated fields (Task 3: Validators class)
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: Validators.validateName,
              ),
              TextFormField(
                controller: _emailController,
                readOnly: signedIn, // Lab 5 Task 2.6
                decoration: const InputDecoration(labelText: 'Email'),
                validator: Validators.validateEmail,
              ),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Phone'),
                validator: Validators.validatePhone,
              ),
              TextFormField(
                controller: _travelStyleController,
                decoration: const InputDecoration(labelText: 'Travel style'),
                validator: Validators.validateTravelStyle,
              ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _continue, child: const Text('Continue')),
            ],
          ),
        ),
      ),
    );
  }
}
