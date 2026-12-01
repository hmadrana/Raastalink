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
      await Future.delayed(const Duration(milliseconds: 350));
      return [
        TransitRouteModel(
          id: 'r1',
          code: 'C-1',
          name: 'City Corridor Express',
          operatorName: 'Al-Buraq Transit',
          fare: 80,
          status: 'LIVE',
          etaMinutes: 3,
          boardedSeats: 16,
          totalSeats: 40,
        ),
        TransitRouteModel(
          id: 'r2',
          code: 'L-3',
          name: 'Canal Express Link',
          operatorName: 'MetroLink Lahore',
          fare: 100,
          status: 'LIVE',
          etaMinutes: 7,
          boardedSeats: 24,
          totalSeats: 40,
        ),
      ];
    }

    final res = await _dio.get('/routes', queryParameters: {
      if (origin != null && origin.isNotEmpty) 'origin': origin,
      if (destination != null && destination.isNotEmpty) 'destination': destination,
    });
    final list = res.data as List<dynamic>;
    return list.map((e) => TransitRouteModel.fromJson(e)).toList();
  }
}