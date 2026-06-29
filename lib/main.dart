import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_service.dart';
import 'models.dart';
import 'theme.dart';
import 'auth_page.dart';
import 'home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase (will gracefully print warning and skip if config files are missing)
  await FirebaseService.initialize();
  
  runApp(const SanjeriGlobalTradeApp());
}

class SanjeriGlobalTradeApp extends StatefulWidget {
  const SanjeriGlobalTradeApp({super.key});

  @override
  State<SanjeriGlobalTradeApp> createState() => _SanjeriGlobalTradeAppState();
}

class _SanjeriGlobalTradeAppState extends State<SanjeriGlobalTradeApp> {
  UserModel? _currentUser;
  bool _checkingSession = true;

  @override
  void initState() {
    super.initState();
    _checkActiveSession();
  }

  // Load cached user details from Shared Preferences
  Future<void> _checkActiveSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? userJson = prefs.getString('user_session');
      if (userJson != null) {
        setState(() {
          _currentUser = UserModel.fromJson(jsonDecode(userJson));
        });
      }
    } catch (e) {
      debugPrint("Error reading session: $e");
    } finally {
      setState(() {
        _checkingSession = false;
      });
    }
  }

  // Set user session and cache it locally
  Future<void> _handleLoginSuccess(UserModel user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_session', jsonEncode(user.toJson()));
      setState(() {
        _currentUser = user;
      });
    } catch (e) {
      debugPrint("Error writing session: $e");
    }
  }

  // Clear user session and logout
  Future<void> _handleSignOut() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_session');
      await FirebaseService.signOut();
      setState(() {
        _currentUser = null;
      });
    } catch (e) {
      debugPrint("Error clearing session: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sanjeri Global Trade',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: _checkingSession
          ? const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: AppTheme.primaryGold),
              ),
            )
          : _currentUser == null
              ? AuthPage(onLoginSuccess: _handleLoginSuccess)
              : HomePage(
                  currentUser: _currentUser!,
                  onSignOut: _handleSignOut,
                ),
    );
  }
}
