import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:peskaos_front/features/eco_trader/data/reservations_service.dart';
import 'package:peskaos_front/features/eco_trader/domain/entities/reservation.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';
import 'package:peskaos_front/session_manager.dart';
import 'dart:convert';
import 'package:peskaos_front/core/network/api_config.dart';

class ReservationsScreen extends StatefulWidget {
  const ReservationsScreen({super.key});

  @override
  State<ReservationsScreen> createState() => _ReservationsScreenState();
}

class _ReservationsScreenState extends State<ReservationsScreen> {
  late Future<List<Reservation>> _reservationsFuture;
  final ReservationsService _service = ReservationsService();
  final Logger _logger = Logger();
  final Map<String, String> _titleCache = {};
  final Map<String, String> _usernameCache = {};

  @override
  void initState() {
    super.initState();
    _reservationsFuture = _loadReservations();
  }

  Future<List<Reservation>> _loadReservations() async {
    debugPrint('');
    debugPrint('🔄 ReservationsScreen._loadReservations()');
    
    try {
      final userProfile = await SessionManager.getUserProfile();
      debugPrint('👤 UserProfile recibido:');
      debugPrint('   Keys: ${userProfile.keys.toList()}');
      debugPrint('   Contenido completo:');
      userProfile.forEach((key, value) {
        debugPrint('      $key: $value');
      });
      
      final userId = userProfile['uid'] ?? 
                     userProfile['id'] ?? 
                     userProfile['user_id'] ?? 
                     userProfile['_id'] ?? 
                     '';
      
      debugPrint('');
      debugPrint('   UID extraído: $userId');
      debugPrint('   Username: ${userProfile['username']}');
      debugPrint('   Name: ${userProfile['name']}');
      
      if (userId.isEmpty) {
        debugPrint('   ⚠️ WARNING: userId está vacío!');
        debugPrint('   Revisando otros campos posibles...');
        final altId = userProfile['id'] ?? userProfile['user_id'] ?? userProfile['_id'];
        debugPrint('   ID alternativo encontrado: $altId');
        
        if (altId == null || altId.toString().isEmpty) {
          throw Exception('No se pudo obtener el ID del usuario del perfil');
        }
      }
      
      debugPrint('');
      debugPrint('📞 Llamando a getUserReservations con userId: $userId');
      debugPrint('💡 Este userId debe ser: Dm22yDRfXHOEsNCS4hIVXoErEo83 (aut1)');
      debugPrint('');
      
      final reservations = await _service.getUserReservations(userId: userId);
      
      debugPrint('');
      debugPrint('✅ Reservas cargadas exitosamente');
      debugPrint('   Total: ${reservations.length}');
      
      return reservations;
    } catch (e, st) {
      debugPrint('');
      debugPrint('❌ ERROR en _loadReservations:');
      debugPrint('   Error: $e');
      debugPrint('   StackTrace: $st');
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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.confirmReservation),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      _logger.e('Error confirming reservation: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.errorLoadingReservations),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _cancelReservation(String reservationId) async {
    try {
      await _service.cancelReservation(reservationId: reservationId);
      setState(() {
        _reservationsFuture = _loadReservations();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.cancelReservation),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      _logger.e('Error cancelling reservation: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.errorLoadingReservations),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<String> _getPublicationTitle(dynamic reservation, dynamic trade) async {
    debugPrint('🔍 _getPublicationTitle called');
    debugPrint('   reservation type: ${reservation.runtimeType}');
    debugPrint('   trade type: ${trade.runtimeType}');
    
    // 1) Leer desde trade.publication.title (embebido en la respuesta)
    try {
      if (trade is Map) {
        debugPrint('   trade is Map, keys: ${trade.keys.toList()}');
        final pub = trade['publication'];
        debugPrint('   publication: $pub');
        if (pub is Map) {
          debugPrint('   publication keys: ${pub.keys.toList()}');
          final title = pub['title'];
          debugPrint('   title found: $title');
          if (title != null && title.toString().trim().isNotEmpty) {
            final t = title.toString();
            final tid = trade['trade_id']?.toString();
            if (tid != null && tid.isNotEmpty) _titleCache[tid] = t;
            debugPrint('   ✅ Returning title from embedded: $t');
            return t;
          }
        }
      }
    } catch (e) {
      debugPrint('   ❌ Error reading embedded title: $e');
    }

    // 2) Resolver por trade_id
    String? tradeId;
    try {
      if (reservation is Map) {
        tradeId = reservation['trade_id']?.toString();
      }
      if (tradeId == null || tradeId.isEmpty) {
        if (trade is Map) {
          tradeId = trade['trade_id']?.toString();
        }
      }
    } catch (_) {}

    debugPrint('   trade_id extracted: $tradeId');

    if (tradeId == null || tradeId.isEmpty) {
      debugPrint('   ❌ No trade_id, returning unknownProduct');
      return AppLocalizations.of(context)!.unknownProduct;
    }

    if (_titleCache.containsKey(tradeId)) {
      debugPrint('   ✅ Returning from cache: ${_titleCache[tradeId]}');
      return _titleCache[tradeId]!;
    }

    try {
      final url = '${ApiConfig.baseUrl}/api/publications/trades/$tradeId';
      debugPrint('   📡 Fetching from API: $url');
      final resp = await SessionManager.getWithAuth(url);
      debugPrint('   API response status: ${resp.statusCode}');
      if (resp.statusCode == 200) {
        final decoded = jsonDecode(resp.body);
        debugPrint('   API response body: $decoded');
        final data = decoded is Map && decoded['data'] != null ? decoded['data'] : decoded;
        final title = (data['title'] ?? '').toString();
        if (title.isNotEmpty) {
          _titleCache[tradeId] = title;
          debugPrint('   ✅ Returning from API: $title');
          return title;
        }
      }
    } catch (e) {
      debugPrint('   ❌ API error: $e');
      _logger.w('Error fetching title for trade $tradeId: $e');
    }
    debugPrint('   ❌ Fallback to unknownProduct');
    return AppLocalizations.of(context)!.unknownProduct;
  }

  Future<String> _getRequesterUsername(dynamic reservation) async {
    debugPrint('🔍 _getRequesterUsername called');
    debugPrint('   reservation type: ${reservation.runtimeType}');
    
    // 2) Resolver por client_id
    String? clientId;
    try {
      if (reservation is Map) {
        debugPrint('   reservation keys: ${reservation.keys.toList()}');
        clientId = reservation['client_id']?.toString();
        debugPrint('   client_id from reservation: $clientId');
      }
    } catch (e) {
      debugPrint('   ❌ Error extracting client_id: $e');
    }

    if (clientId == null || clientId.isEmpty) {
      debugPrint('   ❌ No client_id found');
      return '—';
    }

    if (_usernameCache.containsKey(clientId)) {
      debugPrint('   ✅ Returning from cache: ${_usernameCache[clientId]}');
      return _usernameCache[clientId]!;
    }

    try {
      final url = '${ApiConfig.baseUrl}/api/users/$clientId';
      debugPrint('   📡 Fetching from API: $url');
      final resp = await SessionManager.getWithAuth(url);
      debugPrint('   API response status: ${resp.statusCode}');
      debugPrint('   API response body: ${resp.body}');
      if (resp.statusCode == 200) {
        final decoded = jsonDecode(resp.body);
        final data = decoded is Map && decoded['data'] != null ? decoded['data'] : decoded;
        debugPrint('   Decoded data: $data');
        final username = (data['username'] ?? '').toString();
        if (username.isNotEmpty) {
          _usernameCache[clientId] = username;
          debugPrint('   ✅ Returning username from API: $username');
          return username;
        }
      }
    } catch (e) {
      debugPrint('   ❌ API error: $e');
      _logger.w('Error fetching username for client $clientId: $e');
    }
    debugPrint('   ❌ Fallback to —');
    return '—';
  }

  Future<String> _getPublicationTitleById(String? tradeId, dynamic trade) async {
    debugPrint('🔍 _getPublicationTitleById called with tradeId: $tradeId');
    
    // 1) Intentar leer desde trade.publication.title (si trade es un objeto Trade)
    if (trade != null) {
      try {
        final publication = trade.publication;
        if (publication != null) {
          final title = publication.title;
          if (title != null && title.toString().trim().isNotEmpty) {
            debugPrint('   ✅ Title from embedded publication: $title');
            return title;
          }
        }
      } catch (e) {
        debugPrint('   ⚠️ Error reading embedded publication: $e');
      }
    }

    if (tradeId == null || tradeId.isEmpty) {
      debugPrint('   ❌ No tradeId provided');
      return AppLocalizations.of(context)!.unknownProduct;
    }

    if (_titleCache.containsKey(tradeId)) {
      debugPrint('   ✅ Title from cache: ${_titleCache[tradeId]}');
      return _titleCache[tradeId]!;
    }

    try {
      final url = '${ApiConfig.baseUrl}/api/publications/trades/$tradeId';
      debugPrint('   📡 Fetching title from: $url');
      final resp = await SessionManager.getWithAuth(url);
      debugPrint('   Response status: ${resp.statusCode}');
      if (resp.statusCode == 200) {
        final decoded = jsonDecode(resp.body);
        final data = decoded is Map && decoded['data'] != null ? decoded['data'] : decoded;
        final title = (data['title'] ?? '').toString();
        if (title.isNotEmpty) {
          _titleCache[tradeId] = title;
          debugPrint('   ✅ Title from API: $title');
          return title;
        }
      }
    } catch (e) {
      debugPrint('   ❌ API error: $e');
    }
    return AppLocalizations.of(context)!.unknownProduct;
  }

  Future<String> _getRequesterUsernameById(String? clientId) async {
    debugPrint('🔍 _getRequesterUsernameById called with clientId: $clientId');
    
    if (clientId == null || clientId.isEmpty) {
      debugPrint('   ❌ No clientId provided');
      return '—';
    }

    if (_usernameCache.containsKey(clientId)) {
      debugPrint('   ✅ Username from cache: ${_usernameCache[clientId]}');
      return _usernameCache[clientId]!;
    }

    try {
      final url = '${ApiConfig.baseUrl}/api/users/$clientId';
      debugPrint('   📡 Fetching username from: $url');
      final resp = await SessionManager.getWithAuth(url);
      debugPrint('   Response status: ${resp.statusCode}');
      if (resp.statusCode == 200) {
        final decoded = jsonDecode(resp.body);
        final data = decoded is Map && decoded['data'] != null ? decoded['data'] : decoded;
        final username = (data['username'] ?? '').toString();
        if (username.isNotEmpty) {
          _usernameCache[clientId] = username;
          debugPrint('   ✅ Username from API: $username');
          return username;
        }
      } else {
        debugPrint('   ⚠️ API returned ${resp.statusCode}: ${resp.body}');
      }
    } catch (e) {
      debugPrint('   ❌ API error: $e');
    }
    return '—';
  }

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFFF5F5F5);
    const Color darkGreen = Color(0xFF1B5E20);
    const Color cardColor = Colors.white;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.reservationsHeader,
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w700),
        ),
        backgroundColor: darkGreen,
      ),
      body: FutureBuilder<List<Reservation>>(
        future: _reservationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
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

              debugPrint('🔍 Building card for reservation $index');
              debugPrint('   res.reservationId: ${res.reservationId}');
              debugPrint('   res.tradeId: ${res.tradeId}');
              debugPrint('   res.clientId: ${res.clientId}');

              // Acceso a puntos desde res.trade.pointsPrice (según swagger: TradeDetails.points_price)
              String _computeEcoPoints() {
                try {
                  final pts = res.trade?.pointsPrice;
                  if (pts != null) return pts.toString();
                } catch (_) {}
                return '—';
              }

              final ecoPointsText = _computeEcoPoints();
              
              // Pasar tradeId y clientId directamente desde la entidad Reservation
              final titleFuture = _getPublicationTitleById(res.tradeId, res.trade);
              final requesterFuture = _getRequesterUsernameById(res.clientId);

              const Color darkGreen = Color(0xFF1B5E20);
              const Color badgeBg = Color(0xFFE8F5E9);
              const Color badgeFg = Color(0xFF2E7D32);

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: FutureBuilder<String>(
                              future: titleFuture,
                              builder: (ctx, snap) {
                                final title = (snap.data?.isNotEmpty ?? false)
                                    ? snap.data!
                                    : AppLocalizations.of(context)!.unknownProduct;
                                return Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    title,
                                    textAlign: TextAlign.left,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.montserrat(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: darkGreen,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: badgeBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.eco, size: 16, color: badgeFg),
                                const SizedBox(width: 6),
                                Text(
                                  'EcoPoints: $ecoPointsText',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: badgeFg,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.person_outline, size: 16, color: Colors.black54),
                          const SizedBox(width: 6),
                          FutureBuilder<String>(
                            future: requesterFuture,
                            builder: (ctx, snap) => Text(
                              'Solicitante: ${snap.data ?? '—'}',
                              style: GoogleFonts.montserrat(
                                fontSize: 13,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: res.reservationId.isEmpty 
                                ? null 
                                : () => _confirmReservation(res.reservationId),
                            child: Text(AppLocalizations.of(context)!.confirmReservation),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: res.reservationId.isEmpty 
                                ? null 
                                : () => _cancelReservation(res.reservationId),
                            child: Text(AppLocalizations.of(context)!.cancelReservation),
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
