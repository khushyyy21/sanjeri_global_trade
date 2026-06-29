import 'package:flutter/material.dart';
import 'api_service.dart';
import 'theme.dart';

class AdminLoginDialog extends StatefulWidget {
  final VoidCallback onVerificationSuccess;

  const AdminLoginDialog({super.key, required this.onVerificationSuccess});

  @override
  State<AdminLoginDialog> createState() => _AdminLoginDialogState();
}

class _AdminLoginDialogState extends State<AdminLoginDialog> {
  final TextEditingController _pinController = TextEditingController();
  bool _isLoading = false;
  String _errorMessage = '';

  Future<void> _verifyPin() async {
    final String pin = _pinController.text.trim();
    if (pin.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await ApiService.verifyAdminPin(pin);
      if (response['status'] == 'success') {
        Navigator.of(context).pop(); // Close dialog
        widget.onVerificationSuccess(); // Trigger navigation
      } else {
        setState(() {
          _errorMessage = response['message'] ?? 'Incorrect PIN code.';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Network connection failed.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: AppTheme.black, width: 2.0),
        borderRadius: BorderRadius.zero,
      ),
      backgroundColor: AppTheme.white,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Container(
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.security, color: AppTheme.primaryGold, size: 28),
                  const SizedBox(width: 12),
                  Text(
                    "Admin Authorization",
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 18,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(color: AppTheme.black, thickness: 1.5),
              const SizedBox(height: 16),
              const Text(
                "Please enter the secure 4-digit Administrator PIN code to access dashboard.",
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 20),
              
              if (_errorMessage.isNotEmpty) ...[
                Text(
                  _errorMessage,
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
              ],

              TextFormField(
                controller: _pinController,
                obscureText: true,
                maxLength: 6,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 10),
                decoration: const InputDecoration(
                  counterText: "",
                  prefixIcon: null,
                  labelText: "Security PIN",
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
              const SizedBox(height: 24),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text("CANCEL", style: TextStyle(color: AppTheme.black)),
                  ),
                  const SizedBox(width: 8),
                  _isLoading
                      ? const CircularProgressIndicator(color: AppTheme.primaryGold)
                      : ElevatedButton(
                          onPressed: _verifyPin,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          child: const Text("VERIFY"),
                        ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
