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
  });

  factory TransitRouteModel.fromJson(Map<String, dynamic> json) {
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
    );
  }
}