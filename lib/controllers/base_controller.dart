import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart'; // Though not directly used here, good to keep if snackbars are themed
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import '../modules/auth/controllers/auth_controller.dart';
import '../services/pre_app_services/network_service.dart';
import '../utils/utility.dart';
import '/services/secure_storage_service.dart'; // Correct path if needed


abstract class BaseController extends GetxController {
  final box = GetStorage();
  final vault = SecureStorageService();
  final NetworkService _networkService = Get.find<NetworkService>();

  // Common method to handle API responses
  void handleApiResponse(http.Response response, {String? successMessage}) {
    if (response.statusCode == 200 || response.statusCode == 201) {
      AppUtility.showSuccessSnackbar(message: successMessage ?? 'Operation successful');
    } else {

      try {
        var message = json.decode(response.body)["message"];
        AppUtility.showErrorSnackbar(
            message: message ?? 'Received status ${response.statusCode}');
      } catch (e) {
        AppUtility.showErrorSnackbar(message: 'Received status ${response.statusCode}');
      }
    }
  }

  // Common method to handle API errors (when an error is known)
  void handleApiError(http.Response response) {
    try {
      var message = json.decode(response.body)["message"];
      AppUtility.showErrorSnackbar(message: message ?? 'An error occurred');
    } catch (e) {
      AppUtility.showErrorSnackbar(
          message: 'An error occurred. Status: ${response.statusCode}');
    }
  }

  // Common method to handle generic errors (network issues, parsing errors before response object)
  void handleGenericError(dynamic error, {String? operation}) {
    String operationName = operation != null ? " during $operation" : "";
    if (kDebugMode) {
      print("Generic Error$operationName: ${error
        .toString()}");
    } // Log for debugging
    AppUtility.showErrorSnackbar(
        message: 'Something went wrong$operationName. Please try again.');
  }

  Future<Map<String, String>> _prepareHeaders(
      {Map<String, String>? customHeaders}) async {
    final defaultHeaders = {
      'Content-Type': 'application/json; charset=UTF-F8',
      'Accept': 'application/json',
    };

    String? token = await vault.readToken();
    if (token != null) {
      defaultHeaders['Authorization'] = 'Bearer $token';
    }

    if (customHeaders != null) {
      defaultHeaders.addAll(customHeaders);
    }
    return defaultHeaders;
  }

  Future<bool> _checkNetworkAndShowSnackbar() async {
    if (!_networkService.isConnected) {
      AppUtility.showErrorSnackbar(
          message: "No internet connection. Please check your network.");
      return false;
    }
    return true;
  }

  // Common method for making HTTP GET requests with error handling
  Future<http.Response?> makeGetRequest(String url,
      {Map<String, String>? headers}) async {
    if (!await _checkNetworkAndShowSnackbar()) return null; // Network Check

    final authController = Get.find<AuthController>();
    final isTokenValid = await authController.ensureTokenValidity();
    if (!isTokenValid) {
      AppUtility.showErrorSnackbar(message: "Session expired. Please log in again.");
      authController.logout(); // Explicitly log out if token is invalid
      return null;
    }

    try {
      // final preparedHeaders = await _prepareHeaders(customHeaders: headers);
      final response = await http.get(Uri.parse(url), headers: headers);
      _handleUnauthorizedResponse(response, authController); // Pass authController
      return response;
    } catch (e) {
      // Handle network errors without signing out
      if (e.toString().contains('SocketException') ||
          e.toString().contains('TimeoutException') ||
          e.toString().contains('HandshakeException') ||
          e.toString().contains('ClientException')) {
        AppUtility.showErrorSnackbar(message: "Network error. Please check your connection.");
        return null;
      }
      handleGenericError(e, operation: "GET request to $url");
      return null;
    }
  }

