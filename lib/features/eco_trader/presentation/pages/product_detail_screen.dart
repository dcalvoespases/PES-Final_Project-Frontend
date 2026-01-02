import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../session_manager.dart';
import '../../data/posts_service.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/trader_user.dart';
import 'product_create_screen.dart';

/// Pantalla de detalle de producto (placeholder)
class ProductDetailScreen extends StatefulWidget {
  final Product product;
  final TraderUser trader;

  const ProductDetailScreen({
    required this.product,
    required this.trader,
    super.key,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool _isOwner = false;
  bool _deleting = false;
  String _currentUserId = '';

  @override
  void initState() {
    super.initState();
    _checkOwnership();
  }

  Future<void> _checkOwnership() async {
    debugPrint('\n' + '=' * 80);
    debugPrint('🔐 ProductDetailScreen._checkOwnership - Verificando permisos');
    debugPrint('=' * 80);
    debugPrint(
      '📦 Producto: ${widget.product.title} (ID: ${widget.product.id})',
    );
    debugPrint('👤 Product.traderId: ${widget.product.traderId}');

    try {
      var profile = await SessionManager.getUserProfile();
      debugPrint('\n📥 Perfil recibido de SessionManager:');
      debugPrint('   Raw profile keys: ${profile.keys.toList()}');

      // Algunos endpoints devuelven { success, message, data: { ... } }
      if (profile.containsKey('data') && profile['data'] is Map) {
        debugPrint('   ℹ️ Profile tiene campo "data", extrayendo...');
        profile = Map<String, dynamic>.from(profile['data'] as Map);
        debugPrint(
          '   Nuevas keys después de extraer data: ${profile.keys.toList()}',
        );
      }

      // Intentar extraer id desde varios campos posibles dentro del profile (posiblemente anidado)
      dynamic rawId;
      String currentUsername = '';

      // Buscar ID
      for (final key in [
        '_id',
        'id',
        'uid',
        'userId',
        'user_id',
        'uuid',
        'client_id',
        'sub',
      ]) {
        if (profile.containsKey(key) && profile[key] != null) {
          rawId = profile[key];
          debugPrint('   ✅ ID encontrado en campo "$key": $rawId');
          break;
        }
      }

      // Buscar username/email (el backend usa 'author' que puede ser username)
      for (final key in [
        'username',
        'userName',
        'user_name',
        'email',
        'name',
        'displayName',
      ]) {
        if (profile.containsKey(key) && profile[key] != null) {
          currentUsername = profile[key].toString();
          debugPrint(
            '   ✅ Username encontrado en campo "$key": $currentUsername',
          );
          break;
        }
      }

      if (rawId == null) {
        debugPrint('   ⚠️ No se encontró ID en ningún campo conocido');
      }
      if (currentUsername.isEmpty) {
        debugPrint('   ⚠️ No se encontró username en ningún campo conocido');
      }

      final String currentId = rawId != null ? rawId.toString() : '';
      debugPrint('\n🔍 Comparación de IDs y Usernames:');
      debugPrint('   Usuario actual ID: "$currentId"');
      debugPrint('   Usuario actual Username: "$currentUsername"');
      debugPrint('   Product traderId: "${widget.product.traderId}"');

      if (mounted) {
        setState(() {
          _currentUserId = currentId;
          final leftId = currentId.trim().toLowerCase();
          final leftUsername = currentUsername.trim().toLowerCase();
          final right = widget.product.traderId.trim().toLowerCase();

          // Es owner si coincide el ID O el username con traderId
          _isOwner =
              (leftId.isNotEmpty && right.isNotEmpty && leftId == right) ||
              (leftUsername.isNotEmpty &&
                  right.isNotEmpty &&
                  leftUsername == right);

          debugPrint('\n🎯 Resultado de ownership:');
          debugPrint('   Left ID normalizado: "$leftId"');
          debugPrint('   Left Username normalizado: "$leftUsername"');
          debugPrint('   Right (traderId normalizado): "$right"');
          debugPrint(
            '   ¿Coincide por ID?: ${leftId.isNotEmpty && right.isNotEmpty && leftId == right}',
          );
          debugPrint(
            '   ¿Coincide por Username?: ${leftUsername.isNotEmpty && right.isNotEmpty && leftUsername == right}',
          );
          debugPrint('   ¿Es propietario?: $_isOwner');
          debugPrint('=' * 80 + '\n');
        });
      }
    } catch (e) {
      debugPrint('\n❌ Error al verificar ownership: $e');
      debugPrint('=' * 80 + '\n');
      // Si no se puede obtener perfil, no es owner
      if (mounted) setState(() => _isOwner = false);
    }
  }

  Future<void> _deleteProduct() async {
    // Mostrar confirmación
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Estás seguro?'),
        content: const Text(
          'Esta acción eliminará permanentemente la publicación.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _deleting = true);

    try {
      // IMPORTANTE: Usamos el ID de la publicación para el DELETE
      final success = await PostsService().deletePost(widget.product.id);

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Publicación eliminada correctamente'),
            ),
          );
          Navigator.pop(
            context,
            true,
          ); // Volver a la lista y avisar que hubo cambios
        } else {
          setState(() => _deleting = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Error al eliminar la publicación')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _deleting = false);
        print('Error en delete: $e');
      }
    }
  }

  Future<void> _editProduct() async {
    debugPrint(
      '✏️ ProductDetailScreen._editProduct - Navegando a pantalla de edición',
    );
    debugPrint(
      '   Producto a editar: ${widget.product.title} (ID: ${widget.product.id})',
    );

    final result = await Navigator.of(context).push<Product>(
      MaterialPageRoute(
        builder: (_) => ProductCreateScreen(product: widget.product),
      ),
    );

    debugPrint('🔙 Volviendo de ProductCreateScreen (edición)');
    debugPrint(
      '   Resultado: ${result is Product ? "Product actualizado" : result}',
    );

    if (result is Product && mounted) {
      debugPrint('✅ Producto editado exitosamente: ${result.title}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppLocalizations.of(context)!.postUpdated}!'),
        ),
      );
      debugPrint('🔙 Retornando producto editado a EcoTraderScreen');
      Navigator.of(context).pop(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color pageBackground = Color(0xFFF5F5F5);
    final product = widget.product;
    final trader = widget.trader;

    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: pageBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF4E8138)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          product.title,
          style: GoogleFonts.montserrat(
            color: Colors.black87,
            fontWeight: FontWeight.w700,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 📷 Imagen del producto
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
                child: _buildProductImage(),
              ),
            ),
            // 📝 Contenido
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Título del producto
                  Text(
                    product.title,
                    style: GoogleFonts.montserrat(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Colors.black87,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Información del trader en tarjeta
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: Colors.grey[200],
                          backgroundImage:
                              (trader.avatarUrl.isNotEmpty &&
                                  !trader.avatarUrl.contains(
                                    'via.placeholder.com',
                                  ))
                              ? NetworkImage(trader.avatarUrl)
                              : null,
                          child:
                              (trader.avatarUrl.isEmpty ||
                                  trader.avatarUrl.contains(
                                    'via.placeholder.com',
                                  ))
                              ? Icon(
                                  Icons.person,
                                  size: 28,
                                  color: Colors.grey[600],
                                )
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                trader.name,
                                style: GoogleFonts.montserrat(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black87,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                trader.town,
                                style: GoogleFonts.montserrat(
                                  fontSize: 12,
                                  color: Colors.black54,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        if (product.price != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF4E8138).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  '${product.price}',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF4E8138),
                                  ),
                                ),
                                Text(
                                  'pts',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF4E8138),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Descripción
                  Text(
                    AppLocalizations.of(context)!.description,
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.description,
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      color: Colors.black87,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Botón de contacto
                  ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppLocalizations.of(
                              context,
                            )!.contactTraderPlaceholder,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.chat_outlined),
                    label: Text(
                      AppLocalizations.of(context)!.contactTraderButton,
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4E8138),
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  // Botones de editar y eliminar (solo para el propietario)
                  if (_isOwner) ...[
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ProductCreateScreen(
                              isEditing: true,
                              product: widget.product,
                            ),
                          ),
                        );

