import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:serenity_technologies/utils/utility.dart';

class NetworkService {
  NetworkService._internal();
  static final NetworkService _instance = NetworkService._internal();

  final _connectivity = Connectivity();
  var isConnected = false;
  var isInitialized = false;
  // Change the type of _streamSubscription
  StreamSubscription<List<ConnectivityResult>>? _streamSubscription;
  final StreamController<bool> _connectionStatusController = StreamController<bool>.broadcast();

  //getters
  Stream<bool> get connectionStatus => _connectionStatusController.stream.asBroadcastStream();
  static NetworkService get instance => _instance;

  void close() {
    _streamSubscription?.cancel();
    _connectionStatusController.close();
    isInitialized = false;
  }

  Future<void> initialize() async {
    AppUtility.log('NetworkController Initializing');

    if (isInitialized) {
      AppUtility.log('NetworkController Already Initialized');
      return;
    }

    _checkForInternetConnectivity();
    // It's good practice to also check the initial state
    // as onConnectivityChanged only fires on changes.
    final initialConnection = await _connectivity.checkConnectivity();
    _updateConnectionStatus(initialConnection);

    AppUtility.log('NetworkController Initialized');
    isInitialized = true; // Make sure to set this
  }

  void _checkForInternetConnectivity() {
    _streamSubscription = _connectivity.onConnectivityChanged.listen((List<ConnectivityResult> results) {
      _updateConnectionStatus(results);
    });
  }

  // Helper method to update connection status based on the list of results
  void _updateConnectionStatus(List<ConnectivityResult> results) {
    // You can define your own logic here.
    // For example, consider connected if any of the results is not none.
    // Or specifically check for mobile or wifi.
    if (results.contains(ConnectivityResult.mobile) || results.contains(ConnectivityResult.wifi)) {
      if (!isConnected) { // Only update if status changed
        isConnected = true;
        _connectionStatusController.add(true);
        AppUtility.log('Internet Connection Available');
      }
    } else if (results.contains(ConnectivityResult.none) && results.length == 1) {
      // Only consider disconnected if 'none' is the *only* result
      if (isConnected) { // Only update if status changed
        isConnected = false;
        _connectionStatusController.add(false);
        AppUtility.log('No Internet Connection');
      }
    } else {
      // Handle other cases like bluetooth, ethernet, vpn etc.
      // For this example, we'll assume if it's not mobile or wifi,
      // and not just 'none', it might still be some form of connection
      // or a state you want to specifically handle.
      // If you want to be strict and only count mobile/wifi:
      if (isConnected) {
        isConnected = false;
        _connectionStatusController.add(false);
        AppUtility.log('Internet Connection Lost (not mobile or wifi)');
      }
    }
  }
}