import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final _connectivity = Connectivity();

  /// Cek status saat ini (sekali).
  Future<bool> isConnected() async =>
      _isOnline(await _connectivity.checkConnectivity());

  /// Stream perubahan status (realtime).
  Stream<bool> get onConnectivityChanged =>
      _connectivity.onConnectivityChanged.map(_isOnline);

  bool _isOnline(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);
}