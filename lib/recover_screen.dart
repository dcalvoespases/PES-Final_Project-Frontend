import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'l10n/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RecoverScreen extends StatefulWidget {
  const RecoverScreen({Key? key}) : super(key: key);

  @override
  State<RecoverScreen> createState() => _RecoverScreenState();
}

class _RecoverScreenState extends State<RecoverScreen> {
  final TextEditingController _emailController = TextEditingController();

  String? _errorMessage;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendRecoveryEmail() async {
    String email = _emailController.text.trim();

    // Validación básica: verificar que el campo no esté vacío
    if (email.isEmpty) {
      setState(() {
        _errorMessage = 'Si us plau, introdueix el teu correu electrònic';
      });
      return;
    }

    final emailRegex = RegExp(r'^[\w\.-]+@[\w\.-]+\.[a-zA-Z]{2,}$');
    // Validación básica de formato de email
    if (!emailRegex.hasMatch(email)) {
      setState(() {
        _errorMessage = 'Introdueix una adreça de correu electrònic vàlida';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // ==================== FIREBASE AUTH ====================
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      // =======================================================

      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(
              'Correu enviat',
              style: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
            ),
            content: Text(
              "Hem enviat un correu a $email amb instruccions per restablir la teva contrasenya.",
              style: GoogleFonts.montserrat(),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Cierra el diálogo
                  Navigator.pop(context); // Vuelve a la pantalla anterior
                },
                child: const Text('D\'acord'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        if (e.toString().contains('user-not-found')) {
          _errorMessage = 'Aquest correu no està registrat';
        } else if (e.toString().contains('invalid-email')) {
          _errorMessage = 'Correu electrònic invàlid';
        } else {
          _errorMessage = 'Error al enviar el correu. Torna-ho a intentar.';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFF38A83F);
    const Color lightGreen = Color(0xFF6CCB6E);

    return Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
            backgroundColor: backgroundColor,
            elevation: 0,
            leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
            ),
            title: const SizedBox.shrink(), // Quita título del AppBar
        ),
        body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),

              Center(
                child: Text(
                  'EcoMap',
                  style: GoogleFonts.montserrat(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

          		const SizedBox(height: 80),

              // Título descriptivo
              Text(
                'Introdueix el teu correu electrònic',
                style: GoogleFonts.montserrat(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 10),

              // Texto explicativo
              Text(
                "T'enviarem un enllaç per restablir la teva contrasenya",
                style: GoogleFonts.montserrat(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 30),

              // Campo de texto para el email
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(color: Colors.black),
                decoration: InputDecoration(
                  hintText: 'correu@exemple.com',
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: const Icon(Icons.email, color: Color(0xFF38A83F)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (value) {
                  if (_errorMessage != null) {
                    setState(() {
                      _errorMessage = null;
                    });
                  }
                },
              ),
							
							if (_errorMessage != null)
								Container(
									margin: const EdgeInsets.only(top: 10),
									padding: const EdgeInsets.all(12),
									decoration: BoxDecoration(
										color: Colors.red.shade700.withOpacity(0.85), // Fondo rojo semitransparente
										borderRadius: BorderRadius.circular(8),
									),
									child: Row(
										children: [
											const Icon(Icons.error_outline, color: Colors.white),
											const SizedBox(width: 10),
											Expanded(
												child: Text(
													_errorMessage!,
													style: GoogleFonts.montserrat(
														color: Colors.white,
														fontSize: 14,
														fontWeight: FontWeight.w600,
													),
												),
											),
										],
									),
								),


              const SizedBox(height: 30),

              // Botón para enviar el email
              Center(
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _sendRecoveryEmail,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: lightGreen,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      disabledBackgroundColor: Colors.grey,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Enviar',
                            style: GoogleFonts.montserrat(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Nota informativa sobre Firebase
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: Colors.white70,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Firebase enviarà un enllaç directe al teu correu. No necessites introduir cap codi.',
                        style: GoogleFonts.montserrat(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
