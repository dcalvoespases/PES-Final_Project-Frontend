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
        print('DEBUG: Error revalidando perfil: ${response.statusCode}');
      }
    } catch (e) {
      print('DEBUG: Error revalidando perfil: $e');
    }
  }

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

  Future<void> _retryLoad() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    await _loadProfile();
  }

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
  
  Future<void> _handleDeleteAccount() async {
    try {
      final token = await SessionManager.getToken();
      if (token == null) throw Exception('No se encontró token');

      final response = await http.delete(
        Uri.parse('http://10.0.2.2:3001/api/users/me'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        await SessionManager.logout();
        await SessionManager.deleteToken();

        if (mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (BuildContext context) {
              return AlertDialog(
                title: const Text('Compte eliminat'),
                content: const Text('El teu compte ha estat eliminat correctament.'),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const EcoMapApp()),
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
      } else if (response.statusCode == 401 && data['code'] == 'RECENT_LOGIN_REQUIRED') {
        if (mounted) {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Sessió expirada'),
              content: const Text('Per seguretat, torna a iniciar sessió per eliminar el compte.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Ok'),
                ),
              ],
            ),
          );
        }
      } else {
        if (mounted) {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Error'),
              content: Text(data['message'] ?? 'No s\'ha pogut eliminar el compte.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Ok'),
                ),
              ],
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Error'),
            content: Text('No s\'ha pogut connectar amb el servidor. $e'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Ok'),
              ),
            ],
          ),
        );
      }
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

  // === El resto de métodos (_buildLoadingState, _buildErrorState, _buildProfileContent, etc.)
  // === NO SE TOCAN, excepto que en _buildProfileContent o donde tengas botones,
  // === añadimos el botón rojo de eliminar al final de la columna:

  Widget _buildDeleteButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: () async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Eliminar compte'),
              content: const Text(
                'Estàs segur que vols eliminar el teu perfil? Aquesta acció és permanent i irreversible.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel·lar'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: TextButton.styleFrom(foregroundColor: Colors.red.shade600),
                  child: const Text('Eliminar'),
                ),
              ],
            ),
          );

          if (confirm == true) {
            await _handleDeleteAccount(); // Solo se llama si confirma
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red.shade600,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.montserrat(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        child: const Text("Eliminar perfil"),
      ),
    );
  }
}
