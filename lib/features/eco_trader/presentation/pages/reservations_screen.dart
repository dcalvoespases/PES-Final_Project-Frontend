import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:peskaos_front/features/eco_trader/data/reservations_service.dart';
import 'package:peskaos_front/features/eco_trader/domain/entities/reservation.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';
import 'package:peskaos_front/session_manager.dart';

class ReservationsScreen extends StatefulWidget {
  const ReservationsScreen({super.key});

  @override
  State<ReservationsScreen> createState() => _ReservationsScreenState();
}

class _ReservationsScreenState extends State<ReservationsScreen> {
  late Future<List<Reservation>> _reservationsFuture;
  final ReservationsService _service = ReservationsService();
  final Logger _logger = Logger();

  @override
  void initState() {
    super.initState();
    _reservationsFuture = _loadReservations();
  }

  Future<List<Reservation>> _loadReservations() async {
    try {
      final userProfile = await SessionManager.getUserProfile();
      final userId = userProfile['uid'] ?? '';
      return _service.getUserReservations(userId: userId);
    } catch (e, st) {
      _logger.e('Error loading reservations: $e\n$st');
      rethrow;
    }
  }

  Future<void> _confirmReservation(String reservationId) async {
    try {
      await _service.confirmReservation(reservationId: reservationId);
      setState(() {
        _reservationsFuture = _loadReservations();
      });
    } catch (e) {
      _logger.e('Error confirming reservation: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(AppLocalizations.of(context)!.errorLoadingReservations),
        ),
      );
    }
  }

  Future<void> _cancelReservation(String reservationId) async {
    try {
      await _service.cancelReservation(reservationId: reservationId);
      setState(() {
        _reservationsFuture = _loadReservations();
      });
    } catch (e) {
      _logger.e('Error cancelling reservation: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(AppLocalizations.of(context)!.errorLoadingReservations),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFFF5F5F5);
    const Color darkGreen = Color(0xFF4E8138);
    const Color cardColor = Colors.white;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: darkGreen),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          AppLocalizations.of(context)!.reservationsHeader,
          style: GoogleFonts.montserrat(
            color: Colors.black,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: FutureBuilder<List<Reservation>>(
        future: _reservationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: darkGreen));
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                AppLocalizations.of(context)!.errorLoadingReservations,
                style: GoogleFonts.montserrat(fontSize: 16),
              ),
            );
          }

          final reservations = snapshot.data ?? [];

          if (reservations.isEmpty) {
            return Center(
              child: Text(
                AppLocalizations.of(context)!.noReservations,
                style: GoogleFonts.montserrat(fontSize: 16),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reservations.length,
            itemBuilder: (context, index) {
              final res = reservations[index];

              final productName =
                  res.trade?.product?.title ??
                      AppLocalizations.of(context)!.unknownProduct;

              final clientName =
                  res.traderUser?.name ??
                      AppLocalizations.of(context)!.unknownUser;

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        productName,
                        style: GoogleFonts.montserrat(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: darkGreen,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        clientName,
                        style: GoogleFonts.montserrat(
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: darkGreen,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () =>
                                _confirmReservation(res.reservationId),
                            child: Text(
                              AppLocalizations.of(context)!.confirmReservation,
                              style: GoogleFonts.montserrat(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.red),
                              foregroundColor: Colors.red,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () =>
                                _cancelReservation(res.reservationId),
                            child: Text(
                              AppLocalizations.of(context)!.cancelReservation,
                              style: GoogleFonts.montserrat(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
