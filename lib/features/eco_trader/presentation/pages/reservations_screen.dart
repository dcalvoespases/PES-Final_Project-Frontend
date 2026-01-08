import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:peskaos_front/features/eco_trader/data/reservations_service.dart';
import 'package:peskaos_front/features/eco_trader/domain/entities/reservation.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';

class ReservationsScreen extends StatefulWidget {
  const ReservationsScreen({super.key});

  @override
  State<ReservationsScreen> createState() => _ReservationsScreenState();
}

class _ReservationsScreenState extends State<ReservationsScreen> {
  final ReservationsService _service = ReservationsService();
  List<Reservation> _reservations = [];
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadReservations();
  }

  Future<void> _loadReservations() async {
    debugPrint('');
    debugPrint('🔄 ReservationsScreen._loadReservations() - INICIANDO');
    
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final reservations = await _service.getMyTradeReservations();
      
      debugPrint('📊 Reservas obtenidas: ${reservations.length}');
      for (var i = 0; i < reservations.length; i++) {
        debugPrint('   [$i] ${reservations[i].publicationTitle} (ID: ${reservations[i].reservationId})');
      }
      
      setState(() {
        _reservations = reservations;
        _isLoading = false;
      });
      
      debugPrint('✅ Estado actualizado con ${reservations.length} reservas');
    } catch (e) {
      debugPrint('❌ Error al cargar reservas: $e');
      setState(() {
        _error = 'Error al cargar reservas: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFFF5F5F5);
    const Color darkGreen = Color(0xFF4E8138);
    const Color cardColor = Colors.white;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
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
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadReservations,
              icon: const Icon(Icons.refresh),
              label: Text(AppLocalizations.of(context)!.retry),
            ),
          ],
        ),
      );
    }

    if (_reservations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.inbox_outlined, size: 48, color: Colors.grey),
            const SizedBox(height: 16),
            Text(AppLocalizations.of(context)!.noReservations),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _reservations.length,
      itemBuilder: (context, index) => _buildReservationCard(_reservations[index]),
    );
  }

  Widget _buildReservationCard(Reservation reservation) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Título del producto + EcoPoints
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    reservation.publicationTitle ?? 'No ${AppLocalizations.of(context)!.title}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D6A4F),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                // EcoPoints badge
                if (reservation.ecoPoints != null && reservation.ecoPoints! > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF52B788),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.eco, color: Colors.white, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '${reservation.ecoPoints}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const Divider(height: 24),

            // Usuario solicitante
            Row(
              children: [
                // Avatar
                if (reservation.clientProfilePicture != null &&
                    reservation.clientProfilePicture!.isNotEmpty)
                  CircleAvatar(
                    radius: 24,
                    backgroundImage: NetworkImage(reservation.clientProfilePicture!),
                  )
                else
                  const CircleAvatar(
                    radius: 24,
                    child: Icon(Icons.person),
                  ),
                const SizedBox(width: 12),

                // Info usuario
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reservation.clientUsername ?? AppLocalizations.of(context)!.unknownStatus,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (reservation.clientName != null &&
                          reservation.clientName!.isNotEmpty)
                        Text(
                          reservation.clientName!,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        ),
                      if (reservation.clientPoints != null)
                        Row(
                          children: [
                            const Icon(Icons.eco, size: 14, color: Colors.orange),
                            const SizedBox(width: 4),
                            Text(
                              '${reservation.clientPoints} pts',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),

                // Status
                Chip(
                  label: Text(
                    reservation.status ?? 'Pending',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  backgroundColor: reservation.status == 'Completed'
                      ? Colors.green
                      : reservation.status == 'Cancelled'
                          ? Colors.red
                          : Colors.amber,
                ),
              ],
            ),

            // Email
            if (reservation.clientEmail != null &&
                reservation.clientEmail!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    const Icon(Icons.email, size: 16, color: Colors.grey),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        reservation.clientEmail!,
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),

            // Botones de acción
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () async {
                      await _service.cancelReservation(
                        reservationId: reservation.reservationId,
                      );
                      await _loadReservations();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Solicitud rechazada'),
                            backgroundColor: Colors.red,
                            duration: Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.close),
                    label: const Text('Rechazar'),
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                  ),
                  const SizedBox(width: 8),
                    ElevatedButton.icon(
                    onPressed: () async {
                      debugPrint('');
                      debugPrint('🔵 BOTÓN CONFIRMAR PRESIONADO');
                      debugPrint('   Reservation ID: ${reservation.reservationId}');
                      debugPrint('   Publication ID: ${reservation.publicationId}');
                      
                      await _service.confirmReservation(
                        reservationId: reservation.reservationId,
                        publicationId: reservation.publicationId,
                      );
                      
                      debugPrint('');
                      debugPrint('⏳ Esperando 500ms antes de recargar...');
                      await Future.delayed(const Duration(milliseconds: 500));
                      
                      debugPrint('🔄 Recargando lista de reservas...');
                      
                      // ✅ WORKAROUND: Eliminar la reserva de la lista localmente
                      // Esto asegura que desaparezca inmediatamente mientras el backend se actualiza
                      setState(() {
                        _reservations.removeWhere((res) => 
                          res.reservationId == reservation.reservationId
                        );
                        debugPrint('   ✅ Reserva eliminada de la lista local');
                      });
                      
                      // Recargar desde el backend de todas formas
                      await _loadReservations();
                      
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Solicitud confirmada de ${reservation.clientUsername ?? "usuario"}'),
                            backgroundColor: const Color(0xFF4E8138),
                            duration: const Duration(seconds: 3),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.check),
                    label: const Text('Confirmar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4E8138),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}