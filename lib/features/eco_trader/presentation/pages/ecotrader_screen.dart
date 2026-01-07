import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/di/injection_container.dart' as di;
import '../../../../features/rewards/presentation/bloc/rewards_bloc.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../nav_bar.dart';
import '../../../../session_manager.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';
import '../../../authentication/presentation/pages/login_page.dart';
import '../../../rewards/presentation/bloc/rewards_event.dart';
import '../../../rewards/presentation/pages/rewards_list_page.dart';
import '../../data/models/trader_user_model.dart';
import '../../data/posts_service.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/trader_user.dart';
import '../bloc/traders_bloc.dart';
import '../bloc/traders_event.dart';
import '../bloc/traders_state.dart';
import 'institution_rewards_screen.dart';
import 'product_create_screen.dart';
import 'product_detail_screen.dart';
import 'reservations_screen.dart';

class EcoTraderScreen extends StatefulWidget {
  const EcoTraderScreen({super.key});

  @override
  State<EcoTraderScreen> createState() => _EcoTraderScreenState();
}

class _EcoTraderScreenState extends State<EcoTraderScreen> {
  late Future<List<Product>> _postsFuture;
  final Map<String, TraderUser> _fetchedTraders = {};
  String _selectedStatus =
      'all'; // Filtro seleccionado: all, pending, completed, cancelled
  String? _currentSearchUser;
  String? _lastUserRole;

  @override
  void initState() {
    super.initState();
    _postsFuture = Future.value([]);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final authState = context.read<AuthBloc>().state;
    final currentRole = authState is Authenticated ? authState.user.role : null;

    // Si el rol cambió o es la primera carga
    if (currentRole != _lastUserRole) {
      debugPrint('🔄 Rol cambió de $_lastUserRole a $currentRole');
      _lastUserRole = currentRole;

      if (currentRole == 'institution') {
        // Usuario es institución: cargar sus recompensas
        debugPrint('🏢 Cargando datos para institución');
        context.read<RewardsBloc>().add(const GetRewardsEvent());
      } else {
        // Usuario es cliente o no autenticado: cargar productos
        debugPrint('👤 Cargando datos para cliente');
        context.read<TradersBloc>().add(const LoadTraders());
        setState(() {
          debugPrint(
            '🏠 EcoTraderScreen.initState - Cargando posts iniciales...',
          );
          _postsFuture = PostsService().fetchPosts();
        });
      }
    }
  }

  Future<void> _reloadPosts() async {
    final authState = context.read<AuthBloc>().state;
    final isInstitution =
        authState is Authenticated && authState.user.role == 'institution';

    // Las instituciones no necesitan recargar productos
    if (isInstitution) return;

    debugPrint('🔄 EcoTraderScreen._reloadPosts - Recargando publicaciones...');
    setState(() {
      _postsFuture = _currentSearchUser != null
          ? PostsService().fetchPostsByUser(_currentSearchUser!)
          : PostsService().fetchPosts();
    });
    debugPrint(
      '✅ EcoTraderScreen._reloadPosts - setState llamado, _postsFuture actualizado',
    );
  }

  Future<void> _searchByUser(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    debugPrint('🔍 EcoTraderScreen._searchByUser - buscando "$trimmed"');
    setState(() {
      _currentSearchUser = trimmed;
      _selectedStatus = 'all';
      _postsFuture = PostsService().fetchPostsByUser(trimmed);
    });
  }

  void _clearSearch() {
    debugPrint('🧹 EcoTraderScreen._clearSearch - limpiando búsqueda');
    setState(() {
      _currentSearchUser = null;
      _selectedStatus = 'all';
      _postsFuture = PostsService().fetchPosts();
    });
    context.read<TradersBloc>().add(const ClearSearch());
  }

