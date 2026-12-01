import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/api_constants.dart';
import '../../models/transit_models.dart';

class ApiService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  ApiService() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.read(key: 'jwt_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
      ),
    );
  }

  Future<UserModel> login({
    required String identifier,
    required String password,
    String fallbackRole = 'passenger',
  }) async {
    if (ApiConstants.useMockData) {
      await Future.delayed(const Duration(milliseconds: 500));
      return UserModel(
        id: 'mock-user-1',
        name: 'Hammad',
        email: identifier,
        phone: '03001111111',
        role: fallbackRole,
      );
    }

    final res = await _dio.post('/auth/login', data: {
      'identifier': identifier,
      'password': password,
    });
    await _storage.write(key: 'jwt_token', value: res.data['token']);
    return UserModel.fromJson(res.data['user']);
  }

  Future<UserModel> register({
    required String name,
    required String email,
    required String phone,
    required String emergencyPhone,
    required String password,
  }) async {
    if (ApiConstants.useMockData) {
      await Future.delayed(const Duration(milliseconds: 500));
      return UserModel(
        id: 'mock-user-2',
        name: name,
        email: email,
        phone: phone,
        role: 'passenger',
      );
    }

    final res = await _dio.post('/auth/register', data: {
      'name': name,
      'email': email,
      'phone': phone,
      'emergencyPhone': emergencyPhone,
      'password': password,
      'role': 'passenger',
    });
    await _storage.write(key: 'jwt_token', value: res.data['token']);
    return UserModel.fromJson(res.data['user']);
  }

  Future<List<TransitRouteModel>> fetchRoutes({
    String? origin,
    String? destination,
  }) async {
    if (ApiConstants.useMockData) {
      await Future.delayed(const Duration(milliseconds: 300));
      final allMock = [
        TransitRouteModel(
          id: 'r1',
          code: 'C-1',
          name: 'Johar Town – Liberty Corridor',
          operatorName: 'Al-Buraq Transit',
          fare: 80,
          status: 'LIVE',
          etaMinutes: 3,
          boardedSeats: 16,
          totalSeats: 40,
          stops: [
            RouteStopModel(seq: 1, name: 'Expo Center Stop', lat: 31.4697, lng: 74.2728, segmentFare: 50),
            RouteStopModel(seq: 2, name: 'Johar Town G1 Market', lat: 31.4640, lng: 74.2891, segmentFare: 60),
            RouteStopModel(seq: 3, name: 'Model Town Link Road', lat: 31.4795, lng: 74.3160, segmentFare: 70),
            RouteStopModel(seq: 4, name: 'Kalma Chowk Station', lat: 31.5034, lng: 74.3312, segmentFare: 80),
            RouteStopModel(seq: 5, name: 'Liberty Market Terminal', lat: 31.5121, lng: 74.3418, segmentFare: 80),
          ],
        ),
        TransitRouteModel(
          id: 'r2',
          code: 'L-3',
          name: 'Canal Express Link',
          operatorName: 'MetroLink Lahore',
          fare: 100,
          status: 'LAST_KNOWN',
          etaMinutes: 8,
          boardedSeats: 24,
          totalSeats: 40,
          stops: [
            RouteStopModel(seq: 1, name: 'Thokar Niaz Baig', lat: 31.4720, lng: 74.2415, segmentFare: 50),
            RouteStopModel(seq: 2, name: 'Campus Bridge', lat: 31.4985, lng: 74.3040, segmentFare: 80),
            RouteStopModel(seq: 3, name: 'Mall Road Underpass', lat: 31.5546, lng: 74.3572, segmentFare: 100),
          ],
        ),
      ];

      return allMock.where((r) {
        final names = r.stops.map((s) => s.name.toLowerCase()).toList();
        final matchOrigin = origin == null || origin.isEmpty || names.any((n) => n.contains(origin.toLowerCase()));
        final matchDest = destination == null || destination.isEmpty || names.any((n) => n.contains(destination.toLowerCase()));
        return matchOrigin && matchDest;
      }).toList();
    }

    final res = await _dio.get('/routes', queryParameters: {
      if (origin != null && origin.isNotEmpty) 'origin': origin,
      if (destination != null && destination.isNotEmpty) 'destination': destination,
    });
    final list = res.data as List<dynamic>;
    return list.map((e) => TransitRouteModel.fromJson(e)).toList();
  }

  Future<String> startTrip({
    required String busId,
    required String routeId,
    String? driverId,
  }) async {
    if (ApiConstants.useMockData) {
      await Future.delayed(const Duration(milliseconds: 350));
      return 'TR-${DateTime.now().millisecondsSinceEpoch.toString().substring(9)}';
    }
    final res = await _dio.post('/trips/start', data: {
      'busId': busId,
      'routeId': routeId,
      'driverId': ?driverId,
    });
    return res.data['tripCode'] ?? res.data['tripId'] ?? 'TR-8804';
  }

  Future<void> endTrip(String tripId) async {
    if (ApiConstants.useMockData) {
      await Future.delayed(const Duration(milliseconds: 250));
      return;
    }
    await _dio.post('/trips/end', data: {'tripId': tripId});
  }

  Future<int> syncOfflineTelemetry({
    required String tripId,
    required List<dynamic> points,
  }) async {
    if (ApiConstants.useMockData) {
      await Future.delayed(const Duration(milliseconds: 400));
      return points.length;
    }
    final res = await _dio.post('/telemetry/sync', data: {
      'tripId': tripId,
      'points': points,
    });
    return res.data['syncedCount'] ?? points.length;
  }

  Future<void> createBus({
    required String busNumber,
    required String operatorName,
    required int capacity,
  }) async {
    if (ApiConstants.useMockData) {
      await Future.delayed(const Duration(milliseconds: 350));
      return;
    }
    await _dio.post('/buses', data: {
      'busNumber': busNumber,
      'operatorName': operatorName,
      'capacity': capacity,
    });
  }

  Future<void> createRoute({
    required String code,
    required String name,
    required String operatorName,
    required int fare,
  }) async {
    if (ApiConstants.useMockData) {
      await Future.delayed(const Duration(milliseconds: 350));
      return;
    }
    await _dio.post('/routes', data: {
      'code': code,
      'name': name,
      'operatorName': operatorName,
      'fare': fare,
      'stops': [
        {'seq': 1, 'name': 'Terminal Stop A', 'lat': 31.4697, 'lng': 74.2728, 'segmentFare': 50},
        {'seq': 2, 'name': 'Central Station B', 'lat': 31.5034, 'lng': 74.3312, 'segmentFare': fare},
      ],
    });
  }
}