  // Common method for making HTTP POST requests with error handling
  Future<http.Response?> makePostRequest(String url, {Map<String, String>? headers, Object? body}) async {
    if (!await _checkNetworkAndShowSnackbar()) return null; // Network Check

    final authController = Get.find<AuthController>();
    final isTokenValid = await authController.ensureTokenValidity();
    if (!isTokenValid) {
      AppUtility.showErrorSnackbar(message: "Session expired. Please log in again.");
      authController.logout();
      return null;
    }

    try {
      // final preparedHeaders = await _prepareHeaders(customHeaders: headers);
      final response = await http.post(Uri.parse(url), headers: headers,
          body: json.encode(body)); // Ensure body is JSON encoded if Content-Type is json
      _handleUnauthorizedResponse(response, authController);
      return response;
    } catch (e) {
      // Handle network errors without signing out
      if (e.toString().contains('SocketException') ||
          e.toString().contains('TimeoutException') ||
          e.toString().contains('HandshakeException') ||
          e.toString().contains('ClientException')) {
        AppUtility.showErrorSnackbar(message: "Network error. Please check your connection.");
        return null;
      }
      handleGenericError(e, operation: "POST request to $url");
      return null;
    }
  }

  // Common method for making HTTP PUT requests with error handling
  Future<http.Response?> makePutRequest(String url,
      {Map<String, String>? headers, Object? body}) async {
    if (!await _checkNetworkAndShowSnackbar()) return null; // Network Check

    final authController = Get.find<AuthController>();
    final isTokenValid = await authController.ensureTokenValidity();
    if (!isTokenValid) {
      AppUtility.showErrorSnackbar(message: "Session expired. Please log in again.");
      authController.logout();
      return null;
    }

    try {
      // final preparedHeaders = await _prepareHeaders(customHeaders: headers);
      final response = await http.put(Uri.parse(url), headers: headers,
          body: json.encode(body)); // Ensure body is JSON encoded
      _handleUnauthorizedResponse(response, authController);
      return response;
    } catch (e) {
      // Handle network errors without signing out
      if (e.toString().contains('SocketException') ||
          e.toString().contains('TimeoutException') ||
          e.toString().contains('HandshakeException') ||
          e.toString().contains('ClientException')) {
        AppUtility.showErrorSnackbar(message: "Network error. Please check your connection.");
        return null;
      }
      handleGenericError(e, operation: "PUT request to $url");
      return null;
    }
  }

  // Common method for making HTTP DELETE requests with error handling
  Future<http.Response?> makeDeleteRequest(String url,
      {Map<String, String>? headers}) async {
    if (!await _checkNetworkAndShowSnackbar()) return null; // Network Check

    final authController = Get.find<AuthController>();
    final isTokenValid = await authController.ensureTokenValidity(); // CORRECTED
    if (!isTokenValid) {
      AppUtility.showErrorSnackbar(message: "Session expired. Please log in again.");
      authController.logout();
      return null;
    }

    try {
      // final preparedHeaders = await _prepareHeaders(customHeaders: headers);
      final response = await http.delete(Uri.parse(url), headers: headers);
      _handleUnauthorizedResponse(response, authController);
      return response;
    } catch (e) {
      // Handle network errors without signing out
      if (e.toString().contains('SocketException') ||
          e.toString().contains('TimeoutException') ||
          e.toString().contains('HandshakeException') ||
          e.toString().contains('ClientException')) {
        AppUtility.showErrorSnackbar(message: "Network error. Please check your connection.");
        return null;
      }
      handleGenericError(e, operation: "DELETE request to $url");
      return null;
    }
  }

  // Handle unauthorized responses by signing out the user
  void _handleUnauthorizedResponse(http.Response response,
      AuthController authController) {
    if (response.statusCode == 401) {
      // Only sign out on actual 401 unauthorized responses, not network errors
      authController.logout();
      AppUtility.showErrorSnackbar(message: "Unauthorized. Please log in again.");
    }
  }

  // Sign out method (delegates to AuthController)
  void signOut() {
    Get.find<AuthController>().logout();
  }
}