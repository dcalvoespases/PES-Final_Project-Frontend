import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:peskaos_front/core/di/injection_container.dart';
import 'package:peskaos_front/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:peskaos_front/features/authentication/presentation/bloc/auth_event.dart';
import 'package:peskaos_front/features/authentication/presentation/bloc/auth_state.dart';
import 'package:peskaos_front/features/authentication/presentation/pages/login_page.dart';
import 'package:peskaos_front/features/authentication/presentation/pages/register_page.dart';
import 'package:peskaos_front/features/authentication/presentation/pages/welcome_page.dart';
import 'package:peskaos_front/features/ecopoints/presentation/bloc/ecopoints_bloc.dart';
import 'package:peskaos_front/features/ecopoints/presentation/bloc/ecopoints_event.dart';
import 'package:peskaos_front/features/ecopoints/presentation/pages/ecopoints_main_screen.dart';
import 'package:peskaos_front/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:peskaos_front/features/profile/presentation/bloc/profile_event.dart';
import 'package:peskaos_front/features/profile/presentation/bloc/profile_state.dart';
import 'package:peskaos_front/features/profile/presentation/pages/edit_profile_screen.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/network/api_config.dart';
import '../../../../nav_bar.dart';
import '../../../../session_manager.dart';
import '../../../../locale_controller.dart';
import '../../../../perfil_usuari/controllers/user_trade_history_controller.dart';
import '../../../../perfil_usuari/services/user_trade_history_service.dart';
import '../../../../perfil_usuari/widgets/user_trade_history_section.dart';
import 'faq_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color darkGreen = Color(0xFF1B5E20);
  static const Color lightGreen = Color(0xFF4CAF50);
  static  const Color logoColor = Color(0xFF4E8138);
  static const Color boxColor = Color(0xFF639D4A);

  late UserTradeHistoryController _tradeHistoryController;
  String? _profilePictureUrl;
  bool _isUploadingAvatar = false;

  @override
  void initState() {
    super.initState();
    // Cargar perfil cuando se abra la pantalla
    context.read<ProfileBloc>().add(const LoadProfileFromClaimsRequested());
    
    // Inicializar controlador de historial de trades
    _tradeHistoryController = UserTradeHistoryController(
      UserTradeHistoryService(ApiConfig.baseUrl),
    );
    // Cargar historial de trades
    _tradeHistoryController.loadTradeHistory();

    // Cargar imagen de perfil desde backend
    _loadProfilePicture();
  }

  @override
  void dispose() {
    _tradeHistoryController.dispose();
    super.dispose();
  }

  Future<void> _loadProfilePicture() async {
    try {
      // Preferir estado del ProfileBloc si está disponible
      final currentState = context.read<ProfileBloc>().state;
      String? url;
      if (currentState is ProfileLoaded) {
        url = currentState.profile.profilePicture;
      } else {
        // Fallback: lectura directa del backend
        final profile = await SessionManager.getUserProfile();
        url = profile['profile_picture']?.toString();
      }
      debugPrint('🖼️ Perfil: valor raw profile_picture=${url ?? 'null'}');
      if (mounted && url != null && url.isNotEmpty) {
        setState(() {
          _profilePictureUrl = url;
        });
      }
      debugPrint('🖼️ Perfil: pictureURL=${_profilePictureUrl ?? 'null'}');
    } catch (e) {
      debugPrint('❌ No se pudo cargar la imagen de perfil: $e');
    }
  }

  Future<void> _changeAvatarFromSource(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (picked == null) return;

      setState(() => _isUploadingAvatar = true);
      final file = File(picked.path);
      final url = '${ApiConfig.apiUsers}/me';
      final resp = await SessionManager.putMultipartWithAuth(url, {}, imageFile: file);
      debugPrint('📥 update avatar status=${resp.statusCode} body=${resp.body}');
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        final pic = (data is Map && data['data'] is Map) ? data['data']['profile_picture'] : null;
        if (pic != null && pic.toString().isNotEmpty) {
          setState(() {
            _profilePictureUrl = pic.toString();
          });
        }
        // Recargar perfil desde backend para persistir cambios
        if (mounted) {
          context.read<ProfileBloc>().add(const LoadProfileFromClaimsRequested());
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.updatedProfile)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.serverProblemTryAgain)),
        );
      }
    } catch (e) {
      debugPrint('❌ Error actualizando avatar: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isUploadingAvatar = false);
    }
  }

  Future<void> _removeAvatar() async {
    try {
      setState(() => _isUploadingAvatar = true);
      final url = '${ApiConfig.apiUsers}/me';
      // Enviar multipart/form-data sin archivo y con flag de eliminación
      final resp = await SessionManager.putMultipartWithAuth(
        url,
        {
          'removeImage': 'true',
        },
      );
      debugPrint('📥 remove avatar status=${resp.statusCode} body=${resp.body}');
      if (resp.statusCode == 200) {
        setState(() {
          _profilePictureUrl = null;
        });
        // Recargar perfil desde backend para persistir cambios
        if (mounted) {
          context.read<ProfileBloc>().add(const LoadProfileFromClaimsRequested());
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.updatedProfile)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.serverProblemTryAgain)),
        );
      }
    } catch (e) {
      debugPrint('❌ Error eliminando avatar: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isUploadingAvatar = false);
    }
  }

  void _showAvatarActions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: logoColor),
                title: Text(AppLocalizations.of(context)!.camera),
                onTap: () {
                  Navigator.pop(ctx);
                  _changeAvatarFromSource(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: logoColor),
                title: Text(AppLocalizations.of(context)!.gallery),
                onTap: () {
                  Navigator.pop(ctx);
                  _changeAvatarFromSource(ImageSource.gallery);
                },
              ),
              if (_profilePictureUrl != null) ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: Text(AppLocalizations.of(context)!.deleteImage),
                onTap: () {
                  Navigator.pop(ctx);
                  _removeAvatar();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  /// Convierte DateTime a formato DD-MM-YYYY
  String _formatDateDDMMYYYY(DateTime? date) {
    if (date == null) return '';
    return '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}';
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.logout),
          content: Text(AppLocalizations.of(context)!.confirmLogout),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                context.read<AuthBloc>().add(const LogoutRequested());
                context.read<ProfileBloc>().add(const ResetProfileRequested());
              },
              child: Text(
                AppLocalizations.of(context)!.logout,
                style: const TextStyle(color: Colors.red),
              ),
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
          // Asegurar que legacy SessionManager refleja el logout
          SessionManager.logout();
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const WelcomeScreen()),
            (route) => false,
          );
        }

        if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: backgroundColor,
        bottomNavigationBar: const NavBar(currentScreen: 'profile'),
        body: BlocConsumer<ProfileBloc, ProfileState>(
          listener: (context, state) {
            if (state is ProfileError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            }
            // Sincronizar avatar tanto en claims como en canonical
            if (state is ProfileLoaded) {
              final url = state.profile.profilePicture;
              if (mounted && url != null && url.isNotEmpty) {
                setState(() {
                  _profilePictureUrl = url;
                });
              }
            }
          },
          builder: (context, state) {
            if (state is ProfileLoading || state is ProfileInitial) {
              return _buildLoadingState();
            }

            if (state is ProfileLoaded) {
              return _buildProfileContent(state.profile);
            }

            if (state is ProfileUnauthenticated) {
              return _buildUnauthenticatedPrompt();
            }

            if (state is ProfileError) {
              return _buildErrorState(state.message);
            }

            return _buildErrorState('Sesión no válida');
          },
        ),
      ),
    );
  }

  /// Estado de carga
  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: logoColor),
          const SizedBox(height: 20),
          Text(
            AppLocalizations.of(context)!.loadingProfile,
            style: const TextStyle(color: logoColor, fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  /// Estado de error
  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 80),
            const SizedBox(height: 20),
            Text(
              message,
              style: GoogleFonts.montserrat(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () {
                context.read<ProfileBloc>().add(const LoadProfileFromClaimsRequested());
              },
              icon: const Icon(Icons.refresh),
              label: Text(AppLocalizations.of(context)!.retry),
              style: ElevatedButton.styleFrom(
                backgroundColor: darkGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Contenido del perfil
  Widget _buildProfileContent(dynamic profile) {
    // Verificar si el usuario es un cliente (solo los clientes tienen historial de trades)
    final isClient = profile.role?.toString().toLowerCase() == 'client';

    return RefreshIndicator(
      onRefresh: () async {
        context.read<ProfileBloc>().add(const LoadProfileFromClaimsRequested());
        if (isClient) {
          await _tradeHistoryController.refresh();
        }
      },
      color: darkGreen,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 30),
              _buildHeader(profile),
              const SizedBox(height: 30),
              _buildPointsCard(profile.points ?? 0),
              const SizedBox(height: 20),
              _buildInfoSection(profile),
              
              // Historial de trades (solo para clientes)
              if (isClient) ...[
                const SizedBox(height: 30),
                Text(
                  AppLocalizations.of(context)!.tradeHistoryTitle,
                  style: GoogleFonts.montserrat(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: logoColor,
                  ),
                ),
                const SizedBox(height: 16),
                ChangeNotifierProvider<UserTradeHistoryController>.value(
                  value: _tradeHistoryController,
                  child: Consumer<UserTradeHistoryController>(
                    builder: (context, controller, _) {
                      if (controller.isLoading) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20.0),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }

                      if (controller.error != null) {
                        return Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.red[50],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.red[200]!),
                          ),
                          child: Text(
                            '${AppLocalizations.of(context)!.errorLabel}: ${controller.error}',
                            style: const TextStyle(color: Colors.red),
                          ),
                        );
                      }

                      return UserTradeHistorySection(
                        completedTrades: controller.completedTrades,
                        pendingTrades: controller.pendingTrades,
                        cancelledTrades: controller.cancelledTrades,
                      );
                    },
                  ),
                ),
              ],
              
              const SizedBox(height: 30),
              _buildLogoutButton(),

              const SizedBox(height: 24),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FAQScreen()),
                  );
                },
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.seeFaq,
                        style: GoogleFonts.montserrat(
                          color: logoColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.chevron_right,
                        color: logoColor,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(dynamic profile) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.public, color: logoColor, size: 28),
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(AppLocalizations.of(context)!.selectLanguageTitle),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      title: Text(AppLocalizations.of(context)!.english),
                      onTap: () async {
                        await LocaleController.changeLocale(const Locale('en'));
                        Navigator.of(context).pop();
                      },
                    ),
                    ListTile(
                      title: Text(AppLocalizations.of(context)!.spanish),
                      onTap: () async {
                        await LocaleController.changeLocale(const Locale('es'));
                        Navigator.of(context).pop();
                      },
                    ),
                    ListTile(
                      title: Text(AppLocalizations.of(context)!.catalan),
                      onTap: () async {
                        await LocaleController.changeLocale(const Locale('ca'));
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        Text(
          AppLocalizations.of(context)!.profile,
          style: GoogleFonts.montserrat(
            color: logoColor,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.edit, color: logoColor, size: 28),
          onPressed: () async {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EditProfileScreen(
                  currentData: {
                    'name': profile.name ?? '',
                    'surname': profile.surname ?? '',
                    'username': profile.username ?? '',
                    'address': profile.address ?? '',
                    'phone': profile.phone?.toString() ?? '',
                    'birth_date': _formatDateDDMMYYYY(profile.birthDate),
                    'description': profile.description ?? '',
                  },
                ),
              ),
            );

            if (result == true && mounted) {
              context.read<ProfileBloc>().add(const LoadProfileFromClaimsRequested());
              _loadProfilePicture();
            }
          },
        ),
      ],
    );
  }

  Widget _buildPointsCard(int points) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BlocProvider(
              create: (context) => sl<EcoPointsBloc>()..add(LoadCurrentPoints()),
              child: const EcoPointsMainScreen(),
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient:const LinearGradient(
            colors: [darkGreen, lightGreen],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: darkGreen.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  AppLocalizations.of(context)!.yourPoints,
                  style: GoogleFonts.montserrat(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      points.toString(),
                      style: GoogleFonts.montserrat(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4.0),
                      child: Text(
                        'ecopoints',
                        style: GoogleFonts.montserrat(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.touch_app,
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      AppLocalizations.of(context)!.tapToViewMore,
                      style: GoogleFonts.montserrat(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 65,
            height: 65,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Image.asset(
              'assets/images/ecopoints.png',
              width: 55,
              height: 55,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildInfoSection(dynamic profile) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.contactInfo,
            style: GoogleFonts.montserrat(
              color: darkGreen,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildAvatar(),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildCompactInfoTile(
                  Icons.person_outline,
                  AppLocalizations.of(context)!.labelName,
                  profile.name ?? '',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildCompactInfoTile(
                  Icons.person_outline,
                  AppLocalizations.of(context)!.labelSurname,
                  profile.surname ?? '',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildCompactInfoTile(
            Icons.alternate_email,
            AppLocalizations.of(context)!.usernameHint,
            profile.username ?? '',
          ),
          const SizedBox(height: 12),
          _buildCompactInfoTile(
            Icons.email_outlined,
            AppLocalizations.of(context)!.email,
            profile.email ?? '',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildPhoneTile(
                  Icons.phone_outlined,
                  AppLocalizations.of(context)!.labelPhone,
                  profile.phone ?? '',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildCompactInfoTile(
                  Icons.cake_outlined,
                  AppLocalizations.of(context)!.labelBirthdate,
                  _formatDateDDMMYYYY(profile.birthDate),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildCompactInfoTile(
            Icons.location_on_outlined,
            AppLocalizations.of(context)!.labelAddress,
            profile.address ?? '',
          ),
          const SizedBox(height: 12),
          // Description shown with multiline styling (matches app style)
          _buildMultilineInfoTile(
            Icons.info_outline,
            AppLocalizations.of(context)!.labelDescription ?? 'Descripción',
            profile.description ?? '',
          ),
        ],
      ),
    );
  }

  Widget _buildMultilineInfoTile(IconData icon, String label, String value) {
    final displayValue = value.isNotEmpty ? value : AppLocalizations.of(context)!.notSpecified;
    final isEmpty = value.trim().isEmpty;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isEmpty ? Colors.grey.shade100 : logoColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isEmpty ? Colors.grey.shade300 : boxColor,
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: isEmpty ? Colors.grey : logoColor,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.montserrat(
                    color: isEmpty ? Colors.grey.shade500 : darkGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  displayValue,
                  style: GoogleFonts.montserrat(
                    color: isEmpty ? Colors.grey : darkGreen,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: logoColor,
            boxShadow: [
              BoxShadow(
                color: darkGreen.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipOval(
            child: (_profilePictureUrl != null)
                ? Image.network(
                    _profilePictureUrl!,
                    fit: BoxFit.cover,
                    width: 70,
                    height: 70,
                    errorBuilder: (ctx, _, __) => const Icon(
                      Icons.person,
                      color: Colors.white,
                      size: 32,
                    ),
                  )
                : const Center(
                    child: Icon(
                      Icons.person,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: InkWell(
            onTap: _isUploadingAvatar ? null : _showAvatarActions,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: _isUploadingAvatar ? Colors.grey : logoColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: darkGreen.withOpacity(0.3),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: _isUploadingAvatar
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.edit, color: Colors.white, size: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompactInfoTile(IconData icon, String label, String value) {
    final displayValue = value.isNotEmpty ? value : AppLocalizations.of(context)!.notSpecified;
    final isEmpty = value.isEmpty;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isEmpty ? Colors.grey.shade100 : logoColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isEmpty ? Colors.grey.shade300 : boxColor,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: isEmpty ? Colors.grey : logoColor,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.montserrat(
                    color: isEmpty ? Colors.grey.shade500 : darkGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  displayValue,
                  style: GoogleFonts.montserrat(
                    color: isEmpty ? Colors.grey : darkGreen,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneTile(IconData icon, String label, String phone) {
    final displayValue = (phone.isNotEmpty) ? phone : AppLocalizations.of(context)!.notSpecified;
    final isEmpty = phone.isEmpty;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isEmpty ? Colors.grey.shade100 : logoColor.withOpacity(0.07),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isEmpty ? Colors.grey.shade300 : boxColor,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: isEmpty ? Colors.grey : logoColor,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.montserrat(
                    color: isEmpty ? Colors.grey.shade500 : darkGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  displayValue,
                  style: GoogleFonts.montserrat(
                    color: isEmpty ? Colors.grey : darkGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _handleLogout,
        style: ElevatedButton.styleFrom(
          backgroundColor: darkGreen,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.montserrat(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        child: Text(AppLocalizations.of(context)!.logout),
      ),
    );
  }

  Widget _buildUnauthenticatedPrompt() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person_outline, color: Colors.white, size: 80),
            const SizedBox(height: 20),
            Text(
              'Para ver tu perfil, inicia sesión o regístrate',
              style: GoogleFonts.montserrat(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Iniciar sesión'),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const RegisterScreen()),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(color: Colors.white.withOpacity(0.6)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Registrarse'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
