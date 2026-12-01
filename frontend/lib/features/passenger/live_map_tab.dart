import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/socket_service.dart';
import '../../models/transit_models.dart';
import '../../widgets/raasta_widgets.dart';

class LiveMapTab extends StatefulWidget {
  final TransitRouteModel? activeRoute;
  const LiveMapTab({super.key, this.activeRoute});

  @override
  State<LiveMapTab> createState() => _LiveMapTabState();
}

class _LiveMapTabState extends State<LiveMapTab> {
  final _socketService = SocketService();
  Timer? _mockTimer;
  int _mockStep = 0;

  late LatLng _busPosition;
  String _busNumber = 'LHR-409';
  double _speedKmh = 31.0;

  List<LatLng> get _polylinePoints {
    final stops = widget.activeRoute?.stops ?? [];
    if (stops.length >= 2) {
      return stops.map((s) => LatLng(s.lat, s.lng)).toList();
    }
    return const [
      LatLng(31.4697, 74.2728),
      LatLng(31.4640, 74.2891),
      LatLng(31.4795, 74.3160),
      LatLng(31.5034, 74.3312),
      LatLng(31.5121, 74.3418),
    ];
  }

  @override
  void initState() {
    super.initState();
    _busPosition = _polylinePoints.first;

    if (ApiConstants.useMockData) {
      // Simulate smooth 3s bus telemetry movement along the route polyline
      _mockTimer = Timer.periodic(const Duration(seconds: 3), (_) {
        if (!mounted) return;
        setState(() {
          _mockStep = (_mockStep + 1) % _polylinePoints.length;
          _busPosition = _polylinePoints[_mockStep];
        });
      });
    } else {
      final routeId = widget.activeRoute?.id ?? 'r1';
      _socketService.connectAndWatchRoute(routeId);
      _socketService.locationStream.listen((event) {
        if (!mounted) return;
        setState(() {
          _busPosition = LatLng(event.lat, event.lng);
          _busNumber = event.busNumber;
          _speedKmh = event.speed;
        });
      });
    }
  }

  @override
  void dispose() {
    _mockTimer?.cancel();
    _socketService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final routeCode = widget.activeRoute?.code ?? 'C-1';
    final routeName = widget.activeRoute?.name ?? 'Johar Town – Liberty Corridor';

    return Stack(
      children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: _busPosition,
            initialZoom: 13.2,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.raastalink.app',
            ),
            PolylineLayer(
              polylines: [
                Polyline(
                  points: _polylinePoints,
                  strokeWidth: 5.0,
                  color: AppTheme.primaryTeal,
                ),
              ],
            ),
            MarkerLayer(
              markers: [
                // Stop Pins
                ..._polylinePoints.map(
                      (pt) => Marker(
                    point: pt,
                    width: 16,
                    height: 16,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppTheme.background,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.primaryTeal, width: 3),
                      ),
                    ),
                  ),
                ),
                // Live Moving Bus Marker
                Marker(
                  point: _busPosition,
                  width: 44,
                  height: 44,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.primaryTeal,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryTeal.withValues(alpha: 0.45),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.directions_bus_rounded, color: AppTheme.background, size: 24),
                  ),
                ),
              ],
            ),
          ],
        ),

        // Bottom Live Telemetry Card
        Positioned(
          left: 16,
          right: 16,
          bottom: 16,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.surfaceBorder),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryTeal,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        routeCode,
                        style: const TextStyle(color: AppTheme.background, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        routeName,
                        style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 14.5),
                      ),
                    ),
                    const StatusPill(text: 'LIVE • 3.0s', isLive: true),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Bus: $_busNumber', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12.5)),
                    Text(
                      'Speed: ${_speedKmh.toStringAsFixed(0)} km/h',
                      style: const TextStyle(color: AppTheme.primaryTeal, fontWeight: FontWeight.w700, fontSize: 12.5),
                    ),
                    const Text('OSM Live Feed', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12.5)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}