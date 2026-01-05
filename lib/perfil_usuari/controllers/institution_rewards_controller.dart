import 'package:flutter/material.dart';
import '../entities/reward_preview.dart';
import '../services/institution_rewards_service.dart';

class InstitutionRewardsController extends ChangeNotifier {
  final InstitutionRewardsService rewardsService;

  InstitutionRewardsController(this.rewardsService);

  List<RewardPreview> rewards = [];
  bool isLoading = false;
  String? error;

  /// Carga los rewards publicados por una institución
  Future<void> loadInstitutionRewards(String institutionId) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final fetchedRewards = await rewardsService.getInstitutionRewards(institutionId);

      // Convertimos a RewardPreview para mostrar en la pantalla
      rewards = fetchedRewards
          .map((r) => RewardPreview(
                id: r.id,
                title: r.name,
                imageUrl: r.imageUrls.isNotEmpty ? r.imageUrls.first : null,
                price: r.ecoPoints.toDouble(),
                isAvailable: r.available,
              ))
          .toList();
    } catch (e) {
      error = e.toString();
      rewards = [];
    }

    isLoading = false;
    notifyListeners();
  }
}
