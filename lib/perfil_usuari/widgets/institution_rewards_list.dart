import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';
import '../../features/rewards/domain/entities/reward.dart';
import '../../features/rewards/presentation/pages/reward_detail_page.dart';
import '../../core/di/injection_container.dart' as di;
import '../../features/ecopoints/presentation/bloc/ecopoints_bloc.dart';
import '../../features/ecopoints/presentation/bloc/ecopoints_event.dart';

class InstitutionRewardsList extends StatelessWidget {
  final List<Reward> rewards;

  const InstitutionRewardsList({super.key, required this.rewards});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (rewards.isEmpty) {
      return Text(l10n.noRewardsAvailable);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...rewards.map((reward) {
          return GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => BlocProvider<EcoPointsBloc>(
                    create: (_) => di.sl<EcoPointsBloc>()..add(LoadCurrentPoints()),
                    child: RewardDetailPage(reward: reward),
                  ),
                ),
              );
            },
            child: Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: reward.imageUrls.isNotEmpty
                      ? Image.network(
                          reward.imageUrls.first,
                          width: 70,
                          height: 70,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 70,
                            height: 70,
                            color: Colors.grey[300],
                            child: const Icon(Icons.image),
                          ),
                        )
                      : Container(
                          width: 70,
                          height: 70,
                          color: Colors.grey[300],
                          child: const Icon(Icons.image),
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reward.name,
                        style: GoogleFonts.montserrat(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "${reward.ecoPoints} pts",
                        style: GoogleFonts.montserrat(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF4E8138),
                        ),
                      ),
                    ],
                  ),
                ),
                reward.available
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : const Icon(Icons.remove_circle, color: Colors.red),
              ],
            ),
            ),
          );
        }).toList(),
      ],
    );
  }
}
