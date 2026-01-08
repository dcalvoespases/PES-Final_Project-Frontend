import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';
import 'package:peskaos_front/nav_bar.dart';
import 'package:peskaos_front/core/utils/snackbar_service.dart' as snackbar_service;
import 'package:peskaos_front/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:peskaos_front/features/authentication/presentation/bloc/auth_state.dart';

import '../../data/events_service.dart';
import '../../domain/entities/event.dart';
import 'widgets/event_card.dart';
import 'event_form_page.dart';
import '../../../users/data/user_service.dart';

class AdminEventsScreen extends StatefulWidget {
  const AdminEventsScreen({super.key});

  @override
  State<AdminEventsScreen> createState() => _AdminEventsScreenState();
}

class _AdminEventsScreenState extends State<AdminEventsScreen> {
  final EventsService _eventsService = EventsService();
  final UserService _userService = const UserService();
  late Future<List<Event>> _eventsFuture;
  String _searchKeyword = '';

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  void _loadEvents() {
    debugPrint('🔄 [AdminEvents] Loading events. Keyword="$_searchKeyword"');
    _eventsFuture = _eventsService.getEvents(keyword: _searchKeyword.isEmpty ? null : _searchKeyword);
  }

  void _refreshEvents() {
    setState(() {
      debugPrint('🔁 [AdminEvents] Refresh requested');
      _loadEvents();
    });
  }

  void _createEvent() {
    final localizations = AppLocalizations.of(context)!;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EventFormPage(
          onSave: (name, description, startDate, endDate, address, lat, lon, image) async {
            try {
              await _eventsService.createEvent(
                name: name,
                description: description,
                startDate: startDate,
                endDate: endDate,
                address: address,
                lat: lat,
                lon: lon,
                image: image,
              );
              if (mounted) {
                snackbar_service.SnackbarService.showNotification(
                  title: localizations.success,
                  message: localizations.eventCreatedSuccess,
                );
                _refreshEvents();
              }
            } catch (e) {
              if (mounted) {
                final msg = e.toString().contains('INVALID_SESSION')
                    ? 'Sesión inválida. Inicia sesión nuevamente.'
                    : e.toString();
                snackbar_service.SnackbarService.showNotification(
                  title: localizations.error,
                  message: '${localizations.errorCreatingEvent}: $msg',
                );
              }
            }
          },
        ),
      ),
    );
  }

  void _editEvent(Event event) {
    final localizations = AppLocalizations.of(context)!;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EventFormPage(
          initialEvent: event,
          onSave: (name, description, startDate, endDate, address, lat, lon, image) async {
            try {
              await _eventsService.updateEvent(
                eventName: event.name,
                name: name != event.name ? name : null,
                description: description != event.description ? description : null,
                startDate: startDate.compareTo(event.startDate) != 0 ? startDate : null,
                endDate: endDate.compareTo(event.endDate) != 0 ? endDate : null,
                address: address,
                lat: lat,
                lon: lon,
                image: image,
              );
              if (mounted) {
                snackbar_service.SnackbarService.showNotification(
                  title: localizations.success,
                  message: localizations.eventUpdatedSuccess,
                );
                _refreshEvents();
              }
            } catch (e) {
              if (mounted) {
                final msg = e.toString().contains('INVALID_SESSION')
                    ? 'Sesión inválida. Inicia sesión nuevamente.'
                    : e.toString();
                snackbar_service.SnackbarService.showNotification(
                  title: localizations.error,
                  message: '${localizations.errorUpdatingEvent}: $msg',
                );
              }
            }
          },
        ),
      ),
    );
  }

  void _deleteEvent(Event event) {
    final localizations = AppLocalizations.of(context)!;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizations.confirmDeletion),
        content: Text(localizations.confirmDeleteEvent(event.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(localizations.cancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _eventsService.deleteEvent(event.name);
                if (mounted) {
                  snackbar_service.SnackbarService.showNotification(
                    title: localizations.success,
                    message: localizations.eventDeletedSuccess,
                  );
                  _refreshEvents();
                }
              } catch (e) {
                if (mounted) {
                  final msg = e.toString().contains('INVALID_SESSION')
                      ? 'Sesión inválida. Inicia sesión nuevamente.'
                      : e.toString();
                  snackbar_service.SnackbarService.showNotification(
                    title: localizations.error,
                    message: '${localizations.errorDeletingEvent}: $msg',
                  );
                }
              }
            },
            child: Text(localizations.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
  /////////////////////Eliminar//////////////////

  Future<void> _diagnoseRole() async {
    try {
      final me = await _userService.getMe();
      final role = me['role'] ?? me['type'] ?? me['user_type'] ?? 'desconocido';
      final extra = me.keys
          .where((k) => ['role', 'type', 'user_type', 'email', 'username', 'id', 'uid'].contains(k))
          .map((k) => '$k: ${me[k]}')
          .join('\n');
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Diagnóstico de rol'),
          content: Text('Rol (backend): $role\n$extra'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar')),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Diagnóstico falló: $e')),
      );
    }
  }

  ///////////////////Eliminar////////////////////

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final isAdmin = authState is Authenticated && authState.user.role == 'admin';
    final localizations = AppLocalizations.of(context)!;

    // Mostrar pantalla de no autorizado si no es admin
    if (!isAdmin) {
      return Scaffold(
        extendBody: true,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                localizations.noPermission,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: Text(localizations.goBack),
              ),
            ],
          ),
        ),
        bottomNavigationBar: NavBar(currentScreen: 'home'),
      );
    }

    return Scaffold(
      extendBody: true,
      body: Column(
        children: [
          // Top app bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            color: Colors.green[800],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        localizations.eventManagement,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Diagnóstico',
                      icon: const Icon(Icons.info_outline, color: Colors.white),
                      onPressed: _diagnoseRole,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Search bar
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        _searchKeyword = value;
                      });
                      debugPrint('🔍 [AdminEvents] Search changed to: $value');
                      _loadEvents();
                    },
                    decoration: InputDecoration(
                      hintText: localizations.searchEvents,
                      border: InputBorder.none,
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      suffixIcon: _searchKeyword.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                setState(() {
                                  _searchKeyword = '';
                                });
                                debugPrint('🧹 [AdminEvents] Search cleared');
                                _loadEvents();
                              },
                            )
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Content
          Expanded(
            child: FutureBuilder<List<Event>>(
              future: _eventsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.green),
                  );
                }

                if (snapshot.hasError) {
                  debugPrint('❌ [AdminEvents] Error loading events: ${snapshot.error}');
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 64, color: Colors.red),
                        const SizedBox(height: 16),
                        Text(
                          '${localizations.error}: ${snapshot.error}',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _refreshEvents,
                          child: Text(localizations.retry),
                        ),
                      ],
                    ),
                  );
                }

                final events = snapshot.data ?? [];
                debugPrint('📦 [AdminEvents] Events loaded: ${events.length}');

                if (events.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.event_note_outlined, size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(localizations.noEventsAvailable),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _createEvent,
                          icon: const Icon(Icons.add),
                          label: Text(localizations.createEvent),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green[800],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    _refreshEvents();
                    await _eventsFuture;
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: events.length,
                    itemBuilder: (context, index) {
                      final event = events[index];
                      return EventCard(
                        event: event,
                        isAdmin: true,
                        onEdit: () => _editEvent(event),
                        onDelete: () => _deleteEvent(event),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createEvent,
        backgroundColor: Colors.green[800],
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: NavBar(currentScreen: 'events'),
    );
  }
}
