import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cbbm/firebase_options.dart';
import 'dart:developer';

class AppUser {
  final String id;
  final String email;
  final String role;
  final String? name;
  final String? church;

  AppUser({
    required this.id,
    required this.email,
    required this.role,
    this.name,
    this.church,
  });
}

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<FirebaseAuth> _createSecondaryAuth() async {
    final secondaryApp = await Firebase.initializeApp(
      name: 'cbbm-user-management-${DateTime.now().microsecondsSinceEpoch}',
      options: DefaultFirebaseOptions.currentPlatform,
    );
    return FirebaseAuth.instanceFor(app: secondaryApp);
  }

  // Login with email and password
  Future<AppUser?> login(String email, String password) async {
    try {
      // Sign in with Firebase Auth
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;

      if (user != null) {
        // Get user data from Firestore
        DocumentSnapshot userDoc = await _firestore
            .collection('users')
            .doc(user.uid)
            .get();

        if (userDoc.exists) {
          final data = userDoc.data() as Map<String, dynamic>;
          return AppUser(
            id: user.uid,
            email: user.email!,
            role: data['role'] ?? 'user',
            name: data['name'],
            church: data['church'],
          );
        } else {
          // User exists in Auth but not in Firestore
          return AppUser(
            id: user.uid,
            email: user.email!,
            role: 'user',
            name: user.email!.split('@')[0],
            church: null,
          );
        }
      }
      return null;
    } on FirebaseAuthException catch (e) {
      log('AuthService login error: ${e.code} - ${e.message}');
      String message;
      switch (e.code) {
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          message = 'Correo electrónico o contraseña incorrectos.';
          break;
        case 'invalid-email':
          message = 'El formato del correo electrónico no es válido.';
          break;
        case 'user-disabled':
          message = 'Esta cuenta ha sido deshabilitada.';
          break;
        case 'api-key-not-valid':
        case 'api-key-not-valid.-please-pass-a-valid-api-key.':
          message = 'Error de configuración: API Key inválida. Ejecute flutterfire configure.';
          break;
        default:
          message = 'Error (${e.code}): ${e.message ?? "Error desconocido"}';
      }
      throw Exception(message);
    } catch (e) {
      log('AuthService login error: $e');
      throw Exception('Error inesperado: ${e.toString()}');
    }
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      log('AuthService reset password error: ${e.code} - ${e.message}');
      switch (e.code) {
        case 'invalid-email':
          throw Exception('El formato del correo electrónico no es válido.');
        case 'user-not-found':
          throw Exception('No existe una cuenta con ese correo.');
        default:
          throw Exception(
            'No fue posible enviar el correo de recuperación.',
          );
      }
    }
  }

  // Get current user
  Future<AppUser?> getCurrentUser() async {
    User? user = _auth.currentUser;
    if (user != null) {
      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(user.uid)
          .get();

      if (userDoc.exists) {
        final data = userDoc.data() as Map<String, dynamic>;
        return AppUser(
          id: user.uid,
          email: user.email!,
          role: data['role'] ?? 'user',
          name: data['name'],
          church: data['church'],
        );
      } else {
        // User exists in Auth but not in Firestore, return a default user
        // to maintain consistency with the login() method.
        return AppUser(
          id: user.uid,
          email: user.email!,
          role: 'user',
          name: user.email!.split('@')[0],
          church: null,
        );
      }
    }
    return null;
  }

  // Register new user (for admin use)
  Future<AppUser?> registerUser({
    required String email,
    required String password,
    required String role,
    String? name,
    String? church,
  }) async {
    FirebaseAuth? secondaryAuth;
    UserCredential? result;
    try {
      secondaryAuth = await _createSecondaryAuth();
      result = await secondaryAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;

      if (user != null) {
        // Save user data to Firestore
        await _firestore.collection('users').doc(user.uid).set({
          'email': email,
          'role': role,
          'name': name,
          'church': church,
          'createdAt': FieldValue.serverTimestamp(),
          'isActive': true,
        });

        return AppUser(
          id: user.uid,
          email: email,
          role: role,
          name: name,
          church: church,
        );
      }
      return null;
    } on FirebaseAuthException catch (e) {
      log('AuthService register error: ${e.code} - ${e.message}');
      String message;
      switch (e.code) {
        case 'email-already-in-use':
          message = 'El correo electrónico ya está registrado.';
          break;
        case 'invalid-email':
          message = 'El formato del correo electrónico no es válido.';
          break;
        case 'weak-password':
          message = 'La contraseña es demasiado débil.';
          break;
        default:
          message = 'Error de registro: ${e.message}';
      }
      throw Exception(message);
    } catch (e) {
      if (result?.user != null) {
        try {
          await result!.user!.delete();
        } catch (_) {}
      }
      log('AuthService register error: $e');
      throw Exception('Error de registro: ${e.toString()}');
    } finally {
      if (secondaryAuth != null) {
        await secondaryAuth.signOut();
        await secondaryAuth.app.delete();
      }
    }
  }

  // Update user profile
  Future<void> updateUserProfile({
    required String userId,
    String? name,
    String? church,
  }) async {
    await _firestore.collection('users').doc(userId).update({
      'name': name,
      'church': church,
    });
  }
}
