import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:logger/logger.dart';
import 'package:peskaos_front/Chats/controllers/chat_controller.dart';
import 'package:peskaos_front/Chats/controllers/chats_controller.dart';
import 'package:peskaos_front/Chats/entities/chat.dart';
import 'package:peskaos_front/Chats/screens/chat_screen.dart';
import 'package:peskaos_front/Chats/services/chat_service.dart';
import 'package:peskaos_front/core/services/connectivity_controller.dart';
import 'package:peskaos_front/features/authentication/presentation/pages/login_page.dart';
import 'package:peskaos_front/features/eco_trader/data/trade_service.dart';
import 'package:peskaos_front/features/eco_trader/data/reservations_service.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';
import 'package:peskaos_front/perfil_usuari/screen/perfil_usuari.dart';
import 'package:peskaos_front/session_manager.dart';
import 'package:provider/provider.dart';

import '../../data/posts_service.dart';
import '../../data/reservations_service.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/trader_user.dart';
import 'product_create_screen.dart';


/// Pantalla de detalle de producto (placeholder)
class ProductDetailScreen extends StatefulWidget {
  final Product product;
  final TraderUser trader;

  ProductDetailScreen({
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
  String _itemState = 'new';
  late Product _product;

  @override
  void initState() {
    super.initState();
    _itemState = widget.product.itemState;
    _product = widget.product;
    debugPrint('📱 ProductDetailScreen.initState:');
    debugPrint('   - Product ID: ${widget.product.id}');
    debugPrint('   - Product Title: ${widget.product.title}');
    debugPrint('   - Product ItemState: ${widget.product.itemState}');
    debugPrint('   - Product traderId: ${widget.product.traderId}');
    debugPrint('   - Local _itemState: $_itemState');
    debugPrint('   - Trader ID: ${widget.trader.id}');
    debugPrint('   - Trader Name: ${widget.trader.name}');
    debugPrint('   - Trader Username: ${widget.trader.username}');
    _checkOwnership();
  }

  Future<void> _onTradePressed() async {
    debugPrint('');
    debugPrint('════════════════════════════════════════════════════════════════');
    debugPrint('🔵 INICIANDO PROCESO DE TRADE/RESERVA');
    debugPrint('════════════════════════════════════════════════════════════════');
    debugPrint('📱 Usuario solicitante: $_currentUserId');
    debugPrint('📦 Producto ID: ${widget.product.id}');
    debugPrint('📋 Producto título: ${widget.product.title}');
    debugPrint('💰 Precio del producto: ${widget.product.price} EcoPoints');
    debugPrint('👤 Propietario del producto: ${widget.trader.id} (${widget.trader.name})');
    
    try {
      // ════════════════════════════════════════════════════════════════
      // PASO 1: VERIFICAR ECOPOINTS
      // ════════════════════════════════════════════════════════════════
      debugPrint('');
      debugPrint('─────────────────────────────────────────────────────────────');
      debugPrint('PASO 1: Verificando EcoPoints del usuario solicitante');
      debugPrint('─────────────────────────────────────────────────────────────');
      
      final hasEnough = await _hasEnoughEcoPoints(widget.product.price ?? 0);
      debugPrint('✓ Verificación completada');
      debugPrint('  Resultado: ${hasEnough ? "✅ TIENE SUFICIENTES" : "❌ NO TIENE SUFICIENTES"}');
      
      if (!hasEnough) {
        debugPrint('');
        debugPrint('❌ PROCESO ABORTADO: Fondos insuficientes');
        debugPrint('════════════════════════════════════════════════════════════════');
        debugPrint('');
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('No tienes suficientes EcoPoints para esta reserva'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 3),
            ),
          );
        }
        return;
      }
      
      debugPrint('✅ PASO 1 EXITOSO: El usuario tiene EcoPoints suficientes');

      // ════════════════════════════════════════════════════════════════
      // PASO 2: VERIFICAR SI YA SOLICITÓ ESTE PRODUCTO
      // ════════════════════════════════════════════════════════════════
      debugPrint('');
      debugPrint('─────────────────────────────────────────────────────────────');
      debugPrint('PASO 2: Verificando si ya solicitó este producto');
      debugPrint('─────────────────────────────────────────────────────────────');
      
      final alreadyRequested = await ReservationsService().userAlreadyRequestedProduct(widget.product.id);
      debugPrint('✓ Verificación completada');
      debugPrint('  Resultado: ${alreadyRequested ? "❌ YA SOLICITADO" : "✅ PUEDE SOLICITAR"}');
      
      if (alreadyRequested) {
        debugPrint('');
        debugPrint('❌ PROCESO ABORTADO: Ya existe una solicitud para este producto');
        debugPrint('════════════════════════════════════════════════════════════════');
        debugPrint('');
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Ya has solicitado este producto anteriormente'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 3),
            ),
          );
        }
        return;
      }
      
      debugPrint('✅ PASO 2 EXITOSO: El usuario puede solicitar el producto');

      // ════════════════════════════════════════════════════════════════
      // PASO 3: OBTENER TRADE_ID
      // ════════════════════════════════════════════════════════════════
      debugPrint('');
      debugPrint('─────────────────────────────────────────────────────────────');
      debugPrint('PASO 3: Obteniendo Trade ID desde el backend');
      debugPrint('─────────────────────────────────────────────────────────────');
      
      String? tradeIdToUse;
      
      if (widget.product.tradeId != null && widget.product.tradeId!.isNotEmpty) {
        debugPrint('ℹ️  Trade ID ya existe en el producto: ${widget.product.tradeId}');
        tradeIdToUse = widget.product.tradeId;
      } else {
        debugPrint('ℹ️  Trade ID no está en el producto, consultando backend...');
        debugPrint('   Consultando: /api/publications/trades/${widget.product.id}');
        
        tradeIdToUse = await TradeService().getTradeIdFromPublication(widget.product.id);
        
        debugPrint('✓ Trade ID obtenido del backend: $tradeIdToUse');
      }
      
      if (tradeIdToUse == null || tradeIdToUse.isEmpty) {
        throw Exception('No se pudo obtener el Trade ID');
      }
      
      debugPrint('✅ PASO 3 EXITOSO: Trade ID = $tradeIdToUse');

      // ════════════════════════════════════════════════════════════════
      // PASO 4: CREAR RESERVA EN EL BACKEND
      // ════════════════════════════════════════════════════════════════
      debugPrint('');
      debugPrint('─────────────────────────────────────────────────────────────');
      debugPrint('PASO 4: Creando reserva en el backend');
      debugPrint('─────────────────────────────────────────────────────────────');
      debugPrint('Enviando POST a: /api/reservations/create');
      debugPrint('Con Trade ID: $tradeIdToUse');
      
      // Crear la reserva y obtener el publicationId (si está disponible)
      final returnedPublicationId = await TradeService().createReservation(tradeIdToUse);
      
      debugPrint('✓ Respuesta recibida del servidor');
      debugPrint('✅ PASO 4 EXITOSO: Reserva creada exitosamente');
      
      // Marcar el producto como solicitado en la caché local
      ReservationsService.markProductAsRequested(widget.product.id);
      debugPrint('📝 Producto marcado en caché para prevenir solicitudes duplicadas');

      // ════════════════════════════════════════════════════════════════
      // PASO 5: NOTIFICAR AL USUARIO Y VOLVER
      // ════════════════════════════════════════════════════════════════
      debugPrint('');
      debugPrint('─────────────────────────────────────────────────────────────');
      debugPrint('PASO 5: Notificando al usuario');
      debugPrint('─────────────────────────────────────────────────────────────');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ ¡Solicitud de reserva enviada!\n'
              'El propietario debe aceptarla para completar el intercambio'
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 4),
          ),
        );
        
        debugPrint('✓ SnackBar mostrado al usuario');
        debugPrint('✓ Volviendo a la pantalla anterior en 3 segundos...');
        
        Future.delayed(Duration(seconds: 3), () {
          if (mounted) {
            Navigator.pop(context);
            debugPrint('✓ Usuario redirigido');
          }
        });
      }

      debugPrint('');
      debugPrint('════════════════════════════════════════════════════════════════');
      debugPrint('✅ ✅ ✅ PROCESO COMPLETADO EXITOSAMENTE ✅ ✅ ✅');
      debugPrint('════════════════════════════════════════════════════════════════');
      debugPrint('');
      
    } on Exception catch (e) {
      debugPrint('');
      debugPrint('════════════════════════════════════════════════════════════════');
      debugPrint('❌ ❌ ❌ ERROR EN EL PROCESO ❌ ❌ ❌');
      debugPrint('════════════════════════════════════════════════════════════════');
      debugPrint('Tipo de error: ${e.runtimeType}');
      debugPrint('Mensaje: $e');
      debugPrint('════════════════════════════════════════════════════════════════');
      debugPrint('');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 4),
          ),
        );
      }
    }
  }

  /// Validación de EcoPoints
  Future<bool> _hasEnoughEcoPoints(int price) async {
    debugPrint('   🔍 Obteniendo balance de EcoPoints...');
    
    try {
      final ecoPoints = await TradeService().getUserEcoPoints();
      
      debugPrint('   📊 EcoPoints del usuario: $ecoPoints');
      debugPrint('   💰 Precio requerido: $price');
      debugPrint('   ➖ Balance después de reservar: ${ecoPoints - price}');
      
      final hasEnough = ecoPoints >= price;
      
      if (hasEnough) {
        debugPrint('   ✅ Usuario tiene suficientes fondos');
      } else {
        debugPrint('   ❌ Fondos insuficientes (faltan ${price - ecoPoints} EcoPoints)');
      }
      
      return hasEnough;
    } catch (e) {
      debugPrint('   ❌ Error obteniendo EcoPoints: $e');
      rethrow;
    }
  }

  
  Color _itemStateColor(String state) {
    switch (state) {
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

  String _itemStateLabel(String state) {
    final localizations = AppLocalizations.of(context)!;
    switch (state) {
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

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      case 'pending':
      default:
        return const Color(0xFF4E8138);
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Icons.check_circle;
      case 'cancelled':
        return Icons.cancel;
      case 'pending':
      default:
        return Icons.shopping_bag;
    }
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
        content: Text(AppLocalizations.of(context)!.deleteProductConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              AppLocalizations.of(context)!.deleteProductButton,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _deleting = true);

    try {
      debugPrint(
        '🗑️ Iniciando deletePost en backend para ID: ${widget.product.id}',
      );
      // IMPORTANTE: Usamos el ID de la publicación para el DELETE
      final success = await PostsService().deletePost(widget.product.id);
      debugPrint(
        '🧾 Resultado deletePost: success=$success para ID: ${widget.product.id}',
      );

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.deleteProductSuccess),
            ),
          );
          Navigator.pop(
            context,
            true,
          ); // Volver a la lista y avisar que hubo cambios
        } else {
          setState(() => _deleting = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.deletePostError),
            ),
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
        builder: (_) =>
            ProductCreateScreen(product: widget.product, isEditing: true),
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
    ;
  }

  Future<void> _contactTrader() async {
    final chatsController = Provider.of<ChatsController>(
      context,
      listen: false,
    );

    if (chatsController.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debes iniciar sesión para contactar')),
      );
      return;
    }

    // Intentar obtener el username real si el actual es un ID o está vacío
    String targetUsername = widget.trader.username;

    // Si el username está vacío o parece un ID (UUID), intentamos recargar el usuario desde el backend
    if (targetUsername.isEmpty ||
        targetUsername.contains('-') ||
        targetUsername.length > 20) {
      try {
        print(
          'DEBUG: El username parece un ID o está vacío. Consultando backend para ID: ${widget.trader.id}',
        );
        final fullUser = await SessionManager.getUserById(widget.trader.id);
        print('DEBUG: Respuesta de getUserById: $fullUser');

        if (fullUser != null) {
          // Intentar varios campos posibles para el username
          final foundUsername =
              fullUser['username'] ??
              fullUser['user_name'] ??
              fullUser['name'] ??
              fullUser['displayName'];
          if (foundUsername != null) {
            targetUsername = foundUsername.toString();
            print('DEBUG: Username recuperado del backend: $targetUsername');
          }
        }
      } catch (e) {
        print('Error al intentar recuperar username real: $e');
      }
    }

    // Fallback final: si sigue siendo un ID o está vacío, usamos el nombre o el ID
    if (targetUsername.isEmpty ||
        targetUsername == 'Usuario' ||
        targetUsername.contains('-') ||
        targetUsername.length > 25) {
      if (widget.trader.username.isNotEmpty) {
        targetUsername = widget.trader.username;
      } else if (widget.trader.name.isNotEmpty &&
          widget.trader.name != 'Usuario') {
        targetUsername = widget.trader.name;
      } else {
        targetUsername = widget.trader.id;
      }
      print('DEBUG: Usando fallback mejorado para username: $targetUsername');
    }

    if (chatsController.currentUser!.id == widget.trader.id ||
        chatsController.currentUser!.username == targetUsername) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No puedes contactar contigo mismo')),
      );
      return;
    }

    try {
      // Mostrar cargando
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // 1. Intentar buscar si ya existe un chat entre estos dos usuarios
      print(
        'DEBUG: Buscando chat existente entre ${chatsController.currentUser!.id} y ${widget.trader.id}',
      );
      Chat? chat = await ChatService.getChatBetween(
        chatsController.currentUser!.id,
        widget.trader.id,
        chatsController.currentUser!,
      );

      // 2. Si no existe, crearlo
      if (chat == null) {
        print(
          'DEBUG: No se encontró chat previo. Creando uno nuevo con username: $targetUsername',
        );
        chat = await ChatService.createChat(
          targetUsername,
          widget.trader.id,
          chatsController.currentUser!,
          productId: widget.product.id,
        );
      } else {
        print('DEBUG: Chat existente encontrado con ID: ${chat.id}');
      }

      if (mounted) {
        Navigator.pop(context); // Quitar cargando

        // Añadir a la lista si no existe
        if (chatsController.getChatById(chat.id) == null) {
          chatsController.addChat(chat);
        }

        // Abrir el chat
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChangeNotifierProvider(
              create: (_) => ChatController(
                chat: chat!,
                currentUser: chatsController.currentUser!,
                connectivity: context.read<ConnectivityController>(),
              ),
              child: ChatScreen(chat: chat!),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Quitar cargando
        String errorMsg = e.toString();
        if (errorMsg.contains('Connection refused')) {
          errorMsg =
              'No se pudo conectar con el servidor. Verifica tu conexión o la IP en el .env';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al crear chat: $errorMsg')),
        );
      }
    }
  }

  Future<void> _changeTradeStatus() async {
    if (!_isOwner) return;

    final l10n = AppLocalizations.of(context)!;

    // Mostrar diálogo para seleccionar el nuevo estado
    final String? selectedStatus = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            l10n.changeTradeStatus,
            style: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.selectTradeStatus, style: GoogleFonts.montserrat()),
              const SizedBox(height: 20),
              _buildStatusOption(
                context,
                'pending',
                l10n.tradeStatusPending,
                l10n.tradeStatusPendingDescription,
                const Color(0xFF4E8138),
                Icons.shopping_bag,
              ),
              const SizedBox(height: 12),
              _buildStatusOption(
                context,
                'completed',
                l10n.tradeStatusCompleted,
                l10n.tradeStatusCompletedDescription,
                Colors.blue,
                Icons.check_circle,
              ),
              const SizedBox(height: 12),
              _buildStatusOption(
                context,
                'cancelled',
                l10n.tradeStatusCancelled,
                l10n.tradeStatusCancelledDescription,
                Colors.red,
                Icons.cancel,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
          ],
        );
      },
    );

    if (selectedStatus == null ||
        selectedStatus == widget.product.status.toLowerCase()) {
      // No se seleccionó nada o se seleccionó el mismo estado
      return;
    }

    // Confirmar el cambio
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            l10n.confirmStatusChange,
            style: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
          ),
          content: Text(
            l10n.confirmStatusChangeMessage(
              _getStatusLabel(selectedStatus, l10n),
            ),
            style: GoogleFonts.montserrat(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4E8138),
              ),
              child: Text(l10n.confirmStatusChange),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    // Mostrar indicador de carga
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final postsService = PostsService();

      // Usar tradeId si existe, sino usar el publication_id
      final String tradeIdToUse = widget.product.tradeId ?? widget.product.id;

      debugPrint('🔄 Cambiando estado del trade:');
      debugPrint('   - Trade ID: $tradeIdToUse');
      debugPrint('   - Nuevo estado: $selectedStatus');

      final bool success = await postsService.updateTradeStatus(
        tradeId: tradeIdToUse,
        status: selectedStatus,
      );

      if (mounted) {
        Navigator.of(context).pop(); // Cerrar indicador de carga

        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.tradeStatusUpdated),
              backgroundColor: Colors.green,
            ),
          );

          // Retornar true para indicar que se actualizó el producto
          Navigator.of(context).pop(true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.errorUpdatingTradeStatus),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('❌ Error al cambiar estado: $e');
      if (mounted) {
        Navigator.of(context).pop(); // Cerrar indicador de carga
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n.errorUpdatingTradeStatus}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildStatusOption(
    BuildContext context,
    String statusValue,
    String label,
    String description,
    Color color,
    IconData icon,
  ) {
    final bool isCurrentStatus =
        widget.product.status.toLowerCase() == statusValue;

    return InkWell(
      onTap: isCurrentStatus
          ? null
          : () => Navigator.of(context).pop(statusValue),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isCurrentStatus ? color.withOpacity(0.1) : Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isCurrentStatus ? color : Colors.grey[300]!,
            width: isCurrentStatus ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        label,
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                      if (isCurrentStatus) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Actual',
                            style: GoogleFonts.montserrat(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getStatusLabel(String status, AppLocalizations l10n) {
    switch (status.toLowerCase()) {
      case 'pending':
        return l10n.tradeStatusPending;
      case 'completed':
        return l10n.tradeStatusCompleted;
      case 'cancelled':
        return l10n.tradeStatusCancelled;
      default:
        return status;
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
        actions: [
          if (_isOwner) ...[
            // Botón cambiar estado
            IconButton(
              icon: const Icon(Icons.swap_horiz, color: Color(0xFF4E8138)),
              onPressed: () => _changeTradeStatus(),
              tooltip: AppLocalizations.of(context)!.changeTradeStatus,
            ),
            // Botón editar
            IconButton(
              icon: const Icon(Icons.edit, color: Color(0xFF4E8138)),
              onPressed: () => _editProduct(),
              tooltip: 'Editar',
            ),
            // Botón eliminar
            IconButton(
              icon: _deleting
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
                      ),
                    )
                  : const Icon(Icons.delete_forever, color: Colors.red),
              onPressed: _deleting ? null : () => _deleteProduct(),
              tooltip: 'Eliminar',
            ),
          ],
        ],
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
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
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

                  // Item state (condition)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          color: _itemStateColor(_itemState),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          AppLocalizations.of(context)!.condition,
                          style: GoogleFonts.montserrat(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _itemStateColor(
                              _itemState,
                            ).withOpacity(0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            _itemStateLabel(_itemState),
                            style: GoogleFonts.montserrat(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _itemStateColor(_itemState),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Estado del trade (Pending/Completed/Cancelled)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(product.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _getStatusColor(product.status),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _getStatusIcon(product.status),
                          color: _getStatusColor(product.status),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          AppLocalizations.of(context)!.tradeStatusTitle,
                          style: GoogleFonts.montserrat(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(product.status),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            _getStatusLabel(
                              product.status,
                              AppLocalizations.of(context)!,
                            ),
                            style: GoogleFonts.montserrat(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Información del trader en tarjeta - Hacerla clickeable
                  GestureDetector(
                    onTap: () {
                      // Navegar al perfil del usuario/trader
                      print('DEBUG [ProductDetailScreen]: Navigating to PerfilUsuari');
                      print('   - widget.trader.id: ${widget.trader.id}');
                      print('   - widget.trader.username: ${widget.trader.username}');
                      print('   - widget.trader.name: ${widget.trader.name}');
                      print('   - widget.product.traderId: ${widget.product.traderId}');
                      
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PerfilUsuari(userId: widget.trader.id),
                        ),
                      );
                    },
                    child: Container(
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
                                (trader.avatarUrl != null &&
                                    trader.avatarUrl!.isNotEmpty &&
                                    !trader.avatarUrl!.contains(
                                      'via.placeholder.com',
                                    ))
                                ? NetworkImage(trader.avatarUrl!)
                                : null,
                            child:
                                (trader.avatarUrl == null ||
                                    trader.avatarUrl!.isEmpty ||
                                    trader.avatarUrl!.contains(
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

                  // Botón de contacto (solo si no es el propietario)
                  if (!_isOwner)
                    ElevatedButton.icon(
                      onPressed: _contactTrader,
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
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: (!_isOwner &&
          widget.product.status.toLowerCase() == 'pending')
      ? Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: _onTradePressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4E8138),
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(56),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              'Trade',
              style: GoogleFonts.montserrat(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        )
      : null,
    );
  }

  Widget _buildProductImage() {
    const double imageHeight = 250.0;
    final product = widget.product;

    // Si imageUrl es null, vacío, es un asset o placeholder local
    if (product.imageUrl == null ||
        product.imageUrl!.isEmpty ||
        product.imageUrl!.startsWith('assets/') ||
        product.imageUrl!.contains('via.placeholder.com')) {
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
      product.imageUrl!,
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
