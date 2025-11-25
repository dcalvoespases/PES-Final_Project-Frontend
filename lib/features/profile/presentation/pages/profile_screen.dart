import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:peskaos_front/features/authentication/presentation/pages/welcome_page.dart';
import 'package:peskaos_front/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:peskaos_front/features/authentication/presentation/bloc/auth_event.dart';
import 'package:peskaos_front/features/authentication/presentation/bloc/auth_state.dart';
import 'package:peskaos_front/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:peskaos_front/features/profile/presentation/bloc/profile_event.dart';
import 'package:peskaos_front/features/profile/presentation/bloc/profile_state.dart';
import 'package:peskaos_front/features/profile/presentation/pages/edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color backgroundColor = Color(0xFF38A83F);
  static const Color darkGreen = Color(0xFF1B5E20);

  @override
  void initState() {
    super.initState();
    // Load profile when opening screen
    context.read<ProfileBloc>().add(const LoadProfileRequested());
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Cerrar sesión'),
          content: const Text('¿Seguro que deseas cerrar sesión?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                context.read<AuthBloc>().add(const LogoutRequested());
                // Also clear profile state
                context.read<ProfileBloc>().add(const ClearProfileRequested());
              },
              child: const Text('Cerrar sesión'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is Unauthenticated) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const WelcomeScreen()),
            (route) => false,
          );
        }
      },
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: SafeArea(
          child: BlocConsumer<ProfileBloc, ProfileState>(
            listener: (context, state) {
              if (state is ProfileError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.message), backgroundColor: Colors.red),
                );
              }
              if (state is ProfileUpdated) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.message), backgroundColor: Colors.green),
                );
              }
            },
            builder: (context, state) {
              if (state is ProfileLoading || state is ProfileInitial) {
                return const Center(child: CircularProgressIndicator(color: Colors.white));
              }

              if (state is ProfileLoaded) {
                final profile = state.profile;
                return _buildProfileContent(profile);
              }

              if (state is ProfileEmpty) {
                return _buildUnauthenticatedPrompt();
              }

              if (state is ProfileError) {
                return _buildErrorState(state.message);
              }

              return _buildErrorState('Estado desconocido');
            },
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 80),
            const SizedBox(height: 20),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileContent(dynamic profile) {
    final points = profile.points ?? 0;
    final displayName = '${profile.name} ${profile.surname ?? ''}'.trim();

    return RefreshIndicator(
      onRefresh: () async {
        context.read<ProfileBloc>().add(const LoadProfileRequested());
      },
      color: darkGreen,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Text('Perfil', style: GoogleFonts.montserrat(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.white, size: 28),
                    onPressed: () async {
                      final currentData = {
                        'name': profile.name,
                        'surname': profile.surname ?? '',
                        'username': profile.username,
                        'email': profile.email,
                        'phone': profile.phone ?? '',
                        'address': profile.address ?? '',
                        'birth_date': profile.birthDate?.toIso8601String().split('T')[0] ?? '',
                        'description': profile.description ?? '',
                      };
                      final updated = await Navigator.of(context).push<bool?>(
                        MaterialPageRoute(builder: (_) => EditProfileScreen(currentData: currentData)),
                      );
                      if (updated == true) {
                        // Refresh profile after editing
                        context.read<ProfileBloc>().add(const LoadProfileRequested());
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(displayName, style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(profile.username, style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Puntos: $points', style: const TextStyle(fontWeight: FontWeight.bold)),
                        ElevatedButton(onPressed: _handleLogout, style: ElevatedButton.styleFrom(backgroundColor: darkGreen), child: const Text('Cerrar sesión')),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUnauthenticatedPrompt() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person_outline, color: Colors.white, size: 90),
            const SizedBox(height: 20),
            Text('Para acceder al perfil debes iniciar sesión', style: GoogleFonts.montserrat(color: Colors.white, fontSize: 16), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const WelcomeScreen())),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: darkGreen),
                child: const Text('Iniciar sesión'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
