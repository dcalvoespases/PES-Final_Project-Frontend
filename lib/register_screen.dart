import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_localizations.dart';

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
                      AppLocalizations.t('app_title'),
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
                      _buildTextField(controller: _nameController, hint: AppLocalizations.t('full_name'), maxLength: 35),
                      const SizedBox(height: 16),
                      _buildTextField(controller: _emailController, hint: AppLocalizations.t('email'), maxLength: 35),
                      const SizedBox(height: 16),
                      _buildTextField(controller: _usernameController, hint: AppLocalizations.t('username_hint'), maxLength: 25),
                      const SizedBox(height: 16),
                      _buildTextField(controller: _passwordController, hint: AppLocalizations.t('password_hint'), maxLength: 20, obscureText: true),
                      const SizedBox(height: 16),
                      _buildTextField(controller: _repeatPasswordController, hint: AppLocalizations.t('repeat_password'), maxLength: 20, obscureText: true),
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
                                AppLocalizations.t('accept_terms'),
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
                        Text(
                          _errorMessage,
                          style: GoogleFonts.montserrat(color: Colors.redAccent, fontSize: 14),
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
                          child: const Text("Registra't"),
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
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      maxLength: maxLength,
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

  void _register() {
    setState(() {
      _errorMessage = '';
    });

    if (_nameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _usernameController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _repeatPasswordController.text.isEmpty) {
                        setState(() => _errorMessage = AppLocalizations.t('fill_all_fields'));
      return;
    }

    if (_passwordController.text.length < 5 || _passwordController.text.length > 20) {
      setState(() => _errorMessage = AppLocalizations.t('password_length'));
      return;
    }

    if (_passwordController.text != _repeatPasswordController.text) {
      setState(() => _errorMessage = AppLocalizations.t('passwords_no_match'));
      return;
    }

    if (!_termsAccepted) {
      setState(() => _errorMessage = AppLocalizations.t('accept_terms_required'));
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.t('user_registered'))),
    );
  }
}
