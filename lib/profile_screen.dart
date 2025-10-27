import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:peskaos_front/home.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'session_manager.dart';
import 'l10n/app_localizations.dart';
import 'main.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  static const Color backgroundColor = Color(0xFF38A83F);
  static const Color darkGreen = Color(0xFF1B5E20);
  static const Color lightGreen = Color(0xFF4CAF50);
  static const Color accentColor = Color(0xFFFFEB3B);


  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';


  String _username = '';
  String _email = '';
  String _profilePicture = '';
  int _points = 0;
  String _name = '';
  String _surname = '';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  
  Future<void> _loadProfile() async {
    try {
      print('DEBUG: Iniciando carga de perfil...');
      
      
      final token = await SessionManager.getToken();
      print('DEBUG: Token guardado existe: ${token != null}');
      
      if (token != null) {
        print('DEBUG: Token (primeros 20 chars): ${token.substring(0, token.length > 20 ? 20 : token.length)}...');
      }

      // 1. Intentar obtener datos del JWT local
      final localData = await SessionManager.getUserInfoFromStoredToken();
      print('DEBUG: Local data obtenida: ${localData != null}');
      
      if (localData != null) {
        print('DEBUG: Username: ${localData['username']}');
        print('DEBUG: Email: ${localData['email']}');
      }
      
      if (localData == null) {
        print('DEBUG: No hay datos locales, intentando obtener del backend...');
        await _loadFromBackend();
        return;
      }

      setState(() {
        _username = localData['username'] ?? 'Usuario';
        _email = localData['email'] ?? '';
        _profilePicture = localData['profile_picture'] ?? '';
        _points = localData['points'] ?? 0;
        _name = localData['name'] ?? '';
        _surname = localData['surname'] ?? '';
        _isLoading = false;
        _hasError = false;
      });

      // 2. Revalidar con backend en paralelo
      await _revalidateWithBackend();

    } catch (e) {
      print('DEBUG: Error en _loadProfile: $e');
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = 'Error al carregar el perfil';
      });
    }
  }

  /// Carga los datos directamente desde el backend
  Future<void> _loadFromBackend() async {
    try {
      print('DEBUG: Cargando datos desde backend...');
      final response = await SessionManager.getWithAuth(
        'http://10.0.2.2:3001/api/users/me'
      );

      print('DEBUG: Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          final data = responseData['data'];
          
          print('DEBUG: Datos obtenidos del backend exitosamente');
          
          // Actualizar UI con datos del backend
          setState(() {
            _username = data['username'] ?? 'Usuario';
            _email = data['email'] ?? '';
            _profilePicture = data['profile_picture'] ?? '';
            _points = data['points'] ?? 0;
            _name = data['name'] ?? '';
            _surname = data['surname'] ?? '';
            _isLoading = false;
            _hasError = false;
          });
          return;
        }
      }
      
      // Si llegamos aquí, hubo un error
      print('DEBUG: Error obteniendo datos del backend');
      if (mounted) {
        _showSessionExpiredDialog();
      }
      
    } catch (e) {
      print('DEBUG: Excepción en _loadFromBackend: $e');
      if (mounted) {
        _showSessionExpiredDialog();
      }
    }
  }

  /// Revalida los datos con el backend
  Future<void> _revalidateWithBackend() async {
    try {
      print('DEBUG: Revalidando con backend...');
      final response = await SessionManager.getWithAuth(
        'http://10.0.2.2:3001/api/users/me'
      );

      print('DEBUG: Revalidation response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          final data = responseData['data'];

          print('DEBUG: Datos revalidados exitosamente');

          // Actualizar UI con datos frescos del backend
          if (mounted) {
            setState(() {
              _username = data['username'] ?? _username;
              _email = data['email'] ?? _email;
              _profilePicture = data['profile_picture'] ?? _profilePicture;
              _points = data['points'] ?? _points;
              _name = data['name'] ?? _name;
              _surname = data['surname'] ?? _surname;
              _hasError = false;
            });
          }
        }
      } else {
        // Cualquier error del backend, simplemente mantener datos locales
        print('DEBUG: Error revalidando perfil: ${response.statusCode}');
      }
    } catch (e) {
      // Error de red, mantener datos locales
      print('DEBUG: Error revalidando perfil: $e');
    }
  }

  /// Muestra diálogo de sesión expirada y redirige al login
  void _showSessionExpiredDialog() {
    SessionManager.logout();
    SessionManager.deleteToken();
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Sessió finalitzada'),
          content: const Text('La teva sessió ha caducat. Si us plau, torna a iniciar sessió.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const EcoMapApp()),
                  (route) => false,
                );
              },
              child: const Text('Ok'),
            ),
          ],
        );
      },
    );
  }

  /// Reintentar la carga manualmente
  Future<void> _retryLoad() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    await _loadProfile();
  }

  /// Cerrar sesión
  Future<void> _handleLogout() async {
    SessionManager.logout();
    await SessionManager.deleteToken();
    
    if (mounted) {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Sessió tancada'),
            content: const Text('La vostra sessió s\'ha tancat correctament.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text('Ok'),
              ),
            ],
          );
        },
      );
      
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const EcoMapApp()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: _isLoading
            ? _buildLoadingState()
            : _hasError
                ? _buildErrorState()
                : _buildProfileContent(),
      ),
    );
  }

  /// Estado de carga
  Widget _buildLoadingState() {
    return Container(
      color: backgroundColor,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // CircularProgressIndicator con tu color
            const CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 3,
            ),
            const SizedBox(height: 24),
            
            // Texto de carga
            Text(
              'Carregant perfil...',
              style: GoogleFonts.montserrat(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Subtexto opcional
            Text(
              'Sincronitzant dades',
              style: GoogleFonts.montserrat(
                color: Colors.white70,
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.white,
              size: 80,
            ),
            const SizedBox(height: 20),
            Text(
              _errorMessage,
              style: GoogleFonts.montserrat(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: _retryLoad,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reintentar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Funció de suport pròximament'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.help_outline),
                  label: const Text('Ajuda'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: backgroundColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileContent() {
    return RefreshIndicator(
      onRefresh: _loadProfile,
      color: darkGreen,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 30),
              _buildProfileCard(),
              const SizedBox(height: 20),
              _buildPointsCard(),
              const SizedBox(height: 20),
              _buildInfoSection(),
              const SizedBox(height: 30),
              _buildLogoutButton(),
            ],
          ),
        ),
      ),
    );
  }

  
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen()),
              (route) => false,
            );
          },
        ),
        Text(
          'Perfil',
          style: GoogleFonts.montserrat(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.edit, color: Colors.white, size: 28),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Funció edició pròximament!')),
            );
          },
        ),
      ],
    );
  }

  /// Tarjeta principal del perfil
  Widget _buildProfileCard() {
    final displayName = _name.isNotEmpty && _surname.isNotEmpty
        ? '$_name $_surname'
        : _name.isNotEmpty
            ? _name
            : _username;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar
          _buildAvatar(),
          const SizedBox(width: 20),
          // Información del usuario
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: GoogleFonts.montserrat(
                    color: darkGreen,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.alternate_email,
                      color: Color(0xFF757575),
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        _username,
                        style: GoogleFonts.montserrat(
                          color: const Color(0xFF757575),
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Avatar del usuario
  Widget _buildAvatar() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [lightGreen, backgroundColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: darkGreen.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: _buildDefaultAvatar(),
    );
  }

  /// Avatar por defecto
  Widget _buildDefaultAvatar() {
    return const Center(
      child: Icon(
        Icons.person,
        color: Colors.white,
        size: 40,
      ),
    );
  }

  /// Tarjeta de puntos
  Widget _buildPointsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [darkGreen, lightGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: darkGreen.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Els teus punts',
                style: GoogleFonts.montserrat(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _points.toString(),
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Text(
                      'ecopoints',
                      style: GoogleFonts.montserrat(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Image.asset(
              'assets/images/ecopoints.png',
              width: 75,
              height: 75,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }

  /// Sección de información
  Widget _buildInfoSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Informació de contacte',
            style: GoogleFonts.montserrat(
              color: darkGreen,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildInfoRow(
            Icons.email_outlined,
            'Correu electrònic',
            _email,
          ),
        ],
      ),
    );
  }

  /// Fila de información
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: backgroundColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: backgroundColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.montserrat(
                    color: const Color(0xFF757575),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value.isNotEmpty ? value : 'No especificat',
                  style: GoogleFonts.montserrat(
                    color: darkGreen,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Botón de cerrar sesión
  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _handleLogout,
        style: ElevatedButton.styleFrom(
          backgroundColor: darkGreen,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.montserrat(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        child: const Text("Tanca sessió"),
      ),
    );
  }
}
