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
import 'edit_profile_screen.dart';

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
  String _address = '';
  String _phone = '';
  String _birthdate = '';
  String _description = '';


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
        _address = localData['address'] ?? '';
        _phone = localData['phone'] ?? '';
        _birthdate = localData['birthdate'] ?? '';
        _description = localData['description'] ?? '';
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
            _address = data['address'] ?? '';
            _phone = data['phone'] ?? '';
            _birthdate = data['birthdate'] ?? '';
            _description = data['description'] ?? '';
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
              _address = data['address'] ?? _address;
              _phone = data['phone'] ?? _phone;
              _birthdate = data['birthdate'] ?? _birthdate;
              _description = data['description'] ?? _description;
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
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: Colors.white,
          ),
          SizedBox(height: 20),
          Text(
            'Carregant perfil...',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
          ),
        ],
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
          onPressed: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EditProfileScreen(
                  currentData: {
                    'name': _name,
                    'surname': _surname,
                    'username': _username,
                    'address': _address,
                    'phone': _phone,
                    'birth_date': _birthdate,
                    'description': _description,
                  },
                ),
              ),
            );
            if (result == true) {
              _loadProfile();
            }
          },
        ),
      ],
    );
  }

  /// Avatar del usuario
  Widget _buildAvatar() {
    return Container(
      width: 50,
      height: 50,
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
        size: 25,
      ),
    );
  }

  /// Tarjeta de puntos
  Widget _buildPointsCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [darkGreen, lightGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: darkGreen.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Els teus punts',
                style: GoogleFonts.montserrat(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    _points.toString(),
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4.0),
                    child: Text(
                      'ecopoints',
                      style: GoogleFonts.montserrat(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(width: 16),
            Container (
              width: 65,
              height: 65,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                'assets/images/ecopoints.png',
                width: 55,
                height: 55,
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
      padding: const EdgeInsets.all(16),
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

          _buildAvatar(),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _buildCompactInfoTile(Icons.person_outline, 'Nom', _name),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildCompactInfoTile(Icons.person_outline, 'Cognoms', _surname),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildCompactInfoTile(Icons.alternate_email, 'usuari', _username),
          const SizedBox(height: 12),
          _buildCompactInfoTile(Icons.email_outlined, 'Correu', _email),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildCompactInfoTile(Icons.phone_outlined, 'Telèfon', _phone)),
              const SizedBox(width: 12),
              Expanded(child: _buildCompactInfoTile(Icons.cake_outlined, 'Data de naixement', _birthdate)),
            ],
          ),
          const SizedBox(height: 12),
          _buildCompactInfoTile(Icons.home_outlined, 'Adreça', _address),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),
          Text(
            'Sobre mi',
            style: GoogleFonts.montserrat(
              color: darkGreen,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _description,
            style: GoogleFonts.montserrat(
              color: Colors.black87,
              fontSize: 13,
              fontWeight: FontWeight.w400,
              height: 1.4,
            ),
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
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

  Widget _buildCompactInfoTile(IconData icon, String label, String value) {
    final displayValue = value.isNotEmpty ? value : 'No especificat';
    final isEmpty = value.isEmpty;
    
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isEmpty 
            ? Colors.grey.shade100 
            : backgroundColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isEmpty 
              ? Colors.grey.shade300 
              : backgroundColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: isEmpty ? Colors.grey : backgroundColor,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.montserrat(
                    color: Colors.grey.shade600,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  displayValue,
                  style: GoogleFonts.montserrat(
                    color: isEmpty ? Colors.grey : darkGreen,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: Colors.white,
          ),
          SizedBox(height: 20),
          Text(
            'Carregant perfil...',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
          ),
        ],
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
          onPressed: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EditProfileScreen(
                  currentData: {
                    'name': _name,
                    'surname': _surname,
                    'username': _username,
                    'address': _address,
                    'phone': _phone,
                    'birth_date': _birthdate,
                    'description': _description,
                  },
                ),
              ),
            );
            if (result == true) {
              _loadProfile();
            }
          },
        ),
      ],
    );
  }

  /// Avatar del usuario
  Widget _buildAvatar() {
    return Container(
      width: 50,
      height: 50,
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
        size: 25,
      ),
    );
  }

  /// Tarjeta de puntos
  Widget _buildPointsCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [darkGreen, lightGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: darkGreen.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Els teus punts',
                style: GoogleFonts.montserrat(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    _points.toString(),
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4.0),
                    child: Text(
                      'ecopoints',
                      style: GoogleFonts.montserrat(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(width: 16),
            Container (
              width: 65,
              height: 65,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                'assets/images/ecopoints.png',
                width: 55,
                height: 55,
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
      padding: const EdgeInsets.all(16),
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

          _buildAvatar(),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _buildCompactInfoTile(Icons.person_outline, 'Nom', _name),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildCompactInfoTile(Icons.person_outline, 'Cognoms', _surname),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildCompactInfoTile(Icons.alternate_email, 'usuari', _username),
          const SizedBox(height: 12),
          _buildCompactInfoTile(Icons.email_outlined, 'Correu', _email),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildCompactInfoTile(Icons.phone_outlined, 'Telèfon', _phone)),
              const SizedBox(width: 12),
              Expanded(child: _buildCompactInfoTile(Icons.cake_outlined, 'Data de naixement', _birthdate)),
            ],
          ),
          const SizedBox(height: 12),
          _buildCompactInfoTile(Icons.home_outlined, 'Adreça', _address),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),
          Text(
            'Sobre mi',
            style: GoogleFonts.montserrat(
              color: darkGreen,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _description,
            style: GoogleFonts.montserrat(
              color: Colors.black87,
              fontSize: 13,
              fontWeight: FontWeight.w400,
              height: 1.4,
            ),
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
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

  Widget _buildCompactInfoTile(IconData icon, String label, String value) {
    final displayValue = value.isNotEmpty ? value : 'No especificat';
    final isEmpty = value.isEmpty;
    
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isEmpty 
            ? Colors.grey.shade100 
            : backgroundColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isEmpty 
              ? Colors.grey.shade300 
              : backgroundColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: isEmpty ? Colors.grey : backgroundColor,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.montserrat(
                    color: Colors.grey.shade600,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  displayValue,
                  style: GoogleFonts.montserrat(
                    color: isEmpty ? Colors.grey : darkGreen,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


