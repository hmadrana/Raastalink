import 'dart:async';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../constants/api_constants.dart';

class BusLocationEvent {
  final String routeId;
  final String busNumber;
  final double lat;
  final double lng;
  final double speed;

  BusLocationEvent({
    required this.routeId,
    required this.busNumber,
    required this.lat,
    required this.lng,
    required this.speed,
  });
}

class SocketService {
  io.Socket? _socket;
  final _locationController = StreamController<BusLocationEvent>.broadcast();

  Stream<BusLocationEvent> get locationStream => _locationController.stream;

  void connectAndWatchRoute(String routeId) {
    if (ApiConstants.useMockData) return;

    _socket = io.io(
      ApiConstants.socketUrl,
      io.OptionBuilder().setTransports(['websocket']).disableAutoConnect().build(),
    );
    _socket!.connect();

    _socket!.onConnect((_) {
      _socket!.emit('join:route', {'routeId': routeId});
    });

    _socket!.on('bus:location_update', (data) {
      if (data is Map) {
        _locationController.add(
          BusLocationEvent(
            routeId: data['routeId']?.toString() ?? routeId,
            busNumber: data['busNumber']?.toString() ?? 'LHR-409',
            lat: (data['lat'] as num).toDouble(),
            lng: (data['lng'] as num).toDouble(),
            speed: (data['speed'] as num?)?.toDouble() ?? 28.0,
          ),
        );
      }
    });
  }

  void emitDriverLocation(Map<String, dynamic> payload) {
    if (!ApiConstants.useMockData && _socket != null && _socket!.connected) {
      _socket!.emit('driver:location', payload);
    }
  }

  void dispose() {
    _socket?.dispose();
    _locationController.close();
  }
}