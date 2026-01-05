import 'package:flutter/material.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';
import '../../domain/entities/reward.dart';
import 'reward_card_widget.dart';

class RewardGridWidget extends StatelessWidget {
  final List<Reward> rewards;
  final Function(Reward) onRewardTap;

  const RewardGridWidget({required this.rewards, required this.onRewardTap, super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (rewards.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.card_giftcard,
              size: 60,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.noRewardsAvailable,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: rewards.length,
      itemBuilder: (context, index) {
        final reward = rewards[index];
        return RewardCardWidget(
          reward: reward,
          onTap: () => onRewardTap(reward),
        );
      },
    );
  }
}
