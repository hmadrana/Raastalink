class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? 'Commuter',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      role: json['role'] ?? 'passenger',
    );
  }
}

class RouteStopModel {
  final int seq;
  final String name;
  final double lat;
  final double lng;
  final int segmentFare;

  RouteStopModel({
    required this.seq,
    required this.name,
    required this.lat,
    required this.lng,
    this.segmentFare = 50,
  });

  factory RouteStopModel.fromJson(Map<String, dynamic> json) {
    return RouteStopModel(
      seq: json['seq'] ?? 1,
      name: json['name'] ?? 'Stop',
      lat: (json['lat'] as num?)?.toDouble() ?? 31.4697,
      lng: (json['lng'] as num?)?.toDouble() ?? 74.2728,
      segmentFare: json['segmentFare'] ?? 50,
    );
  }
}

class TransitRouteModel {
  final String id;
  final String code;
  final String name;
  final String operatorName;
  final int fare;
  final String status;
  final int etaMinutes;
  final int boardedSeats;
  final int totalSeats;
  final List<RouteStopModel> stops;

  TransitRouteModel({
    required this.id,
    required this.code,
    required this.name,
    required this.operatorName,
    required this.fare,
    required this.status,
    this.etaMinutes = 3,
    this.boardedSeats = 16,
    this.totalSeats = 40,
    this.stops = const [],
  });

  factory TransitRouteModel.fromJson(Map<String, dynamic> json) {
    final rawStops = json['stops'] as List<dynamic>? ?? [];
    return TransitRouteModel(
      id: json['id'] ?? json['_id'] ?? '',
      code: json['code'] ?? 'C-1',
      name: json['name'] ?? 'City Corridor',
      operatorName: json['operatorName'] ?? 'Local Transit',
      fare: json['fare'] ?? 80,
      status: json['status'] ?? 'LIVE',
      etaMinutes: json['etaMinutes'] ?? 4,
      boardedSeats: json['boardedSeats'] ?? 16,
      totalSeats: json['totalSeats'] ?? 40,
      stops: rawStops.map((s) => RouteStopModel.fromJson(s)).toList(),
    );
  }
}