// Lab 5 Task 2 - Sign in / Create account
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../validators.dart';
import 'sign_up_screen.dart';
import 'welcome_screen.dart';

// Lab 5 Task 2.4 - returning traveler skips the form
Future<void> openAfterAuth(BuildContext context) async {
  final uid = FirebaseAuth.instance.currentUser!.uid;
  final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
  if (!context.mounted) return;
  if (doc.exists) {
    Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => WelcomeScreen(name: doc.data()!['name'])));
  } else {
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const SignUpScreen()));
  }
}

// Lab 5 Task 2.1 - sign in / create account
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLogin = true;
  bool _busy = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Lab 5 Task 2.3
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final auth = FirebaseAuth.instance;
      if (_isLogin) {
        await auth.signInWithEmailAndPassword(
            email: _emailController.text.trim(), password: _passwordController.text);
      } else {
        await auth.createUserWithEmailAndPassword(
            email: _emailController.text.trim(), password: _passwordController.text);
      }
      if (mounted) await openAfterAuth(context);
    } on FirebaseAuthException catch (e) {
      String message;
      switch (e.code) {
        case 'invalid-credential':
          message = 'Wrong email or password';
          break;
        case 'email-already-in-use':
          message = 'This email already has an account';
          break;
        case 'weak-password':
          message = 'Password is too weak';
          break;
        case 'network-request-failed':
          message = 'No internet connection';
          break;
        default:
          message = e.message ?? 'Something went wrong';
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isLogin ? 'Sign in' : 'Create account')),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: Validators.validateEmail,
              ),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                validator: Validators.validatePassword,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox(
                        width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(_isLogin ? 'Sign in' : 'Create account'),
              ),
              TextButton(
                onPressed: () => setState(() => _isLogin = !_isLogin),
                child: Text(_isLogin
                    ? 'No account? Create account'
                    : 'Have an account? Sign in'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
