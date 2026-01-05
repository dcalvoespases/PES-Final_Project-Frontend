import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:peskaos_front/l10n/app_localizations.dart';

import '../controllers/user_controller.dart';
import '../controllers/user_reviews_controller.dart';
import '../controllers/user_products_controller.dart';

import '../widgets/user_header_info.dart';
import '../widgets/user_reviews_section.dart';
import '../widgets/user_products_list.dart';

import 'report_user_screen.dart';
import 'block_user_screen.dart';

class PerfilUsuari extends StatefulWidget {
  final String userId;

  const PerfilUsuari({super.key, required this.userId});

  @override
  State<PerfilUsuari> createState() => _PerfilUsuariState();
}

class _PerfilUsuariState extends State<PerfilUsuari> {
  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color primaryColor = Color(0xFF4E8138);

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<UserController>().loadUser(widget.userId);
      context.read<UserReviewsController>().loadReviews(widget.userId);
      context.read<UserProductsController>().loadUserProducts(widget.userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
          l10n.userProfileTitle,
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
              // Header usuario
              if (userCtrl.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (userCtrl.error != null)
                Text(
                  '${l10n.errorLabel}: ${userCtrl.error}',
                  style: const TextStyle(color: Colors.red),
                )
              else if (userCtrl.user != null)
                UserHeaderInfo(user: userCtrl.user!),

              const SizedBox(height: 25),

              // Botones denunciar / bloquear
              if (userCtrl.user != null) ...[
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ReportUserScreen(
                                userId: userCtrl.user!.uid,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(l10n.reportUserButton),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BlockUserScreen(
                                userId: userCtrl.user!.uid,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(l10n.blockUserButton),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
              ],

              // === Sección de reviews ===
              Text(
                l10n.reviewsSectionTitle,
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
                  '${l10n.errorLabel}: ${reviewsCtrl.error}',
                  style: const TextStyle(color: Colors.red),
                )
              else if (reviewsCtrl.response != null)
                UserReviewsSection(
                  response: reviewsCtrl.response!,
                  userId: widget.userId, // ✅ Pasamos userId al section
                ),

              const SizedBox(height: 30),

              // === Sección de productos ===
              Text(
                l10n.activeProductsSectionTitle,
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
                  '${l10n.errorLabel}: ${productsCtrl.error}',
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
