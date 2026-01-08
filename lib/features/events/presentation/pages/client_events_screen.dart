import 'package:flutter/material.dart';
import 'package:peskaos_front/nav_bar.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';

import '../../data/events_service.dart';
import '../../domain/entities/event.dart';
import 'widgets/event_card.dart';
import 'event_details_screen.dart';

class ClientEventsScreen extends StatefulWidget {
  const ClientEventsScreen({super.key});

  @override
  State<ClientEventsScreen> createState() => _ClientEventsScreenState();
}

class _ClientEventsScreenState extends State<ClientEventsScreen> {
  final EventsService _eventsService = EventsService();
  late Future<List<Event>> _eventsFuture;
  String _searchKeyword = '';

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  void _loadEvents() {
    debugPrint('🔄 [ClientEvents] Loading events. Keyword="$_searchKeyword"');
    _eventsFuture = _eventsService.getEvents(keyword: _searchKeyword.isEmpty ? null : _searchKeyword);
  }

  void _refreshEvents() {
    setState(() {
      debugPrint('🔁 [ClientEvents] Refresh requested');
      _loadEvents();
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    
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
                Text(
                  localizations.events,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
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
                      debugPrint('🔍 [ClientEvents] Search changed to: $value');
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
                                debugPrint('🧹 [ClientEvents] Search cleared');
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
                  debugPrint('❌ [ClientEvents] Error loading events: ${snapshot.error}');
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
                debugPrint('📦 [ClientEvents] Events loaded: ${events.length}');

                if (events.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.event_note_outlined, size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(localizations.noEventsAvailable),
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
                        isAdmin: false,
                        onEdit: () {},
                        onDelete: () {},
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavBar(currentScreen: 'home'),
    );
  }
}
