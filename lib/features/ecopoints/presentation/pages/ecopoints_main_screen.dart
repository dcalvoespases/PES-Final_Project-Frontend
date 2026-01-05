import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../l10n/app_localizations.dart';
import '../bloc/ecopoints_bloc.dart';
import '../bloc/ecopoints_event.dart';
import '../bloc/ecopoints_state.dart';
import 'transaction_history_screen.dart';

class EcoPointsMainScreen extends StatelessWidget {
  const EcoPointsMainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFFF5F5F5);
    const Color darkGreen = Color(0xFF1B5E20);
    const Color accentGreen = Color(0xFF4E8138);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black, size: 30),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'EcoPoints',
          style: GoogleFonts.montserrat(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: BlocBuilder<EcoPointsBloc, EcoPointsState>(
        builder: (context, state) {
          if (state is EcoPointsLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: darkGreen,
              ),
            );
          }

          if (state is EcoPointsError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Colors.redAccent,
                    size: 64,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    style: GoogleFonts.montserrat(
                      color: Colors.black87,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      context.read<EcoPointsBloc>().add(LoadCurrentPoints());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: darkGreen,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(AppLocalizations.of(context)!.retry),
                  ),
                ],
              ),
            );
          }

          int currentPoints = 0;
          if (state is EcoPointsLoaded) {
            currentPoints = state.currentPoints;
          }

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Card de puntos actuales
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          AppLocalizations.of(context)!.availablePoints,
                          style: GoogleFonts.montserrat(
                            color: darkGreen,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/images/ecopoints.png',
                              height: 80,
                              width: 80,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              currentPoints.toString(),
                              style: GoogleFonts.montserrat(
                                color: darkGreen,
                                fontSize: 56,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Información sobre puntos
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.howToEarnPoints,
                          style: GoogleFonts.montserrat(
                            color: darkGreen,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildInfoRow(Icons.recycling, AppLocalizations.of(context)!.recycleAtCleanPoints, darkGreen),
                        const SizedBox(height: 12),
                        _buildInfoRow(Icons.scanner, AppLocalizations.of(context)!.useEcoScanner, darkGreen),
                        const SizedBox(height: 12),
                        _buildInfoRow(Icons.shopping_bag, AppLocalizations.of(context)!.participateInEcoTrader, darkGreen),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Botón para ver historial
                  ElevatedButton(
                    onPressed: () {
                      final ecoPointsBloc = BlocProvider.of<EcoPointsBloc>(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BlocProvider.value(
                            value: ecoPointsBloc,
                            child: const TransactionHistoryScreen(),
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.history, size: 28),
                        const SizedBox(width: 12),
                        Text(
                          AppLocalizations.of(context)!.actionHistory,
                          style: GoogleFonts.montserrat(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.montserrat(
              color: Colors.black87,
              fontSize: 14,
              fontWeight: FontWeight.w600
            ),
          ),
        ),
      ],
    );
  }
}
