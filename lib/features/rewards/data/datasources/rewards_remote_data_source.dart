import '../models/reward_model.dart';

abstract class RewardsRemoteDataSource {
  Future<List<RewardModel>> getRewards();
  Future<RewardModel> getRewardDetail(String rewardId);
}

class RewardsRemoteDataSourceImpl implements RewardsRemoteDataSource {
  @override
  Future<List<RewardModel>> getRewards() async {
    // 🆕 HARDCODEADO por ahora - descuento de museo
    return [
      RewardModel(
        id: '1',
        name: 'Museum Discount - 20%',
        description: 'Get 20% discount at the Metropolitan Museum of Art with your EcoPoints',
        ecoPoints: 500,
        imageUrls: [
          'https://images.unsplash.com/photo-1578471389394-f3f799e21d1e?w=400',
        ],
        category: 'Museum',
        rating: 4.5,
      ),
    ];
  }

  @override
  Future<RewardModel> getRewardDetail(String rewardId) async {
    // 🆕 Por ahora solo tenemos una recompensa hardcodeada
    final rewards = await getRewards();
    return rewards.firstWhere((r) => r.id == rewardId);
  }
}
