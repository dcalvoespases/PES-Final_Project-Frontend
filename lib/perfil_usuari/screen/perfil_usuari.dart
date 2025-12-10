import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../controllers/user_controller.dart';
import '../controllers/user_reviews_controller.dart';
import '../controllers/user_products_controller.dart';

import '../widgets/user_header_info.dart';
import '../widgets/user_reviews_list.dart';
import '../widgets/user_products_list.dart';

class PerfilUsuari extends StatefulWidget {
  final String userId;

  const PerfilUsuari({super.key, required this.userId});

  @override
  State<PerfilUsuari> createState() => _PerfilUsuariState();
}

class _PerfilUsuariState extends State<PerfilUsuari> {
  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color primaryColor = Color(0xFF4E8138);
  static const Color darkColor = Color(0xFF14240F);

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<UserController>().loadUser(widget.userId);
      context.read<UserReviewsController>().loadReviews(widget.userId);
      context.read<UserProductsController>().loadUserProducts(widget.userId);
    });
  }

  void _confirmAction({
    required String title,
    required String message,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                Navigator.pop(context);
                onConfirm();
              },
              child: const Text("Confirmar"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final userCtrl = context.watch<UserController>();
    final reviewsCtrl = context.watch<UserReviewsController>();
    final productsCtrl = context.watch<UserProductsController>();

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: primaryColor, size: 30),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Perfil del Usuario",
          style: GoogleFonts.montserrat(
            color: primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              //=========== INFO DEL USUARIO ===========//
              if (userCtrl.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (userCtrl.error != null)
                Text(
                  "Error: ${userCtrl.error}",
                  style: const TextStyle(color: Colors.red),
                )
              else if (userCtrl.user != null)
                UserHeaderInfo(user: userCtrl.user!),

              const SizedBox(height: 25),

              //=========== REPORTAR / BLOQUEAR ===========//
              if (userCtrl.user != null) ...[
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          _confirmAction(
                            title: "Reportar usuario",
                            message: "¿Seguro que deseas reportar a este usuario?",
                            onConfirm: () {
                              // TODO: llamada al backend para reportar
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Usuario reportado"),
                                  backgroundColor: Colors.orange,
                                ),
                              );
                            },
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text("Reportar"),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          _confirmAction(
                            title: "Bloquear usuario",
                            message: "¿Seguro que deseas bloquear a este usuario?",
                            onConfirm: () {
                              // TODO: llamada al backend para bloquear
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Usuario bloqueado"),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            },
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text("Bloquear"),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),
              ],

              //=========== VALORACIONES ===========//
              Text(
                "Valoraciones",
                style: GoogleFonts.montserrat(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
              const SizedBox(height: 14),

              if (reviewsCtrl.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (reviewsCtrl.error != null)
                Text(
                  "Error: ${reviewsCtrl.error}",
                  style: const TextStyle(color: Colors.red),
                )
              else
                UserReviewsList(reviews: reviewsCtrl.reviews),

              const SizedBox(height: 30),

              //=========== PRODUCTOS ACTIVOS ===========//
              Text(
                "Productos Activos",
                style: GoogleFonts.montserrat(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
              const SizedBox(height: 14),

              if (productsCtrl.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (productsCtrl.error != null)
                Text(
                  "Error: ${productsCtrl.error}",
                  style: const TextStyle(color: Colors.red),
                )
              else
                UserProductsList(products: productsCtrl.products),
            ],
          ),
        ),
      ),
    );
  }
}
