import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:serenity_technologies/controllers/base_controller.dart';

class AuthController extends BaseController {
  RxBool _isLoading = false.obs;
  RxBool _isTokenValid = false.obs;
  bool get isTokenValid => _isTokenValid.value;

  bool get isLoading => _isLoading.value;

  set setLoading(bool newState) {
    _isLoading.value = newState;
  }

  Future<bool> validateToken() async {
    try {
      String? token = await vault.readToken();
      if (token == null) {
        _isTokenValid.value = false;
        return false;
      }

      Map<String, String> headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      };
      final response = await http.get(
        Uri.parse('your-endpoint/user/validate-token'), // Common endpoint to validate token
        headers: headers,
      );

      if (response.statusCode == 200) {
        _isTokenValid.value = true;
        return true;
      } else {
        _isTokenValid.value = false;
        // If token is invalid, sign out the user
        if (response.statusCode == 401) {
          logout();
        }
        return false;
      }
    } catch (e) {
      // Handle network errors without signing out
      if (e.toString().contains('SocketException') || e.toString().contains('Network')) {
        // Keep current token validity state on network errors
        debugPrint('Network error during token validation: $e');
        return _isTokenValid.value; // Return current state
      }
      _isTokenValid.value = false;
      debugPrint('Token validation error: $e');
      return false;
    }
  }

  /// Ensures token is valid before proceeding with other requests
  Future<bool> ensureTokenValidity() async {
    if (!isTokenValid) {
      final isValid = await validateToken();
      if (!isValid) {
        logout();
        return false;
      }
    }
    return true;
  }

  Future<void> logout() async {}
}