import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  final _secureStorage = const FlutterSecureStorage();

  // Write data to secure storage
  Future<void> write(String key, String value) async {
    await _secureStorage.write(key: key, value: value);
  }

  // Read data from secure storage
  Future<String?> asyncRead(String key) async {
    return await _secureStorage.read(key: key);
  }

  Future<String?> readToken() async {
    return await asyncRead('token');
  }

  String? read(String key){
    String? keyHolder;
     asyncRead(key).then((c) {
       return keyHolder = c.toString();
     });
     return keyHolder;
  }
  // Delete data from secure storage
  Future<void> remove(String key) async {
    await _secureStorage.delete(key: key);
  }

  // Delete all data from secure storage
  Future<void> erase() async {
    await _secureStorage.deleteAll();
  }

  void initializeCertificates() async {
    // Read certificates from assets (only for initial setup)
    final clientCert = await rootBundle.load('assets/certificates/campusassistant-client.crt');
    final clientKey = await rootBundle.load('assets/certificates/campusassistant-client.key');
    // Load the CA certificate
    final caCert = await rootBundle.load('assets/certificates/ca.crt');

    // Convert bytes to base64 strings
    await _secureStorage.write(
        key: 'clientCert',
        value: base64Encode(clientCert.buffer.asUint8List())
    );
    await _secureStorage.write(
        key: 'clientKey',
        value: base64Encode(clientKey.buffer.asUint8List())
    );
    await _secureStorage.write(
        key: 'caCert',
        value: base64Encode(caCert.buffer.asUint8List())
    );
  }
}