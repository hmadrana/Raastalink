import 'dart:async';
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

    final res = await _dio.post('/api/auth/login', data: {
      'identifier': identifier,
      'email': identifier,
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

    final res = await _dio.post('/api/auth/register', data: {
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

    final res = await _dio.get('/api/routes', queryParameters: {
      if (origin != null && origin.isNotEmpty) 'origin': origin,
      if (destination != null && destination.isNotEmpty) 'destination': destination,
    });
    final rawData = res.data;
    final List<dynamic> list = rawData is List
        ? rawData
        : (rawData['routes'] ?? rawData['data'] ?? []) as List<dynamic>;
    return list.map((e) => TransitRouteModel.fromJson(e)).toList();
  }

  Future<List<dynamic>> fetchBuses() async {
    if (ApiConstants.useMockData) {
      await Future.delayed(const Duration(milliseconds: 250));
      return [
        {
          'id': 'b1',
          'busNumber': 'LHR-409',
          'operatorName': 'Al-Buraq Transit',
          'capacity': 40,
          'status': 'active',
        },
      ];
    }

    final res = await _dio.get('/api/buses');
    final data = res.data;
    if (data is Map && data['buses'] is List) {
      return List<dynamic>.from(data['buses'] as List);
    }
    return [];
  }

  Future<String> startTripWithIds({
    required String busId,
    required String routeId,
    double? lat,
    double? lng,
  }) async {
    if (ApiConstants.useMockData) {
      await Future.delayed(const Duration(milliseconds: 350));
      return 'TR-${DateTime.now().millisecondsSinceEpoch.toString().substring(9)}';
    }

    final payload = <String, dynamic>{
      'busId': busId,
      'routeId': routeId,
    };
    if (lat != null) payload['lat'] = lat;
    if (lng != null) payload['lng'] = lng;

    final res = await _dio.post('/api/trips/start', data: payload);
    final data = res.data;
    if (data is Map && data['trip'] is Map) {
      final trip = data['trip'] as Map;
      return (trip['_id'] ?? trip['id'] ?? 'ACTIVE').toString();
    }
    return 'ACTIVE';
  }

  Future<void> endTripById({
    required String tripId,
    double? lat,
    double? lng,
  }) async {
    if (ApiConstants.useMockData) {
      await Future.delayed(const Duration(milliseconds: 250));
      return;
    }

    final payload = <String, dynamic>{
      'tripId': tripId,
    };
    if (lat != null) payload['lat'] = lat;
    if (lng != null) payload['lng'] = lng;

    await _dio.post('/api/trips/end', data: payload);
  }

  Future<String> startTrip({
    required String busId,
    required String routeId,
    String? driverId,
  }) async {
    return startTripWithIds(busId: busId, routeId: routeId);
  }

  Future<void> endTrip(String tripId) async {
    return endTripById(tripId: tripId);
  }

  Future<int> syncOfflineTelemetry({
    required String tripId,
    required List<dynamic> points,
  }) async {
    if (ApiConstants.useMockData) {
      await Future.delayed(const Duration(milliseconds: 400));
      return points.length;
    }
    final res = await _dio.post('/api/telemetry/sync', data: {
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
    await _dio.post('/api/buses', data: {
      'busNumber': busNumber,
      'registrationNumber': 'LEA-${DateTime.now().millisecondsSinceEpoch.toString().substring(9)}',
      'operatorName': operatorName,
      'capacity': capacity,
      'type': 'standard',
      'status': 'active',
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
    await _dio.post('/api/routes', data: {
      'code': code,
      'name': name,
      'fare': fare,
      'totalSeats': 40,
      'boardedSeats': 0,
      'etaMinutes': 5,
      'status': 'active',
      'stops': [
        {
          'seq': 1,
          'name': 'Thokar Niaz Baig',
          'lat': 31.4720,
          'lng': 74.2415,
          'segmentFare': 50,
        },
        {
          'seq': 2,
          'name': 'Campus Bridge Canal',
          'lat': 31.4985,
          'lng': 74.3040,
          'segmentFare': fare,
        },
      ],
    });
  }
}