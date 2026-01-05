import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:peskaos_front/l10n/app_localizations.dart';
import 'package:peskaos_front/core/network/api_config.dart';

import '../controllers/user_controller.dart';
import '../controllers/institution_rewards_controller.dart';
import '../widgets/user_header_info.dart';
import '../widgets/institution_rewards_list.dart';
import '../services/user_service.dart';
import '../services/institution_rewards_service.dart';
import 'report_user_screen.dart';
import 'block_user_screen.dart';

class InstitutionProfileScreen extends StatefulWidget {
  final String institutionId;

  const InstitutionProfileScreen({super.key, required this.institutionId});

  @override
  State<InstitutionProfileScreen> createState() => _InstitutionProfileScreenState();
}

class _InstitutionProfileScreenState extends State<InstitutionProfileScreen> {
  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color primaryColor = Color(0xFF4E8138);
  
  late UserController _userController;
  late InstitutionRewardsController _rewardsController;

  @override
  void initState() {
    super.initState();
    
    // Inicializar controladores
    _userController = UserController(UserService(ApiConfig.baseUrl));
    _rewardsController = InstitutionRewardsController(
      InstitutionRewardsService(ApiConfig.baseUrl),
    );

    // Cargar datos
    _userController.loadUser(widget.institutionId);
    _rewardsController.loadInstitutionRewards(widget.institutionId);
  }

  @override
  void dispose() {
    _userController.dispose();
    _rewardsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ChangeNotifierProvider<UserController>.value(
      value: _userController,
      child: ChangeNotifierProvider<InstitutionRewardsController>.value(
        value: _rewardsController,
        child: Scaffold(
          backgroundColor: backgroundColor,
          appBar: AppBar(
            backgroundColor: backgroundColor,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: primaryColor, size: 30),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              l10n.userProfileTitle,
              style: GoogleFonts.montserrat(
                color: primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Consumer2<UserController, InstitutionRewardsController>(
                builder: (context, userCtrl, rewardsCtrl, _) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header institución
                      if (userCtrl.isLoading)
                        const Center(child: CircularProgressIndicator())
                      else if (userCtrl.error != null)
                        Text(
                          '${l10n.errorLabel}: ${userCtrl.error}',
                          style: const TextStyle(color: Colors.red),
                        )
                      else if (userCtrl.user != null)
                        UserHeaderInfo(user: userCtrl.user!),

                      const SizedBox(height: 25),

                      // Botones denunciar / bloquear
                      if (userCtrl.user != null) ...[
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ReportUserScreen(
                                        userId: userCtrl.user!.uid,
                                      ),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                ),
                                child: Text(l10n.reportUserButton),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => BlockUserScreen(
                                        userId: userCtrl.user!.uid,
                                      ),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                ),
                                child: Text(l10n.blockUserButton),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 30),
                      ],

                      // === Sección de rewards ===
                      Text(
                        l10n.activeProductsSectionTitle,
                        style: GoogleFonts.montserrat(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      const SizedBox(height: 14),

                      if (rewardsCtrl.isLoading)
                        const Center(child: CircularProgressIndicator())
                      else if (rewardsCtrl.error != null)
                        Text(
                          '${l10n.errorLabel}: ${rewardsCtrl.error}',
                          style: const TextStyle(color: Colors.red),
                        )
                      else
                        InstitutionRewardsList(rewards: rewardsCtrl.rewards),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
