import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../l10n/app_localizations.dart';
import '../bloc/rewards_bloc.dart';
import '../bloc/rewards_event.dart';
import '../bloc/rewards_state.dart';
import '../widgets/reward_grid_widget.dart';
import 'reward_detail_page.dart';

class RewardsListPage extends StatefulWidget {
  const RewardsListPage({super.key});

  @override
  State<RewardsListPage> createState() => _RewardsListPageState();
}

class _RewardsListPageState extends State<RewardsListPage> {
  @override
  void initState() {
    super.initState();
    // 🎯 Cargar recompensas cuando se abre la página
    // Use a post-frame callback and guard against closed bloc instances
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        final bloc = context.read<RewardsBloc>();
        if (!bloc.isClosed) {
          bloc.add(const GetRewardsEvent());
        }
      } catch (_) {
        // If no bloc is provided or it's already closed, skip adding event.
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color pageBackground = Color(0xFFF5F5F5);
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: pageBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF4E8138)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: Text(
          AppLocalizations.of(context)!.rewards,
          style: GoogleFonts.montserrat(
            color: Colors.black87,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Subtitle / intro under app bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Redeem your EcoPoints for amazing rewards',
                  style: GoogleFonts.montserrat(
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ),
              ),
            ),

            // Grid de recompensas
            Expanded(
              child: BlocBuilder<RewardsBloc, RewardsState>(
                builder: (context, state) {
                  if (state is RewardsLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF4E8138),
                      ),
                    );
                  } else if (state is RewardsLoaded) {
                    return RewardGridWidget(
                      rewards: state.rewards,
                      onRewardTap: (reward) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                RewardDetailPage(reward: reward),
                          ),
                        );
                      },
                    );
                  } else if (state is RewardsError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 60,
                            color: Colors.red[300],
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Error loading rewards',
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            state.message,
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              context
                                  .read<RewardsBloc>()
                                  .add(const GetRewardsEvent());
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4E8138),
                            ),
                            child: Text(
                              'Retry',
                              style: GoogleFonts.montserrat(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  } else {
                    return const SizedBox.shrink();
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
