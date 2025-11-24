import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';
import '../../../../core/error/exceptions.dart';

abstract class AuthRemoteDataSource {
  Future<firebase_auth.User> loginWithFirebase(String email, String password);
  Future<firebase_auth.User> registerWithFirebase(String email, String password, String name);
  Future<firebase_auth.User> loginWithGoogle();
  Future<String?> getFirebaseIdToken();
  Future<void> sendPasswordResetEmail(String email);
  Future<void> signOut();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final firebase_auth.FirebaseAuth firebaseAuth;
  final GoogleSignIn googleSignIn;

  AuthRemoteDataSourceImpl({
    required this.firebaseAuth,
    required this.googleSignIn,
  });

  @override
  Future<firebase_auth.User> loginWithFirebase(
    String email,
    String password,
  ) async {
    try {
      print('🔵 DEBUG Firebase - Iniciando login con email');
      
      final credential = await firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user == null) {
        throw AuthenticationException('No se pudo autenticar el usuario');
      }

      print('✅ Firebase - Login exitoso: ${credential.user!.uid}');
      return credential.user!;
    } on firebase_auth.FirebaseAuthException catch (e) {
      print('❌ Firebase Error: ${e.code} - ${e.message}');
      
      switch (e.code) {
        case 'user-not-found':
          throw AuthenticationException('Usuario no encontrado');
        case 'wrong-password':
          throw AuthenticationException('Contraseña incorrecta');
        case 'invalid-email':
          throw AuthenticationException('Email inválido');
        case 'user-disabled':
          throw AuthenticationException('Usuario deshabilitado');
        case 'too-many-requests':
          throw AuthenticationException('Demasiados intentos. Intenta más tarde');
        default:
          throw AuthenticationException(e.message ?? 'Error de autenticación');
      }
    } catch (e) {
      print('❌ ERROR inesperado en loginWithFirebase: $e');
      throw AuthenticationException('Error inesperado: $e');
    }
  }

  @override
  Future<firebase_auth.User> registerWithFirebase(
    String email,
    String password,
    String name,
  ) async {
    try {
      print('🔵 DEBUG Firebase - Iniciando registro con email');
      
      final credential = await firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user == null) {
        throw AuthenticationException('No se pudo crear el usuario');
      }

      // Actualizar displayName
      await credential.user!.updateDisplayName(name);
      await credential.user!.reload();
      
      final updatedUser = firebaseAuth.currentUser;
      if (updatedUser == null) {
        throw AuthenticationException('Error al actualizar perfil');
      }

      print('✅ Firebase - Registro exitoso: ${updatedUser.uid}');
      return updatedUser;
    } on firebase_auth.FirebaseAuthException catch (e) {
      print('❌ Firebase Error: ${e.code} - ${e.message}');
      
      switch (e.code) {
        case 'email-already-in-use':
          throw AuthenticationException('El email ya está registrado');
        case 'invalid-email':
          throw AuthenticationException('Email inválido');
        case 'weak-password':
          throw AuthenticationException('La contraseña es muy débil');
        case 'operation-not-allowed':
          throw AuthenticationException('Operación no permitida');
        default:
          throw AuthenticationException(e.message ?? 'Error al registrar');
      }
    } catch (e) {
      print('❌ ERROR inesperado en registerWithFirebase: $e');
      throw AuthenticationException('Error inesperado: $e');
    }
  }

  @override
  Future<firebase_auth.User> loginWithGoogle() async {
    try {
      print('🔵 DEBUG Firebase - Iniciando login con Google');
      
      // Trigger Google Sign In
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      
      if (googleUser == null) {
        throw AuthenticationException('Login con Google cancelado');
      }

      // Obtain auth details
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Create credential
      final credential = firebase_auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase
      final userCredential = await firebaseAuth.signInWithCredential(credential);

      if (userCredential.user == null) {
        throw AuthenticationException('No se pudo autenticar con Google');
      }

      print('✅ Firebase - Login con Google exitoso: ${userCredential.user!.uid}');
      return userCredential.user!;
    } on firebase_auth.FirebaseAuthException catch (e) {
      print('❌ Firebase Error: ${e.code} - ${e.message}');
      throw AuthenticationException(e.message ?? 'Error con Google Sign In');
    } catch (e) {
      print('❌ ERROR inesperado en loginWithGoogle: $e');
      if (e is AuthenticationException) rethrow;
      throw AuthenticationException('Error inesperado: $e');
    }
  }

  @override
  Future<String?> getFirebaseIdToken() async {
    try {
      final user = firebaseAuth.currentUser;
      if (user == null) {
        print('❌ No hay usuario autenticado en Firebase');
        return null;
      }

      final token = await user.getIdToken();
      print('✅ Token de Firebase obtenido: ${token?.substring(0, 20)}...');
      return token;
    } catch (e) {
      print('❌ ERROR al obtener token de Firebase: $e');
      return null;
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      print('🔵 DEBUG Firebase - Enviando email de recuperación');
      
      await firebaseAuth.sendPasswordResetEmail(email: email);
      
      print('✅ Email de recuperación enviado');
    } on firebase_auth.FirebaseAuthException catch (e) {
      print('❌ Firebase Error: ${e.code} - ${e.message}');
      
      switch (e.code) {
        case 'invalid-email':
          throw AuthenticationException('Email inválido');
        case 'user-not-found':
          throw AuthenticationException('Usuario no encontrado');
        default:
          throw AuthenticationException(e.message ?? 'Error al enviar email');
      }
    } catch (e) {
      print('❌ ERROR inesperado en sendPasswordResetEmail: $e');
      throw AuthenticationException('Error inesperado: $e');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      print('🔵 DEBUG Firebase - Cerrando sesión');
      
      await Future.wait([
        firebaseAuth.signOut(),
        googleSignIn.signOut(),
      ]);
      
      print('✅ Sesión cerrada en Firebase y Google');
    } catch (e) {
      print('❌ ERROR al cerrar sesión: $e');
      throw AuthenticationException('Error al cerrar sesión: $e');
    }
  }
}
