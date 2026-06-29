import 'package:flutter/material.dart';
import 'api_service.dart';
import 'firebase_service.dart';
import 'models.dart';
import 'theme.dart';

class AuthPage extends StatefulWidget {
  final Function(UserModel) onLoginSuccess;
  
  const AuthPage({super.key, required this.onLoginSuccess});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isLoginTab = true;
  final _formKey = GlobalKey<FormState>();

  // Text Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  String _errorMessage = '';

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final String name = _nameController.text.trim();
    final String phone = _phoneController.text.trim();
    final String email = _emailController.text.trim();
    final String password = _passwordController.text;

    try {
      if (isLoginTab) {
        // --- LOGIN FLOW ---
        // Try Firebase first if active
        if (FirebaseService.isFirebaseInitialized) {
          try {
            await FirebaseService.loginWithFirebase(email, password);
          } catch (e) {
            debugPrint("Firebase auth failed, trying local DB fallback...");
          }
        }

        // Always check against local XAMPP MySQL database
        final response = await ApiService.login(email, password);
        if (response['status'] == 'success') {
          final user = UserModel.fromJson(response['user']);
          widget.onLoginSuccess(user);
        } else {
          setState(() {
            _errorMessage = response['message'] ?? 'Invalid email or password.';
          });
        }
      } else {
        // --- SIGNUP FLOW ---
        // Try registering in Firebase first if active
        if (FirebaseService.isFirebaseInitialized) {
          try {
            await FirebaseService.signupWithFirebase(email, password);
          } catch (e) {
            debugPrint("Firebase registration warning: $e");
          }
        }

        // Register in XAMPP MySQL database
        final response = await ApiService.signup(name, phone, email, password);
        if (response['status'] == 'success') {
          // Auto login after successful signup
          final user = UserModel.fromJson(response['user']);
          widget.onLoginSuccess(user);
        } else {
          setState(() {
            _errorMessage = response['message'] ?? 'Signup failed.';
          });
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'An unexpected error occurred. Please try again.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 420),
            decoration: AppTheme.goldenCardDecoration(),
            padding: const EdgeInsets.all(32.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // App Branding Logo
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryGold,
                          border: AppTheme.getBorder(),
                        ),
                        child: const Icon(
                          Icons.language,
                          size: 32,
                          color: AppTheme.black,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "SANJERI",
                              style: textTheme.headlineMedium?.copyWith(
                                fontSize: 24,
                                letterSpacing: 2,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const Text(
                              "GLOBAL TRADE",
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.darkGold,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 3,
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Tabs
                  Container(
                    decoration: BoxDecoration(
                      border: AppTheme.getBorder(),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                isLoginTab = true;
                                _errorMessage = '';
                              });
                            },
                            child: Container(
                              alignment: Alignment.center,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              color: isLoginTab ? AppTheme.primaryGold : AppTheme.white,
                              child: Text(
                                "LOGIN",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.black,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Container(width: 1.5, height: 48, color: AppTheme.black),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                isLoginTab = false;
                                _errorMessage = '';
                              });
                            },
                            child: Container(
                              alignment: Alignment.center,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              color: !isLoginTab ? AppTheme.primaryGold : AppTheme.white,
                              child: Text(
                                "SIGNUP",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.black,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  if (_errorMessage.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        border: Border.all(color: Colors.red, width: 1.5),
                      ),
                      child: Text(
                        _errorMessage,
                        style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Form Fields
                  if (!isLoginTab) ...[
                    // Name field for signup
                    TextFormField(
                      controller: _nameController,
                      keyboardType: TextInputType.name,
                      decoration: const InputDecoration(
                        labelText: "Full Name",
                        prefixIcon: Icon(Icons.person_outline, color: AppTheme.black),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) return "Please enter your name";
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Phone field for signup
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: "Phone Number",
                        prefixIcon: Icon(Icons.phone_outlined, color: AppTheme.black),
                        hintText: "10-digit number",
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) return "Please enter phone number";
                        if (!RegExp(r'^[0-9]{10}$').hasMatch(val.trim())) {
                          return "Enter exactly 10 digits mobile number";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Email
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: "Email Address",
                      prefixIcon: Icon(Icons.email_outlined, color: AppTheme.black),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return "Please enter email";
                      if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(val.trim())) {
                        return "Please enter a valid email";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Password
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: "Password",
                      prefixIcon: Icon(Icons.lock_outline, color: AppTheme.black),
                    ),
                    validator: (val) {
                      if (val == null || val.isEmpty) return "Please enter password";
                      if (val.length < 6) return "Password must be at least 6 characters";
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // Action Button
                  _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(color: AppTheme.primaryGold),
                        )
                      : ElevatedButton(
                          onPressed: _submitForm,
                          child: Text(isLoginTab ? "SIGN IN" : "CREATE ACCOUNT"),
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
