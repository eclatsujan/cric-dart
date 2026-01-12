import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

class AuthService extends ChangeNotifier {
  bool _isAuthenticated = false;
  String? _phoneNumber;
  String? _generatedOtp;

  bool get isAuthenticated => _isAuthenticated;
  String? get phoneNumber => _phoneNumber;

  AuthService() {
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _isAuthenticated = prefs.getBool('isAuthenticated') ?? false;
    _phoneNumber = prefs.getString('phoneNumber');
    notifyListeners();
  }

  // Generate and send OTP
  Future<bool> sendOtp(String phoneNumber) async {
    try {
      // Simulate OTP generation (in production, this would be server-side)
      _generatedOtp = _generateOtp();
      _phoneNumber = phoneNumber;
      
      // In production, send OTP via SMS API
      debugPrint('Generated OTP: $_generatedOtp for $phoneNumber');
      
      return true;
    } catch (e) {
      debugPrint('Error sending OTP: $e');
      return false;
    }
  }

  // Verify OTP
  Future<bool> verifyOtp(String otp) async {
    try {
      if (otp == _generatedOtp) {
        _isAuthenticated = true;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isAuthenticated', true);
        await prefs.setString('phoneNumber', _phoneNumber ?? '');
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error verifying OTP: $e');
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    _isAuthenticated = false;
    _phoneNumber = null;
    _generatedOtp = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }

  String _generateOtp() {
    final random = Random();
    return (100000 + random.nextInt(900000)).toString();
  }
}
