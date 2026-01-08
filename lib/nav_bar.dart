import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:peskaos_front/features/eco_scanner/presentation/pages/eco_scanner_screen.dart';
import 'package:peskaos_front/features/profile/presentation/pages/no_log_profile_screen.dart';
import 'package:peskaos_front/features/profile/presentation/pages/profile_screen.dart';
import 'package:peskaos_front/features/events/presentation/pages/admin_events_screen.dart';
import 'package:peskaos_front/features/events/presentation/pages/institution_events_screen.dart';

import 'Chats/screens/chats_screen.dart';
import 'Home/home_screen.dart';
import 'features/authentication/presentation/bloc/auth_bloc.dart';
import 'features/authentication/presentation/bloc/auth_state.dart';
import 'features/eco_trader/presentation/pages/ecotrader_screen.dart';

class NavBar extends StatelessWidget {
  final String currentScreen;

  const NavBar({required this.currentScreen, super.key});

  Widget _navItem(
    BuildContext context,
    IconData icon,
    String screen, {
    double size = 26,
  }) {
    final bool isSelected = currentScreen == screen;
    final authState = context.read<AuthBloc>().state;
    final userRole = authState is Authenticated ? authState.user.role : null;

    return GestureDetector(
      onTap: () {
        if (isSelected) return;

        Widget targetScreen;

        switch (screen) {
          case 'scanner':
            targetScreen = const EcoScannerScreen();
            break;
          case 'trader':
            targetScreen = const EcoTraderScreen();
            break;
          case 'home':
            targetScreen = const HomeScreen();
            break;
          case 'events':
            if (userRole == 'institution') {
              targetScreen = const InstitutionEventsScreen();
            } else {
              targetScreen = const AdminEventsScreen();
            }
            break;
          case 'chats':
            targetScreen = const ChatsScreen();
            break;
          case 'profile':
            if (authState is Authenticated) {
              targetScreen = const ProfileScreen();
            } else {
              targetScreen = const NoLogProfileScreen();
            }
            break;
          default:
            targetScreen = const HomeScreen();
        }

        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                targetScreen,
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return child; // Sin animación
                },
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isSelected ? Colors.white : Colors.transparent,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Icon(
          icon,
          size: isSelected ? size + 4 : size,
          color: isSelected ? const Color(0xFF4E8138) : Colors.white,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color barColor = Color(0xFF4E8138);
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    final authState = context.watch<AuthBloc>().state;
    final userRole = authState is Authenticated ? authState.user.role : null;
    final bool isAdmin = userRole == 'admin';
    final bool isInstitution = userRole == 'institution';

    final List<Map<String, dynamic>> destinations;

    if (isAdmin) {
      destinations = [
        {'icon': Icons.event, 'screen': 'events', 'size': 26.0},
        {'icon': Icons.map, 'screen': 'home', 'size': 30.0},
        {'icon': Icons.person_outline, 'screen': 'profile', 'size': 26.0},
      ];
    } else if (isInstitution) {
      destinations = [
        {'icon': Icons.storefront, 'screen': 'trader', 'size': 26.0},
        {'icon': Icons.map, 'screen': 'home', 'size': 30.0},
        {'icon': Icons.person_outline, 'screen': 'profile', 'size': 26.0},
      ];
    } else {
      destinations = [
        {'icon': Icons.qr_code_scanner, 'screen': 'scanner', 'size': 26.0},
        {'icon': Icons.storefront, 'screen': 'trader', 'size': 26.0},
        {'icon': Icons.map, 'screen': 'home', 'size': 30.0},
        {'icon': Icons.chat_bubble_outline, 'screen': 'chats', 'size': 26.0},
        {'icon': Icons.person_outline, 'screen': 'profile', 'size': 26.0},
      ];
    }

    return Container(
      padding: EdgeInsets.only(
        top: 6,
        bottom: bottomPadding > 0 ? bottomPadding + 6 : 6,
      ),
      decoration: const BoxDecoration(
        color: barColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            offset: Offset(0, -2),
            blurRadius: 6,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: destinations
            .map(
              (dest) => _navItem(
                context,
                dest['icon'] as IconData,
                dest['screen'] as String,
                size: (dest['size'] as double?) ?? 26,
              ),
            )
            .toList(),
      ),
    );
  }
}