  Future<void> _ensureTraderLoaded(String id) async {
    if (id.isEmpty) return;
    if (_fetchedTraders.containsKey(id)) return;

    try {
      final data = await SessionManager.getUserById(id);
      if (data == null) return;

      String name = '';
      String town = '';

      if (data['name'] != null) {
        name = '${data['name']}';
      } else if (data['displayName'] != null) {
        name = '${data['displayName']}';
      } else if (data['username'] != null) {
        name = '${data['username']}';
      }

      if (data['town'] != null) {
        town = '${data['town']}';
      } else if (data['city'] != null)
        town = '${data['city']}';

      // Extraer avatarUrl de múltiples posibles campos
      String? avatarUrl =
          data['avatar_url']?.toString() ??
          data['avatarUrl']?.toString() ??
          data['picture']?.toString() ??
          data['photoURL']?.toString();

      final trader = TraderUserModel(
        id: id,
        name: name.isNotEmpty ? name : 'Usuario',
        username:
            data['username']?.toString() ?? data['user_name']?.toString() ?? '',
        town: town,
        avatarUrl: avatarUrl,
      );

      if (mounted) {
        setState(() {
          _fetchedTraders[id] = trader;
        });
      }
    } catch (e) {
      debugPrint('Error cargando usuario $id: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color pageBackground = Color(0xFFF5F5F5);
    const Color accentColor = Color(0xFF4E8138);

    final authState = context.watch<AuthBloc>().state;
    final bool isInstitution =
        authState is Authenticated && authState.user.role == 'institution';

    if (isInstitution) {
      return const InstitutionRewardsScreen();
    }

    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: pageBackground,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          AppLocalizations.of(context)!.ecotraderTitle,
          style: GoogleFonts.montserrat(
            color: Colors.black,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () => _showSearchDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.card_giftcard, color: Colors.black),
            tooltip: AppLocalizations.of(context)!.rewards,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: di.sl<RewardsBloc>(),
                    child: const RewardsListPage(),
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.bookmark, color: Colors.black),
            tooltip: AppLocalizations.of(
              context,
            )!.reservations, // Añadir texto en localizations
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ReservationsScreen()),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<TradersBloc, TradersState>(
        builder: (context, state) {
          if (state is TradersLoading) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(accentColor),
              ),
            );
          } else if (state is TradersError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.black,
                      size: 64,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      style: GoogleFonts.montserrat(
                        color: Colors.black,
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
                        backgroundColor: accentColor,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            );
          } else if (state is TradersLoaded) {
            // Cargar posts reales desde backend y mostrarlos
            // Nota: aunque no haya traders cargados, mostramos las publicaciones
            // (los traders se usan solo para mostrar info del autor si existe).

            return Column(
              children: [
                if (_currentSearchUser != null)
                  Container(
                    width: double.infinity,
                    color: Colors.grey[100],
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Text(
                          '${AppLocalizations.of(context)!.searchUsers}: "$_currentSearchUser"',
                          style: GoogleFonts.montserrat(
                            color: Colors.black,
                            fontSize: 14,
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () {
                            _clearSearch();
                          },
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

                // 🔍 Botones de filtro de estado
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterButton(
                          'all',
                          AppLocalizations.of(context)!.allProducts,
                          Icons.grid_3x3,
                        ),
                        const SizedBox(width: 8),
                        _buildFilterButton(
                          'pending',
                          AppLocalizations.of(context)!.tradeStatusPending,
                          Icons.shopping_bag,
                        ),
                        const SizedBox(width: 8),
                        _buildFilterButton(
                          'completed',
                          AppLocalizations.of(context)!.tradeStatusCompleted,
                          Icons.check_circle,
                        ),
                        const SizedBox(width: 8),
                        _buildFilterButton(
                          'cancelled',
                          AppLocalizations.of(context)!.tradeStatusCancelled,
                          Icons.cancel,
                        ),
                      ],
                    ),
                  ),
                ),

                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      context.read<TradersBloc>().add(const LoadTraders());
                      await _reloadPosts();
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: FutureBuilder<List<Product>>(
                        future: _postsFuture,
                        builder: (context, snapshot) {
                          debugPrint(
                            '📊 EcoTraderScreen FutureBuilder - ConnectionState: ${snapshot.connectionState}',
                          );

                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            debugPrint(
                              '⏳ EcoTraderScreen - Cargando publicaciones...',
                            );
                            return const Center(
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  accentColor,
                                ),
                              ),
                            );
                          }

                          if (snapshot.hasError) {
                            debugPrint(
                              '❌ EcoTraderScreen - Error al cargar posts: ${snapshot.error}',
                            );
                            return Center(
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                )!.loginRequiredMessage,
                                style: GoogleFonts.montserrat(
                                  color: Colors.black,
                                ),
                              ),
                            );
                          }

                          final posts = snapshot.data ?? [];
                          debugPrint(
                            '📦 EcoTraderScreen - Posts cargados: ${posts.length} publicaciones',
                          );

                          // Log detallado de cada producto y su estado
                          for (int i = 0; i < posts.length; i++) {
                            debugPrint(
                              '   [${i + 1}] ${posts[i].title} - Status: ${posts[i].status}, ItemState: ${posts[i].itemState}',
                            );
                          }

                          if (posts.isEmpty) {
                            return Center(
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                )!.noProductsAvailable,
                                style: GoogleFonts.montserrat(
                                  color: Colors.black,
                                ),
                              ),
                            );
                          }

                          return GridView.builder(
                            itemCount: posts.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 12,
                                  crossAxisSpacing: 12,
                                  childAspectRatio: 0.75,
                                ),
                            itemBuilder: (context, index) {
                              final product = posts[index];
                              debugPrint(
                                '🏷️ EcoTraderScreen - Renderizando card ${index + 1}/${posts.length}: ${product.title}',
                              );
                              debugPrint(
                                '   📋 ID: ${product.id}, TraderID: ${product.traderId}',
                              );
                              debugPrint(
                                '   📊 Status: ${product.status}, ItemState: ${product.itemState}',
                              );

                              // Intentar obtener el trader desde el estado cargado
                              TraderUser? traderFromState;
                              try {
                                traderFromState = state.traders.firstWhere(
                                  (t) => t.id == product.traderId,
                                );
                                debugPrint(
                                  '   👤 Trader encontrado en estado: ${traderFromState.name}',
                                );
                              } catch (_) {
                                debugPrint(
                                  '   ⚠️ Trader no encontrado en estado para ID: ${product.traderId}',
                                );
                                traderFromState = null;
                              }

                              final cached = _fetchedTraders[product.traderId];

                              if (cached == null &&
                                  traderFromState == null &&
                                  product.traderId.isNotEmpty) {
                                WidgetsBinding.instance.addPostFrameCallback((
                                  _,
                                ) {
                                  _ensureTraderLoaded(product.traderId);
                                });
                              }

                              final TraderUser trader =
                                  traderFromState ??
                                  cached ??
                                  TraderUserModel(
                                    id: product.traderId,
                                    name: product.traderId.isNotEmpty
                                        ? product.traderId
                                        : 'Usuario',
                                    username: '',
                                    town: '',
                                    avatarUrl: null,
                                  );

                              return _ProductCard(
                                trader: trader,
                                product: product,
                                onNeedsReload: _reloadPosts,
                              );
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
          final authState = context.read<AuthBloc>().state;
          final bool isInstitution =
              authState is Authenticated &&
              authState.user.role == 'institution';
          if (isInstitution) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  AppLocalizations.of(
                    context,
                  )!.loginToCreateProduct, // reuse copy; prevents navigation
                ),
              ),
            );
            return;
          }

          if (!SessionManager.isLoggedIn) {
            // Mostrar diálogo para pedir login
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text(AppLocalizations.of(context)!.loginRequired),
                content: Text(
                  AppLocalizations.of(context)!.loginToCreateProduct,
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: Text(AppLocalizations.of(context)!.cancel),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                    child: Text(AppLocalizations.of(context)!.login),
                  ),
                ],
              ),
            );
            return;
          }

          debugPrint('➕ EcoTraderScreen - Navegando a crear nueva publicación');
          final result = await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ProductCreateScreen()),
          );

          debugPrint(
            '🔙 EcoTraderScreen - Volviendo de ProductCreateScreen con resultado: $result',
          );
          // Siempre recargar al volver para mostrar el nuevo post
          if (!mounted) return;
          _reloadPosts();

          if (result is Product) {
            debugPrint('✅ EcoTraderScreen - Producto creado exitosamente:');
            debugPrint('   - ID: ${result.id}');
            debugPrint('   - Title: ${result.title}');
            debugPrint('   - TraderID: ${result.traderId}');
            debugPrint('   - Price: ${result.price}');

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '${AppLocalizations.of(context)!.productCreated}: ${result.title}',
                ),
              ),
            );
          } else {
            debugPrint(
              '⚠️ EcoTraderScreen - El resultado NO es un Product, es: ${result.runtimeType}',
            );
          }
        },
        tooltip: AppLocalizations.of(context)!.createProd,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFilterButton(String status, String label, IconData icon) {
    const Color accentColor = Color(0xFF4E8138);
    final bool isSelected = _selectedStatus == status;

    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: isSelected ? Colors.white : Colors.black),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedStatus = status;
          if (_currentSearchUser != null) {
            _postsFuture = PostsService()
                .fetchPostsByUser(_currentSearchUser!)
                .then((products) {
                  if (status == 'all') return products;
                  return products
                      .where((p) => p.status.toLowerCase() == status)
                      .toList();
                });
          } else if (status == 'all') {
            _postsFuture = PostsService().fetchPosts();
          } else {
            _postsFuture = PostsService().fetchPostsByStatus(status);
          }
        });
      },
      backgroundColor: Colors.white,
      selectedColor: accentColor,
      labelStyle: GoogleFonts.montserrat(
        color: isSelected ? Colors.white : Colors.black,
        fontWeight: FontWeight.w600,
        fontSize: 12,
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
            prefixIcon: const Icon(Icons.search),
          ),
          autofocus: true,
          textInputAction: TextInputAction.search,
          onSubmitted: (value) {
            if (value.isNotEmpty) {
              _searchByUser(value);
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
                _searchByUser(controller.text.trim());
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

// <-- This closing bracket ends the EcoTraderScreen widget class

class _ProductCard extends StatelessWidget {
  final TraderUser trader;
  final Product product;
  final Future<void> Function() onNeedsReload;

  const _ProductCard({
    required this.trader,
    required this.product,
    required this.onNeedsReload,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          debugPrint(
            '🔵 EcoTraderScreen - Navegando a detalle del producto: ${product.title} (ID: ${product.id})',
          );
          Navigator.of(context)
              .push(
                MaterialPageRoute(
                  builder: (_) =>
                      ProductDetailScreen(product: product, trader: trader),
                ),
              )
              .then((res) {
                debugPrint(
                  '🔄 EcoTraderScreen - Volviendo de ProductDetailScreen con resultado: $res',
                );
                // res puede ser true (producto eliminado) o un Product (producto editado)
                if (res == true || res is Product) {
                  debugPrint(
                    '✅ EcoTraderScreen - Producto modificado/eliminado, recargando lista...',
                  );
                  onNeedsReload();
                } else {
                  debugPrint('ℹ️ EcoTraderScreen - Sin cambios, no se recarga');
                }
              });
        },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                  child: _buildProductImage(),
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
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _itemStateColor(
                            product.itemState,
                          ).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.circle,
                              size: 10,
                              color: _itemStateColor(product.itemState),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _itemStateLabel(product.itemState, context),
                              style: GoogleFonts.montserrat(
                                color: _itemStateColor(product.itemState),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _buildAvatar(trader),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            trader.name,
                            style: GoogleFonts.montserrat(
                              color: Colors.black,
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (product.price != null && product.price! > 0) ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.eco,
                            size: 14,
                            color: Color(0xFF4E8138),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${product.price}',
                            style: GoogleFonts.montserrat(
                              color: const Color(0xFF4E8138),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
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

  Widget _buildProductImage() {
    debugPrint('🖼️ _ProductCard - Cargando imagen: ${product.imageUrl}');

    // Si es un asset local
    if (product.imageUrl.startsWith('assets/')) {
      debugPrint('📁 Usando asset local para: ${product.title}');
      return Image.asset(
        'assets/images/ecomap_logo.png',
        width: double.infinity,
        fit: BoxFit.cover,
      );
    }

    // Si está vacío
    if (product.imageUrl.isEmpty) {
      debugPrint('📁 URL vacía, usando asset local para: ${product.title}');
      return Image.asset(
        'assets/images/ecomap_logo.png',
        width: double.infinity,
        fit: BoxFit.cover,
      );
    }

    // Las imágenes del backend vienen como URLs de S3 o URLs externas
    debugPrint('🌐 Cargando desde red: ${product.imageUrl}');
    return Image.network(
      product.imageUrl,
      width: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Center(
          child: CircularProgressIndicator(
            value: loadingProgress.expectedTotalBytes != null
                ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                : null,
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        debugPrint('❌ Error cargando imagen ${product.imageUrl}: $error');
        return Image.asset(
          'assets/images/ecomap_logo.png',
          width: double.infinity,
          fit: BoxFit.cover,
        );
      },
    );
  }

  Widget _buildAvatar(TraderUser trader) {
    final avatarUrl = trader.avatarUrl;

    // Validar si tenemos una URL válida de avatar
    final hasValidUrl =
        avatarUrl != null &&
        avatarUrl.isNotEmpty &&
        !avatarUrl.contains('via.placeholder.com') &&
        !avatarUrl.startsWith('assets/') &&
        (avatarUrl.startsWith('http://') || avatarUrl.startsWith('https://'));

    if (hasValidUrl) {
      debugPrint('👤 Avatar válido para ${trader.name}: $avatarUrl');

      return CircleAvatar(
        radius: 10,
        backgroundColor: Colors.grey[400],
        backgroundImage: NetworkImage(avatarUrl),
        onBackgroundImageError: (exception, stackTrace) {
          debugPrint('❌ Error cargando avatar de ${trader.name}: $exception');
        },
        child: null, // No mostrar ícono si hay imagen
      );
    } else {
      debugPrint(
        '👤 Sin avatar válido para ${trader.name}, usando ícono por defecto',
      );
      if (avatarUrl != null) {
        debugPrint('   URL recibida: $avatarUrl');
      }

      return CircleAvatar(
        radius: 10,
        backgroundColor: Colors.grey[400],
        child: const Icon(Icons.person, size: 12, color: Colors.white),
      );
    }
  }

  static Color _itemStateColor(String itemState) {
    switch (itemState.toLowerCase()) {
      case 'new':
        return const Color(0xFF4E8138);
      case 'little_used':
        return Colors.blueGrey[700] ?? Colors.blueGrey;
      case 'widely_used':
        return Colors.orange[700] ?? Colors.orange;
      case 'bad_condition':
        return Colors.red[700] ?? Colors.red;
      default:
        return const Color(0xFF4E8138);
    }
  }

  static String _itemStateLabel(String itemState, BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    switch (itemState.toLowerCase()) {
      case 'new':
        return localizations.itemStateNew;
      case 'little_used':
        return localizations.itemStateLittleUsed;
      case 'widely_used':
        return localizations.itemStateWidelyUsed;
      case 'bad_condition':
        return localizations.itemStateBadCondition;
      default:
        return localizations.itemStateNew;
    }
  }
}
