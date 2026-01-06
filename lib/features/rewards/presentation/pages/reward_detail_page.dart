import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../l10n/app_localizations_ca.dart';
import '../../../../l10n/app_localizations_en.dart';
import '../../../../l10n/app_localizations_es.dart';
import '../../../../locale_controller.dart';
import '../../../../session_manager.dart';
import '../../../../perfil_usuari/screen/institution_profile_screen.dart';
import '../../../eco_trader/presentation/pages/reward_edit_screen.dart';
import '../../domain/entities/reward.dart';
import '../bloc/rewards_bloc.dart';
import '../bloc/rewards_event.dart';
import '../bloc/rewards_state.dart';
import '../widgets/reward_availability_toggle_widget.dart';

class RewardDetailPage extends StatefulWidget {
  final Reward reward;

  const RewardDetailPage({required this.reward, super.key});

  @override
  State<RewardDetailPage> createState() => _RewardDetailPageState();
}

class _RewardDetailPageState extends State<RewardDetailPage> {
  late PageController _pageController;
  late AppLocalizations _l10n;
  bool _isAuthor = false;
  String? _currentUserId;
  late bool _isAvailable;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _updateLocalizations();
    _checkIfAuthor();
    _isAvailable = widget.reward.available;
  }

  Future<void> _checkIfAuthor() async {
    try {
      // Obtener el UID directamente desde Firebase Auth
      final firebaseUser = FirebaseAuth.instance.currentUser;
      final userId = firebaseUser?.uid;
      
      debugPrint('🔍 Firebase UID: $userId');
      debugPrint('🔍 institutionId del reward: ${widget.reward.institutionId}');
      
      setState(() {
        _currentUserId = userId;
        // Verificar si el usuario actual es la institución que creó este reward
        _isAuthor = widget.reward.institutionId != null &&
            userId != null &&
            _currentUserId == widget.reward.institutionId;
        debugPrint('✅ Usuario actual: $_currentUserId');
        debugPrint('✅ Autor del reward: ${widget.reward.institutionId}');
        debugPrint('✅ Es autor: $_isAuthor');
        debugPrint('✅ Comparación: "$_currentUserId" == "${widget.reward.institutionId}"');
      });
    } catch (e) {
      debugPrint('❌ Error verificando autor: $e');
    }
  }

  void _updateLocalizations() {
    final locale = LocaleController.currentLocale;
    _l10n = _getLocalizationsForLocale(locale);
  }

  AppLocalizations _getLocalizationsForLocale(Locale locale) {
    final languageCode = locale.languageCode;
    switch (languageCode) {
      case 'es':
        return AppLocalizationsEs('es');
      case 'ca':
        return AppLocalizationsCa('ca');
      case 'en':
        return AppLocalizationsEn('en');
      default:
        return AppLocalizationsEs('es');
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _deleteReward() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_l10n.confirmDelete),
        content: Text(_l10n.confirmDeleteRewardMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(_l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(_l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      context.read<RewardsBloc>().add(DeleteRewardEvent(widget.reward.id));
    }
  }

  Future<void> _editReward() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<RewardsBloc>(),
          child: RewardEditScreen(reward: widget.reward),
        ),
      ),
    );

    if (result == true && mounted) {
      Navigator.pop(context, true); // Retornar a la pantalla anterior
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RewardsBloc, RewardsState>(
      listener: (context, state) {
        if (state is RewardDeleted) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(_l10n.rewardDeleted)),
          );
        } else if (state is RewardAvailabilityUpdated &&
            state.reward.id == widget.reward.id) {
          // Actualizar el estado local cuando cambie la disponibilidad
          setState(() {
            _isAvailable = state.reward.available;
          });
        } else if (state is RewardsError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: ValueListenableBuilder<Locale>(
        valueListenable: LocaleController.localeNotifier,
        builder: (context, locale, _) {
          debugPrint(
            '🌍 RewardDetailPage - Reconstruyendo con idioma: ${locale.languageCode}',
          );
          _updateLocalizations();

          return Scaffold(
            backgroundColor: Colors.white,
            body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.arrow_back,
                            color: Colors.grey[800],
                            size: 24,
                          ),
                        ),
                      ),
                      const Spacer(),
                      // Botones de editar y eliminar (solo para instituciones autoras)
                      if (_isAuthor) ...[
                        GestureDetector(
                          onTap: _editReward,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.blue[50],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.edit,
                              color: Colors.blue[700],
                              size: 24,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _deleteReward,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.red[50],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.delete,
                              color: Colors.red[700],
                              size: 24,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (widget.reward.imageUrls.isNotEmpty)
                          Column(
                            children: [
                              Container(
                                height: 300,
                                color: Colors.grey[100],
                                child: PageView.builder(
                                  controller: _pageController,
                                  itemCount: widget.reward.imageUrls.length,
                                  itemBuilder: (context, index) {
                                    final url = widget.reward.imageUrls[index];
                                    if (url.startsWith('assets/') ||
                                        url.contains('via.placeholder.com')) {
                                      return Image.asset(
                                        'assets/images/ecomap_logo.png',
                                        fit: BoxFit.cover,
                                      );
                                    }
                                    return Image.network(
                                      url,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Center(
                                        child: Icon(
                                          Icons.image_not_supported,
                                          color: Colors.grey[400],
                                          size: 60,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              if (widget.reward.imageUrls.length > 1)
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: SmoothPageIndicator(
                                    controller: _pageController,
                                    count: widget.reward.imageUrls.length,
                                    effect: const ExpandingDotsEffect(
                                      activeDotColor: Color(0xFF38A83F),
                                      dotColor: Color(0xFFD0D0D0),
                                      dotHeight: 8,
                                      dotWidth: 8,
                                      spacing: 8,
                                    ),
                                  ),
                                ),
                            ],
                          )
                        else
                          Container(
                            height: 240,
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.image_not_supported,
                                  color: Colors.grey[400],
                                  size: 56,
                                ),
                              ],
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.reward.name,
                                style: GoogleFonts.montserrat(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey[800],
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          (_isAvailable
                                                  ? const Color(0xFF38A83F)
                                                  : Colors.red)
                                              .withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          _isAvailable
                                              ? Icons.check_circle
                                              : Icons.cancel,
                                          size: 16,
                                          color: _isAvailable
                                              ? const Color(0xFF38A83F)
                                              : Colors.red,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          _isAvailable
                                              ? _l10n.available
                                              : _l10n.notAvailable,
                                          style: GoogleFonts.montserrat(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: _isAvailable
                                                ? const Color(0xFF38A83F)
                                                : Colors.red,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  if (widget.reward.institutionName != null &&
                                      widget.reward.institutionId != null)
                                    GestureDetector(
                                      onTap: () {
                                        // Navegar al perfil de la institución
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => InstitutionProfileScreen(
                                              institutionId:
                                                  widget.reward.institutionId!,
                                            ),
                                          ),
                                        );
                                      },
                                      child: Text(
                                        widget.reward.institutionName!,
                                        style: GoogleFonts.montserrat(
                                          fontSize: 13,
                                          color: Colors.blue,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    )
                                  else if (widget.reward.institutionName != null)
                                    Text(
                                      widget.reward.institutionName!,
                                      style: GoogleFonts.montserrat(
                                        fontSize: 13,
                                        color: Colors.grey[700],
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  if (widget.reward.category != null) ...[
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(
                                          0xFF38A83F,
                                        ).withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        widget.reward.category!,
                                        style: GoogleFonts.montserrat(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF38A83F),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                  ],
                                  if (widget.reward.rating != null)
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.star,
                                          size: 18,
                                          color: Colors.amber,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          '${widget.reward.rating}',
                                          style: GoogleFonts.montserrat(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: Colors.grey[700],
                                          ),
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Text(
                                _l10n.rewardDetails,
                                style: GoogleFonts.montserrat(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey[800],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                widget.reward.content ??
                                    widget.reward.description,
                                style: GoogleFonts.montserrat(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                  height: 1.6,
                                ),
                              ),
                              if (widget.reward.content != null &&
                                  widget.reward.description.isNotEmpty &&
                                  widget.reward.content !=
                                      widget.reward.description)
                                Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: Text(
                                    widget.reward.description,
                                    style: GoogleFonts.montserrat(
                                      fontSize: 13,
                                      color: Colors.grey[600],
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 30),
                              // Widget para cambiar disponibilidad (solo para autores)
                              if (_isAuthor)
                                RewardAvailabilityToggleWidget(
                                  rewardId: widget.reward.id,
                                  currentAvailability: _isAvailable,
                                  onSuccess: () {
                                    // El widget ya maneja la actualización interna
                                    // Solo mostramos un mensaje de confirmación
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Estado actualizado',
                                          style: GoogleFonts.montserrat(),
                                        ),
                                        backgroundColor: const Color(0xFF38A83F),
                                        duration: const Duration(seconds: 1),
                                      ),
                                    );
                                  },
                                  onError: (error) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(error),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  },
                                ),
                              const SizedBox(height: 30),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF38A83F,
                                  ).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(
                                      0xFF38A83F,
                                    ).withOpacity(0.3),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      _l10n.priceInEcopoints,
                                      style: GoogleFonts.montserrat(
                                        fontSize: 14,
                                        color: Colors.grey[700],
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.eco,
                                          size: 32,
                                          color: Color(0xFF38A83F),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${widget.reward.ecoPoints}',
                                          style: GoogleFonts.montserrat(
                                            fontSize: 32,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFF38A83F),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 30),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _isAvailable
                                      ? () {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                _l10n.redeemComingSoon,
                                                style: GoogleFonts.montserrat(),
                                              ),
                                              backgroundColor: const Color(
                                                0xFF38A83F,
                                              ),
                                            ),
                                          );
                                        }
                                      : null,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _isAvailable
                                        ? const Color(0xFF38A83F)
                                        : Colors.grey[400],
                                    disabledBackgroundColor: Colors.grey[400],
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: Text(
                                    _l10n.redeemButton,
                                    style: GoogleFonts.montserrat(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: _isAvailable
                                          ? Colors.white
                                          : Colors.grey[600],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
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
}
