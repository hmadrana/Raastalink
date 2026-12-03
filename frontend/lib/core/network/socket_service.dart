import 'dart:async';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../constants/api_constants.dart';

class BusLocationEvent {
  final String routeId;
  final String busId;
  final String busNumber;
  final double lat;
  final double lng;
  final double speed;
  final double heading;

  BusLocationEvent({
    required this.routeId,
    required this.busId,
    required this.busNumber,
    required this.lat,
    required this.lng,
    required this.speed,
    required this.heading,
  });
}

class SocketService {
  io.Socket? _socket;
  final _locationController = StreamController<BusLocationEvent>.broadcast();

  Stream<BusLocationEvent> get locationStream => _locationController.stream;

  void _initSocket() {
    if (_socket != null) return;

    _socket = io.io(
      ApiConstants.socketUrl,
      io.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .disableAutoConnect()
          .build(),
    );
    _socket!.connect();

    _socket!.on('bus:live_location', (data) {
      if (data is Map) {
        _locationController.add(
          BusLocationEvent(
            routeId: data['routeId']?.toString() ?? 'C-1',
            busId: data['busId']?.toString() ?? 'LHR-409',
            busNumber: data['busNumber']?.toString() ?? data['busId']?.toString() ?? 'LHR-409',
            lat: (data['lat'] as num).toDouble(),
            lng: (data['lng'] as num).toDouble(),
            speed: (data['speed'] as num?)?.toDouble() ?? 28.0,
            heading: (data['heading'] as num?)?.toDouble() ?? 0.0,
          ),
        );
      }
    });
  }

  void connectAndWatchRoute(String routeId) {
    if (ApiConstants.useMockData) return;
    _initSocket();

    _socket!.onConnect((_) {
      _socket!.emit('join:route', {'routeId': routeId});
    });
  }

  void emitDriverLocation(Map<String, dynamic> payload) {
    if (ApiConstants.useMockData) return;
    _initSocket();

    if (_socket != null && _socket!.connected) {
      _socket!.emit('driver:location_update', {
        'tripId': payload['tripId'],
        'busId': payload['busId'] ?? 'LHR-409',
        'lat': payload['lat'],
        'lng': payload['lng'],
        'speed': payload['speed'] ?? 30.0,
        'heading': payload['heading'] ?? 0.0,
      });
    }
  }

  void dispose() {
    _socket?.dispose();
    _socket = null;
    _locationController.close();
  }
}