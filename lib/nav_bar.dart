import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'Home/home_screen.dart';
import 'features/authentication/presentation/bloc/auth_state.dart';
import 'features/eco_trader/presentation/pages/ecotrader_screen.dart';
import 'ecoscanner_screen.dart';
import 'Chats/chats_screen.dart';
import 'profile_screen.dart';
import 'nolog_profile_screen.dart';
import 'features/authentication/presentation/bloc/auth_bloc.dart';

class NavBar extends StatelessWidget {
  final String currentScreen;

  const NavBar({super.key, required this.currentScreen});

  Widget _navItem(BuildContext context, IconData icon, String screen, {double size = 26}) {
    bool isSelected = currentScreen == screen;

    return GestureDetector(
      onTap: () {
        if (isSelected) return;

        switch (screen) {
          case 'scanner':
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const EcoScannerScreen()),
            );
            break;
          case 'trader':
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const EcoTraderScreen()),
            );
            break;
          case 'home':
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            );
            break;
          case 'chats':
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ChatsScreen()),
            );
            break;
          case 'profile':
            // ✅ Usar BlocBuilder para decidir según estado de AuthBloc
            final authState = context.read<AuthBloc>().state;
            
            if (authState is Authenticated) {
              // Usuario autenticado → ProfileScreen con datos
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            } else {
              // Usuario no autenticado → NoLogProfileScreen
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const NoLogProfileScreen()),
              );
            }
            break;
        }
      },
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isSelected ? Colors.white : Colors.transparent,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.white.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Icon(
          icon,
          size: isSelected ? size + 4 : size,
          color: isSelected ? Colors.green[800] : Colors.white,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color barColor = Color(0xFF2E7D32);
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.only(
        top: 6,
        bottom: bottomPadding > 0 ? bottomPadding + 6 : 6,
      ),
      decoration: BoxDecoration(
        color: barColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            offset: const Offset(0, -2),
            blurRadius: 6,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _navItem(context, Icons.qr_code_scanner, 'scanner'),
          _navItem(context, Icons.storefront, 'trader'),
          _navItem(context, Icons.map, 'home', size: 30),
          _navItem(context, Icons.chat_bubble_outline, 'chats'),
          _navItem(context, Icons.person_outline, 'profile'),
        ],
      ),
    );
  }
}
