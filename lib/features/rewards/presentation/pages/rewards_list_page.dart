import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';
import 'package:peskaos_front/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:peskaos_front/features/authentication/presentation/bloc/auth_state.dart';
import 'package:peskaos_front/core/di/injection_container.dart' as di;
import 'package:peskaos_front/features/ecopoints/presentation/bloc/ecopoints_bloc.dart';
import 'package:peskaos_front/features/ecopoints/presentation/bloc/ecopoints_event.dart';
import '../bloc/rewards_bloc.dart';
import '../bloc/rewards_event.dart';
import '../bloc/rewards_state.dart';
import '../widgets/reward_grid_widget.dart';
import 'reward_detail_page.dart';
import 'reward_edit_page.dart';

class RewardsListPage extends StatefulWidget {
  const RewardsListPage({super.key});

  @override
  State<RewardsListPage> createState() => _RewardsListPageState();
}

class _RewardsListPageState extends State<RewardsListPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedStatus = 'all';

  @override
  void initState() {
    super.initState();
    // 🎯 Cargar recompensas cuando se abre la página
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

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applySearch(String query) {
    setState(() {
      _searchQuery = query.trim();
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _applySearch('');
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _filterChip('all', AppLocalizations.of(context)!.allProducts, Icons.apps),
          const SizedBox(width: 8),
          _filterChip('available', AppLocalizations.of(context)!.available, Icons.check_circle_outline),
          const SizedBox(width: 8),
          _filterChip('redeemed', AppLocalizations.of(context)!.redeemedTab, Icons.card_giftcard),
        ],
      ),
    );
  }

  Widget _filterChip(String status, String label, IconData icon) {
    final bool isSelected = _selectedStatus == status;
    const Color accentColor = Color(0xFF4E8138);

    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: isSelected ? Colors.white : Colors.black87),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedStatus = status;
        });
      },
      backgroundColor: Colors.white,
      selectedColor: accentColor,
      checkmarkColor: Colors.white,
      labelStyle: GoogleFonts.montserrat(
        color: isSelected ? Colors.white : Colors.black87,
        fontWeight: FontWeight.w600,
        fontSize: 12,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? accentColor : Colors.grey[300]!,
        ),
      ),
    );
  }

  void _showSearchDialog() {
    final controller = TextEditingController(text: _searchQuery);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.searchUsers),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: AppLocalizations.of(context)!.searchHint,
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.search),
          ),
          autofocus: true,
          textInputAction: TextInputAction.search,
          onSubmitted: (value) {
            _applySearch(value);
            Navigator.pop(dialogContext);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              _applySearch(controller.text);
              Navigator.pop(dialogContext);
            },
            child: Text(AppLocalizations.of(context)!.searchHint),
          ),
        ],
      ),
    );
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
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black87),
            onPressed: _showSearchDialog,
            tooltip: AppLocalizations.of(context)!.searchUsers,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildFilterChips(),
            if (_searchQuery.isNotEmpty)
              Container(
                width: double.infinity,
                color: Colors.grey[100],
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Text(
                      '${AppLocalizations.of(context)!.searchUsers}: "$_searchQuery"',
                      style: GoogleFonts.montserrat(color: Colors.black87, fontSize: 14),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: _clearSearch,
                      child: Text(
                        AppLocalizations.of(context)!.clear,
                        style: GoogleFonts.montserrat(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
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
                    final q = _searchQuery.toLowerCase();
                    
                    // 1. Filtrar por búsqueda
                    var filteredRewards = state.rewards.where((reward) {
                      final owner = reward.institutionName ?? '';
                      final ownerMatch = owner.toLowerCase().contains(q);
                      final titleMatch = reward.name.toLowerCase().contains(q);
                      return ownerMatch || titleMatch;
                    }).toList();

                    // 2. Filtrar por Tab (Estado de canje)
                    if (_selectedStatus == 'available') {
                      // No canjeados
                      filteredRewards = filteredRewards.where(
                        (r) => !state.boughtRewardIds.contains(r.id) && 
                               (r.backendRewardId == null || !state.boughtRewardIds.contains(r.backendRewardId))
                      ).toList();
                    } else if (_selectedStatus == 'redeemed') {
                      // Ya canjeados
                      filteredRewards = filteredRewards.where(
                        (r) => state.boughtRewardIds.contains(r.id) || 
                               (r.backendRewardId != null && state.boughtRewardIds.contains(r.backendRewardId))
                      ).toList();
                    }

                    return RewardGridWidget(
                      rewards: filteredRewards,
                      boughtRewardIds: state.boughtRewardIds,
                      onRewardTap: (reward, isRedeemed) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => BlocProvider<EcoPointsBloc>(
                              create: (_) => di.sl<EcoPointsBloc>()..add(LoadCurrentPoints()),
                              child: RewardDetailPage(reward: reward, isRedeemed: isRedeemed),
                            ),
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
                          Text(
                            AppLocalizations.of(context)!.genericErrorMessage,
                            style: const TextStyle(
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
                              AppLocalizations.of(context)!.retry,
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
                    // Estado inicial o éxito transitorio (RewardBoughtSuccess)
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF4E8138),
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          // Solo mostrar el botón si el usuario es de tipo institución
          final isInstitution = authState is Authenticated &&
              (authState.user.role.toLowerCase() == 'institution' ||
               authState.user.role.toLowerCase() == 'institución');

          if (!isInstitution) {
            return SizedBox.shrink();
          }

          return FloatingActionButton.extended(
            onPressed: () async {
              debugPrint('🆕 Navegando a crear recompensa...');
              final result = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (_) => const RewardEditPage(),
                ),
              );

              if (result == true && mounted) {
                debugPrint('✅ Recompensa creada, recargando lista...');
                context.read<RewardsBloc>().add(const GetRewardsEvent());
              }
            },
            backgroundColor: const Color(0xFF38A83F),
            icon: const Icon(Icons.add),
            label: Text(
              AppLocalizations.of(context)!.createReward,
              style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
            ),
          );
        },
      ),
    );
  }
}
