import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'l10n/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';
//import 'home.dart';
import 'Home/home_screen.dart';
import 'session_manager.dart';

// ---------------- REGISTER SCREEN ----------------
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _repeatPasswordController = TextEditingController();

  bool _termsAccepted = false;
  String _errorMessage = '';

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFF38A83F);
    const Color darkGreen = Color(0xFF1B5E20);
    const Color lightGreen = Color(0xFF66BB6A);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Center(
          child: Text(
            AppLocalizations.of(context)!.appTitle,
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _buildTextField(controller: _nameController, hint: AppLocalizations.of(context)!.fullName, maxLength: 35),
                      const SizedBox(height: 16),
                      _buildTextField(controller: _emailController, hint: AppLocalizations.of(context)!.email, maxLength: 35),
                      const SizedBox(height: 16),
                      _buildTextField(controller: _usernameController, hint: AppLocalizations.of(context)!.usernameHint, maxLength: 25),
                      const SizedBox(height: 16),
                      _buildTextField(controller: _passwordController, hint: AppLocalizations.of(context)!.passwordHint, maxLength: 20, obscureText: true),
                      const SizedBox(height: 16),
                      _buildTextField(controller: _repeatPasswordController, hint: AppLocalizations.of(context)!.repeatPassword, maxLength: 20, obscureText: true),
                      const SizedBox(height: 16),
                      // Termes centrats
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Checkbox(
                            value: _termsAccepted,
                            onChanged: (value) {
                              setState(() {
                                _termsAccepted = value ?? false;
                              });
                            },
                            fillColor: MaterialStateProperty.resolveWith<Color>(
                              (Set<MaterialState> states) {
                                if (states.contains(MaterialState.selected)) return lightGreen;
                                return Colors.white;
                              },
                            ),
                            checkColor: Colors.white,
                          ),
                          Flexible(
                            child: GestureDetector(
                              onTap: () {},
                              child: Text(
                                AppLocalizations.of(context)!.acceptTerms,
                                style: GoogleFonts.montserrat(
                                  color: Colors.white,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (_errorMessage.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 8),
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.redAccent),
                          ),
                          child: Text(
                            _errorMessage,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 50,
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _register,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: darkGreen,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            textStyle: GoogleFonts.montserrat(fontSize: 18),
                          ),
                          child: Text(AppLocalizations.of(context)!.register),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLength = 35,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      maxLength: maxLength,
      keyboardType: keyboardType,
      textAlign: TextAlign.center,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: Colors.green,
        counterText: '',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      ),
    );
  }

  void _register() async {
    setState(() {
      _errorMessage = '';
    });

    if (_nameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _usernameController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _repeatPasswordController.text.isEmpty) {
                        setState(() => _errorMessage = AppLocalizations.of(context)!.fillAllFields);
      return;
    }

    if (_passwordController.text.length < 5 || _passwordController.text.length > 20) {
  setState(() => _errorMessage = AppLocalizations.of(context)!.passwordLength);
      return;
    }

    if (_passwordController.text != _repeatPasswordController.text) {
  setState(() => _errorMessage = AppLocalizations.of(context)!.passwordsNoMatch);
      return;
    }

    if (!_termsAccepted) {
  setState(() => _errorMessage = AppLocalizations.of(context)!.acceptTermsRequired);
      return;
    }

    try {
    await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );

    String? idToken = await FirebaseAuth.instance.currentUser?.getIdToken();
    int response = await SessionManager.sendUserInfo(
      idToken,
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      username: _usernameController.text.trim(),
    );

    if (response == 0) {
      await FirebaseAuth.instance.currentUser?.delete();
      setState(() => _errorMessage = 'Hi ha hagut un problema amb el servidor. Torna-ho a intentar més tard.');
      return;
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.userRegistered)),
    );

    SessionManager.login(); // Marca al usuario como logueado

    // Redirigir al HomeScreen tras registro
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );

  } catch (e) {
    await FirebaseAuth.instance.currentUser?.delete();
    setState(() => _errorMessage = 'Error al registrar usuari: $e');
  }
  }
}
