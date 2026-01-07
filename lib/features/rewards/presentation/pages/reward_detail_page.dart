import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:peskaos_front/core/di/injection_container.dart' as di;
import 'package:peskaos_front/features/ecopoints/presentation/bloc/ecopoints_bloc.dart';
import 'package:peskaos_front/features/ecopoints/presentation/bloc/ecopoints_event.dart';
import 'package:peskaos_front/features/ecopoints/presentation/bloc/ecopoints_state.dart';
import 'package:peskaos_front/features/ecopoints/presentation/pages/transaction_history_screen.dart';
import 'package:peskaos_front/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:peskaos_front/features/profile/presentation/bloc/profile_event.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/reward.dart';
import '../bloc/rewards_bloc.dart';
import '../bloc/rewards_event.dart';
import '../bloc/rewards_state.dart';
import '../widgets/reward_availability_toggle_widget.dart';

class RewardDetailPage extends StatefulWidget {
  final Reward reward;
  final bool isRedeemed;

  const RewardDetailPage({required this.reward, this.isRedeemed = false, super.key});

  @override
  State<RewardDetailPage> createState() => _RewardDetailPageState();
}

class _RewardDetailPageState extends State<RewardDetailPage> {
  late PageController _pageController;
  bool _isAuthor = false;
  String? _currentUserId;
  late bool _isAvailable;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _isRedeemedLocally = widget.isRedeemed;
    _checkIfAuthor();
    _isAvailable = widget.reward.available;
  }

  Future<void> _checkIfAuthor() async {
    try {
      final firebaseUser = FirebaseAuth.instance.currentUser;
      final userId = firebaseUser?.uid;
      
      setState(() {
        _currentUserId = userId;
        _isAuthor = widget.reward.institutionId != null &&
            userId != null &&
            _currentUserId == widget.reward.institutionId;
      });
    } catch (e) {
      debugPrint('❌ Error verificando autor: $e');
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _showRedeemConfirmation(BuildContext context, int userPoints) {
    final bool canAfford = userPoints >= widget.reward.ecoPoints;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalContext) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                AppLocalizations.of(context)!.confirmRedeem,
                style: GoogleFonts.montserrat(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              _buildInfoRow(AppLocalizations.of(context)!.redeemReward, widget.reward.name),
              const SizedBox(height: 12),
              _buildInfoRow(AppLocalizations.of(context)!.cost, '${widget.reward.ecoPoints} EcoPoints',
                  isHighlight: true),
              const SizedBox(height: 12),
              _buildInfoRow(AppLocalizations.of(context)!.yourPointsLabel, '$userPoints EcoPoints'),
              const Divider(height: 40),
              if (!canAfford)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    AppLocalizations.of(context)!.notEnoughPoints,
                    style: GoogleFonts.montserrat(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: canAfford
                      ? () {
                          Navigator.pop(modalContext);
                          context
                              .read<RewardsBloc>()
                              .add(BuyRewardEvent(widget.reward.id));
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4E8138),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    disabledBackgroundColor: Colors.grey[300],
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.confirm,
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(modalContext),
                child: Text(
                  AppLocalizations.of(context)!.cancel,
                  style: GoogleFonts.montserrat(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isHighlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.montserrat(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: GoogleFonts.montserrat(
            fontSize: 16,
            fontWeight: isHighlight ? FontWeight.bold : FontWeight.w600,
            color: isHighlight ? const Color(0xFF4E8138) : Colors.black87,
          ),
        ),
      ],
    );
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

            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (dialogContext) => AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 10),
                    const Icon(
                      Icons.check_circle_outline,
                      color: Color(0xFF4E8138),
                      size: 80,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      AppLocalizations.of(context)!.redeemSuccess,
                      style: GoogleFonts.montserrat(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF4E8138),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      AppLocalizations.of(context)!.redeemSuccessMessage(widget.reward.name),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(dialogContext).pop();
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                create: (_) => di.sl<EcoPointsBloc>(),
                                child: const TransactionHistoryScreen(),
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4E8138),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          AppLocalizations.of(context)!.viewMyHistory,
                          style: GoogleFonts.montserrat(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          } else if (state is RewardDeleted) {
            Navigator.pop(context, true);
          } else if (state is RewardsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Color(0xFF4E8138)),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              widget.reward.name,
              style: GoogleFonts.montserrat(
                color: Colors.black87,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                   // Carrusel de imágenes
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
                                if (url.startsWith('assets/')) {
                                  return Image.asset(url, fit: BoxFit.cover);
                                }
                                return Image.network(
                                  url,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Center(
                                    child: Icon(Icons.image_not_supported, size: 60),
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
                                  activeDotColor: Color(0xFF4E8138),
                                  dotHeight: 8,
                                  dotWidth: 8,
                                ),
                              ),
                            ),
                        ],
                      ),
                  const SizedBox(height: 20),
                  Text(
                    widget.reward.name,
                    style: GoogleFonts.montserrat(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Badge de disponibilidad/canjeado
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: (widget.reward.available && !widget.isRedeemed
                                  ? const Color(0xFF4E8138)
                                  : Colors.red)
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: (widget.reward.available && !widget.isRedeemed
                                    ? const Color(0xFF4E8138)
                                    : Colors.red)
                                .withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              (widget.reward.available && !widget.isRedeemed)
                                  ? Icons.check_circle
                                  : Icons.cancel,
                              size: 16,
                              color: (widget.reward.available &&
                                      !widget.isRedeemed
                                  ? const Color(0xFF4E8138)
                                  : Colors.red),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              widget.isRedeemed
                                  ? AppLocalizations.of(context)!
                                      .alreadyRedeemed
                                  : (widget.reward.available
                                      ? AppLocalizations.of(context)!.available
                                      : AppLocalizations.of(context)!
                                          .notAvailable),
                              style: GoogleFonts.montserrat(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: (widget.reward.available &&
                                        !widget.isRedeemed
                                    ? const Color(0xFF4E8138)
                                    : Colors.red),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.reward.description,
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 30),
                  if (_isAuthor)
                    RewardAvailabilityToggleWidget(
                      rewardId: widget.reward.id,
                      currentAvailability: widget.reward.available,
                    ),
                  const SizedBox(height: 30),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4E8138).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF4E8138).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          AppLocalizations.of(context)!.costInEcoPoints,
                          style: GoogleFonts.montserrat(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.eco, size: 32, color: Color(0xFF4E8138)),
                            const SizedBox(width: 8),
                            Text(
                              '${widget.reward.ecoPoints}',
                              style: GoogleFonts.montserrat(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF4E8138),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  BlocBuilder<RewardsBloc, RewardsState>(
                    builder: (context, rewardsState) {
                      final isLoading = rewardsState is RewardsLoading;
                      final isSuccess = rewardsState is RewardBoughtSuccess;
                      bool isRedeemed = widget.isRedeemed || isSuccess || _isRedeemedLocally;
                      String? couponContent;
                      
                      if (rewardsState is RewardsLoaded) {
                        final isBoughtInSet = rewardsState.boughtRewardIds.contains(widget.reward.id) || 
                                             (widget.reward.backendRewardId != null && 
                                              rewardsState.boughtRewardIds.contains(widget.reward.backendRewardId));
                        
                        isRedeemed = isBoughtInSet || _isRedeemedLocally;
                        if (isRedeemed) {
                          // Intentar obtener el contenido del reward comprado
                          try {
                            final boughtReward = rewardsState.boughtRewards.firstWhere(
                              (r) => r.id == widget.reward.id || 
                                     (r.backendRewardId != null && r.backendRewardId == widget.reward.backendRewardId)
                            );
                            couponContent = boughtReward.content;
                          } catch (_) {
                            couponContent = widget.reward.content;
                          }
                        }
                      }

                      return BlocBuilder<EcoPointsBloc, EcoPointsState>(
                        builder: (context, ecoState) {
                          int currentPoints = 0;
                          if (ecoState is EcoPointsLoaded) {
                            currentPoints = ecoState.currentPoints;
                          } else if (ecoState is TransactionHistoryLoaded) {
                            currentPoints = ecoState.currentPoints;
                          }

                          return Column(
                            children: [
                              if (isRedeemed) ...[
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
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
                                ),
                                // 🎟️ Mostrar el cupón/código
                                if (couponContent != null && couponContent.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 24),
                                    child: Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(20),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: const Color(0xFF4E8138).withValues(alpha: 0.5),
                                          width: 2,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFF4E8138).withValues(alpha: 0.1),
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        children: [
                                          Text(
                                            AppLocalizations.of(context)!.redeemReward.toUpperCase(),
                                            style: GoogleFonts.montserrat(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 1.2,
                                              color: const Color(0xFF4E8138),
                                            ),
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
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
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
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
