import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';
import 'package:peskaos_front/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:peskaos_front/features/authentication/presentation/bloc/auth_state.dart';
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
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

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
                    final filteredRewards = q.isEmpty
                        ? state.rewards
                        : state.rewards.where((reward) {
                            final owner = reward.institutionName ?? '';
                            final ownerMatch = owner.toLowerCase().contains(q);
                            final titleMatch = reward.name.toLowerCase().contains(q);
                            return ownerMatch || titleMatch;
                          }).toList();

                    return RewardGridWidget(
                      rewards: filteredRewards,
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
                    return const SizedBox.shrink();
                  }
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is Authenticated && state.user.role == 'institution') {
            return FloatingActionButton.extended(
              onPressed: () {
                // TODO: Navegar a la página de creación de recompensa
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(
                          '${AppLocalizations.of(context)!.createReward} (${AppLocalizations.of(context)!.comingSoon})')),
                );
              },
              backgroundColor: const Color(0xFF4E8138),
              icon: const Icon(Icons.add, color: Colors.white),
              label: Text(
                AppLocalizations.of(context)!.createReward,
                style: GoogleFonts.montserrat(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
