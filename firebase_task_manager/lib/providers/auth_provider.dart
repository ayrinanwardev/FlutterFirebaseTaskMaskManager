import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _service = AuthService();
  StreamSubscription<User?>? _subscription;
  User? user;
  bool isLoading = true;
  String? error;

  AuthProvider() {
    _subscription = _service.authStateChanges.listen((value) {
      user = value; isLoading = false; notifyListeners();
    }, onError: (e) { error = e.toString(); isLoading = false; notifyListeners(); });
  }

  Future<bool> signIn(String email, String password) => _run(() => _service.signIn(email, password));
  Future<bool> signUp(String email, String password) => _run(() => _service.signUp(email, password));
  Future<bool> googleSignIn() => _run(_service.signInWithGoogle);
  Future<bool> _run(Future<dynamic> Function() action) async {
    try { error = null; isLoading = true; notifyListeners(); await action(); return true; }
    on FirebaseAuthException catch (e) { error = e.message ?? e.code; return false; }
    catch (e) { error = e.toString(); return false; }
    finally { isLoading = false; notifyListeners(); }
  }
  Future<void> signOut() async { await _service.signOut(); }
  @override
  void dispose() { _subscription?.cancel(); super.dispose(); }
}