                        if (result is Product && mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${AppLocalizations.of(context)!.postUpdated}!',
                              ),
                            ),
                          );
                          Navigator.pop(context, result);
                        }
                      },
                      icon: const Icon(Icons.edit),
                      label: Text(AppLocalizations.of(context)!.editProduct),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[700],
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _deleting ? null : _deleteProduct,
                      icon: _deleting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.delete_forever),
                      label: Text(
                        AppLocalizations.of(context)!.deleteProductButton,
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[700],
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage() {
    const double imageHeight = 250.0;
    final product = widget.product;

    // Si es un asset o placeholder local
    if (product.imageUrl.startsWith('assets/') ||
        product.imageUrl.isEmpty ||
        product.imageUrl.contains('via.placeholder.com')) {
      return Image.asset(
        'assets/images/ecomap_logo.png',
        width: double.infinity,
        height: imageHeight,
        fit: BoxFit.scaleDown,
        alignment: Alignment.center,
      );
    }

    // Las imágenes del backend vienen como URLs de S3
    return Image.network(
      product.imageUrl,
      width: double.infinity,
      height: imageHeight,
      fit: BoxFit.cover,
      errorBuilder: (c, e, s) => Container(
        color: Colors.grey[300],
        height: imageHeight,
        child: Center(
          child: Icon(
            Icons.image_not_supported,
            size: 64,
            color: Colors.grey[600],
          ),
        ),
      ),
    );
  }
}
