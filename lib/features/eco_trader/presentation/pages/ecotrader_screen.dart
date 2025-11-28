/// =============================================================================
/// PRESENTATION LAYER: Screen
/// =============================================================================
/// Pantalla de EcoTrader - Lista de usuarios traders
/// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../nav_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../bloc/traders_bloc.dart';
import '../bloc/traders_event.dart';
import '../bloc/traders_state.dart';
// dart:math removed (not needed)

import '../../domain/entities/trader_user.dart';
import '../../data/models/trader_user_model.dart';
import '../../domain/entities/product.dart';
import '../../data/posts_service.dart';
import 'product_detail_screen.dart';
import 'product_create_screen.dart';
import '../../../../session_manager.dart';
import '../../../authentication/presentation/pages/login_page.dart';

class EcoTraderScreen extends StatefulWidget {
  const EcoTraderScreen({super.key});

  @override
  State<EcoTraderScreen> createState() => _EcoTraderScreenState();
}

class _EcoTraderScreenState extends State<EcoTraderScreen> {
  late Future<List<Product>> _postsFuture;

  @override
  void initState() {
    super.initState();
    _postsFuture = PostsService().fetchPosts();
  }

  void _reloadPosts() {
    setState(() {
      _postsFuture = PostsService().fetchPosts();
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFF38A83F);

    return BlocProvider(
      create: (_) => di.sl<TradersBloc>()..add(const LoadTraders()),
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: backgroundColor,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: Center(
            child: Text(
              AppLocalizations.of(context)!.ecotraderTitle,
              style: GoogleFonts.montserrat(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.search, color: Colors.white),
              onPressed: () => _showSearchDialog(context),
            ),
          ],
        ),
        body: BlocBuilder<TradersBloc, TradersState>(
          builder: (context, state) {
            if (state is TradersLoading) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              );
            } 
            
            else if (state is TradersError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.white,
                        size: 64,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        state.message,
                        style: GoogleFonts.montserrat(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () {
                          context.read<TradersBloc>().add(const LoadTraders());
                        },
                        icon: const Icon(Icons.refresh),
                        label: Text(AppLocalizations.of(context)!.retry),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: backgroundColor,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            } 
            
            else if (state is TradersLoaded) {
              // Cargar posts reales desde backend y mostrarlos
              // Nota: aunque no haya traders cargados, mostramos las publicaciones
              // (los traders se usan solo para mostrar info del autor si existe).

              return Column(
                children: [
                  if (state.isSearchResult)
                    Container(
                      width: double.infinity,
                      color: Colors.white.withOpacity(0.2),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          Text(
                            '${state.traders.length} usuario(s) encontrado(s)',
                            style: GoogleFonts.montserrat(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () {
                              context.read<TradersBloc>().add(const ClearSearch());
                            },
                            child: Text(
                              AppLocalizations.of(context)!.clear,
                              style: GoogleFonts.montserrat(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () async {
                        context.read<TradersBloc>().add(const LoadTraders());
                        _reloadPosts();
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: FutureBuilder<List<Product>>(
                          future: _postsFuture,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white)));
                            }

                            if (snapshot.hasError) {
                              return Center(
                                child: Text('Error cargando publicaciones: ${snapshot.error}', style: GoogleFonts.montserrat(color: Colors.white)),
                              );
                            }

                            final posts = snapshot.data ?? [];

                            if (posts.isEmpty) {
                              return Center(
                                child: Text(AppLocalizations.of(context)!.noProductsAvailable, style: GoogleFonts.montserrat(color: Colors.white)),
                              );
                            }

                            return GridView.builder(
                              itemCount: posts.length,
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.75,
                              ),
                              itemBuilder: (context, index) {
                                final product = posts[index];
                                final trader = state.traders.firstWhere(
                                  (t) => t.id == product.traderId,
                                  orElse: () => TraderUserModel(
                                    id: product.traderId,
                                    name: 'Usuario',
                                    town: '',
                                    avatarUrl: product.imageUrl,
                                  ),
                                );

                                return _ProductCard(trader: trader, product: product);
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }

            return const SizedBox.shrink();
          },
        ),
        bottomNavigationBar: const NavBar(currentScreen: 'trader'),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            if (!SessionManager.isLoggedIn) {
              // Mostrar diálogo para pedir login
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(AppLocalizations.of(context)!.loginRequired),
                  content: Text(AppLocalizations.of(context)!.loginToCreateProduct),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: Text(AppLocalizations.of(context)!.cancel),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen()));
                      },
                      child: Text(AppLocalizations.of(context)!.login),
                    ),
                  ],
                ),
              );
              return;
            }

            final result = await Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => const ProductCreateScreen(),
            ));

            if (result is Product) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('${AppLocalizations.of(context)!.productCreated}: ${result.title}'),
              ));
              // Recargar publicaciones al volver de crear
              _reloadPosts();
            }
          },
          tooltip: AppLocalizations.of(context)!.createProd,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  void _showSearchDialog(BuildContext context) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.searchUsers),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: AppLocalizations.of(context)!.nameOrCity,
            border: const OutlineInputBorder(),
            prefixIcon: Icon(Icons.search),
          ),
          autofocus: true,
          textInputAction: TextInputAction.search,
          onSubmitted: (value) {
            if (value.isNotEmpty) {
              context.read<TradersBloc>().add(SearchTraders(value));
              Navigator.pop(dialogContext);
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                context.read<TradersBloc>().add(
                      SearchTraders(controller.text.trim()),
                    );
                Navigator.pop(dialogContext);
              }
            },
            child: Text(AppLocalizations.of(context)!.searchHint),
          ),
        ],
      ),
    );
  }
}



class _ProductCard extends StatelessWidget {
  final TraderUser trader;
  final Product product;

  const _ProductCard({required this.trader, required this.product});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => ProductDetailScreen(product: product, trader: trader),
          ));
        },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  child: Image.network(
                    product.imageUrl,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey[300],
                      child: const Center(child: Icon(Icons.image_not_supported)),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      style: GoogleFonts.montserrat(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      trader.name,
                      style: GoogleFonts.montserrat(color: Colors.white70, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
