import 'package:flutter/material.dart';
import '../../features/rewards/domain/entities/reward.dart';
import '../services/institution_rewards_service.dart';

class InstitutionRewardsController extends ChangeNotifier {
  final InstitutionRewardsService rewardsService;

  InstitutionRewardsController(this.rewardsService);

  List<Reward> rewards = [];
  bool isLoading = false;
  String? error;

  /// Carga los rewards publicados por una institución
  Future<void> loadInstitutionRewards(String institutionId) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      rewards = await rewardsService.getInstitutionRewards(institutionId);
    } catch (e) {
      error = e.toString();
      rewards = [];
    }

    isLoading = false;
    notifyListeners();
  }
}
