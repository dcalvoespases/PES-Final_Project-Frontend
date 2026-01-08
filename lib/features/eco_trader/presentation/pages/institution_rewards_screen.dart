import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../nav_bar.dart';
import '../../../rewards/domain/entities/reward.dart';
import '../../../rewards/presentation/bloc/rewards_bloc.dart';
import '../../../rewards/presentation/bloc/rewards_event.dart';
import '../../../rewards/presentation/bloc/rewards_state.dart';
import '../../../rewards/presentation/pages/reward_detail_page.dart';
import '../../../rewards/presentation/widgets/reward_grid_widget.dart';
import 'reward_create_screen.dart';
import '../../../ecopoints/presentation/bloc/ecopoints_bloc.dart';
import '../../../ecopoints/presentation/bloc/ecopoints_event.dart';
import '../../../../core/di/injection_container.dart' as di;

class InstitutionRewardsScreen extends StatefulWidget {
  const InstitutionRewardsScreen({super.key});

  @override
  State<InstitutionRewardsScreen> createState() =>
      _InstitutionRewardsScreenState();
}

class _InstitutionRewardsScreenState extends State<InstitutionRewardsScreen> {
  @override
  void initState() {
    super.initState();
    // Cargar rewards al iniciar
    Future.microtask(
      () => context.read<RewardsBloc>().add(const GetRewardsEvent()),
    );
  }

  Future<void> _navigateToCreate() async {
    final result = await Navigator.of(context).push<dynamic>(
      MaterialPageRoute(builder: (_) => const RewardCreateScreen()),
    );

    // Si se creó un reward, recargar la lista
    if (result != null && mounted) {
      context.read<RewardsBloc>().add(const GetRewardsEvent());
    }
  }

  Future<void> _navigateToDetail(Reward reward, bool isRedeemed) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<RewardsBloc>()),
            BlocProvider<EcoPointsBloc>(
              create: (_) => di.sl<EcoPointsBloc>()..add(LoadCurrentPoints()),
            ),
          ],
          child: RewardDetailPage(reward: reward, isRedeemed: isRedeemed),
        ),
      ),
    );

    // Si se editó o eliminó un reward, recargar la lista
    if (result == true && mounted) {
      context.read<RewardsBloc>().add(const GetRewardsEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.rewards,
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.4,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () =>
                context.read<RewardsBloc>().add(const GetRewardsEvent()),
            icon: const Icon(Icons.refresh),
            tooltip: AppLocalizations.of(context)!.recharge,
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<RewardsBloc, RewardsState>(
          builder: (context, state) {
            if (state is RewardsLoading) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF4E8138)),
              );
            }

            if (state is RewardsError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 48,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        state.message,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.montserrat(),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => context.read<RewardsBloc>().add(
                          const GetRewardsEvent(),
                        ),
                        icon: const Icon(Icons.refresh),
                        label: Text(AppLocalizations.of(context)!.recharge),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4E8138),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (state is RewardsLoaded) {
              if (state.rewards.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.card_giftcard_outlined,
                          size: 80,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 24),
                        Text(
                          AppLocalizations.of(context)!.noRewardsAvailable,
                          style: GoogleFonts.montserrat(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[700],
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          AppLocalizations.of(
                            context,
                          )!.createYourFirstRewardPrompt,
                          style: GoogleFonts.montserrat(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),
                        ElevatedButton.icon(
                          onPressed: _navigateToCreate,
                          icon: const Icon(Icons.add),
                          label: Text(
                            AppLocalizations.of(context)!.createReward,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4CAF50),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    Expanded(
                      child: RewardGridWidget(
                        rewards: state.rewards,
                        boughtRewardIds: state.boughtRewardIds,
                        onRewardTap: _navigateToDetail,
                      ),
                    ),
                  ],
                ),
              );
            }

            return const Center(child: SizedBox.shrink());
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToCreate,
        icon: const Icon(Icons.add),
        label: Text(AppLocalizations.of(context)!.createReward),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
      ),
      bottomNavigationBar: const NavBar(currentScreen: 'trader'),
    );
  }
}
