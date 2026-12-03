import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/network/api_service.dart';
import '../../core/network/socket_service.dart';
import '../../models/transit_models.dart';
import '../../widgets/raasta_widgets.dart';
import '../auth/login_screen.dart';

class DriverShell extends StatefulWidget {
  const DriverShell({super.key});

  @override
  State<DriverShell> createState() => _DriverShellState();
}

class _DriverShellState extends State<DriverShell> {
  final _apiService = ApiService();
  final _socketService = SocketService();

  bool _isTripActive = false;
  bool _isLoading = false;
  bool _isOfflineSimulated = false;
  String? _activeTripCode;

  TransitRouteModel? _assignedRoute;
  String? _assignedBusId;
  String _assignedBusNumber = 'LHR-409';
  String _assignedOperator = 'Operator Test';
  int _assignedCapacity = 40;

  Timer? _gpsTimer;
  double _lat = 31.4697;
  double _lng = 74.2728;
  final List<dynamic> _offlineQueue = [];

  @override
  void initState() {
    super.initState();
    _loadAssignedFleetAndRoute();
  }

  Future<void> _loadAssignedFleetAndRoute() async {
    try {
      final routes = await _apiService.fetchRoutes();
      final buses = await _apiService.fetchBuses();

      if (!mounted) return;

      TransitRouteModel? matchedRoute;
      Map? matchedBus;

      for (final rawBus in buses) {
        if (rawBus is! Map) continue;
        final busOp = (rawBus['operatorName'] ?? '').toString().trim().toLowerCase();
        for (final route in routes) {
          if (route.operatorName.trim().toLowerCase() == busOp) {
            matchedBus = rawBus;
            matchedRoute = route;
            break;
          }
        }
        if (matchedBus != null) break;
      }

      matchedRoute ??= routes.isNotEmpty ? routes.first : null;
      if (matchedBus == null && buses.isNotEmpty && buses.first is Map) {
        matchedBus = buses.first as Map;
      }

      setState(() {
        if (matchedRoute != null) _assignedRoute = matchedRoute;
        if (matchedBus != null) {
          _assignedBusId = (matchedBus['id'] ?? matchedBus['_id'])?.toString();
          _assignedBusNumber = (matchedBus['busNumber'] ?? 'LHR-409').toString();
          _assignedOperator = (matchedBus['operatorName'] ?? 'Operator Test').toString();
          _assignedCapacity = int.tryParse((matchedBus['capacity'] ?? 40).toString()) ?? 40;
        }
      });
    } catch (_) {}
  }

  void _startGpsLoop() {
    _gpsTimer?.cancel();
    _gpsTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted || !_isTripActive) return;
      setState(() {
        _lat += 0.0004;
        _lng += 0.0005;
      });

      final point = {
        'tripId': _activeTripCode,
        'routeId': _assignedRoute?.id,
        'busNumber': _assignedBusNumber,
        'routeCode': _assignedRoute?.code ?? 'C-1',
        'lat': _lat,
        'lng': _lng,
        'speed': 32.0,
        'timestamp': DateTime.now().toUtc().toIso8601String(),
      };

      if (_isOfflineSimulated) {
        setState(() => _offlineQueue.add(point));
      } else {
        _socketService.emitDriverLocation(point);
      }
    });
  }

  Future<void> _toggleTrip() async {
    setState(() => _isLoading = true);
    try {
      if (!_isTripActive) {
        if (_assignedBusId == null || _assignedRoute == null) {
          await _loadAssignedFleetAndRoute();
        }

        if (_assignedBusId == null || _assignedRoute == null) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: AppTheme.danger,
              content: Text('No registered bus & route pair found in MongoDB. Register a bus in Operator Portal first.'),
            ),
          );
          return;
        }

        final tripId = await _apiService.startTripWithIds(
          busId: _assignedBusId!,
          routeId: _assignedRoute!.id,
          lat: _lat,
          lng: _lng,
        );

        if (!mounted) return;
        setState(() {
          _isTripActive = true;
          _activeTripCode = tripId;
        });
        _startGpsLoop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.primaryTeal,
            content: Text(
              'Active trip started on $_assignedBusNumber! Streaming GPS...',
              style: const TextStyle(color: AppTheme.background, fontWeight: FontWeight.w700),
            ),
          ),
        );
      } else {
        _gpsTimer?.cancel();
        if (_activeTripCode != null) {
          await _apiService.endTripById(
            tripId: _activeTripCode!,
            lat: _lat,
            lng: _lng,
          );
        }
        if (!mounted) return;
        setState(() {
          _isTripActive = false;
          _activeTripCode = null;
          _offlineQueue.clear();
          _isOfflineSimulated = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Trip ended and telemetry stopped.')),
        );
      }
    } on DioException catch (e) {
      if (!mounted) return;
      final serverMsg = e.response?.data ?? e.message;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.danger,
          content: Text('Trip error (${e.response?.statusCode}): $serverMsg'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.danger,
          content: Text('Failed to toggle trip: $e'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleConnectionAndFlush() async {
    setState(() => _isOfflineSimulated = !_isOfflineSimulated);
    if (!_isOfflineSimulated && _offlineQueue.isNotEmpty && _activeTripCode != null) {
      try {
        final count = await _apiService.syncOfflineTelemetry(
          tripId: _activeTripCode!,
          points: List<dynamic>.from(_offlineQueue),
        );
        if (!mounted) return;
        setState(() => _offlineQueue.clear());
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.primaryTeal,
            content: Text(
              'Reconnected! Flushed $count queued GPS packets to server.',
              style: const TextStyle(color: AppTheme.background, fontWeight: FontWeight.w700),
            ),
          ),
        );
      } on DioException catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sync failed (${e.response?.statusCode}): ${e.response?.data ?? e.message}')),
        );
      }
    }
  }

  @override
  void dispose() {
    _gpsTimer?.cancel();
    _socketService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final routeTitle = _assignedRoute != null
        ? 'Route ${_assignedRoute!.code} • ${_assignedRoute!.name}'
        : 'Route C-1 • Johar Town – Liberty Corridor';

    final tripId = _activeTripCode ?? 'LIVE';
    final shortTripBadge = tripId.length > 6
        ? tripId.substring(tripId.length - 6).toUpperCase()
        : tripId;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        elevation: 0,
        title: const Text(
          'Driver Telemetry Portal',
          style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w800, fontSize: 18),
        ),
        actions: [
          IconButton(
            tooltip: 'Sign Out',
            icon: const Icon(Icons.logout_rounded, color: AppTheme.textSecondary),
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppTheme.surfaceBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Assigned Fleet: $_assignedBusNumber',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w800, fontSize: 17),
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusPill(
                          text: _isTripActive ? 'ACTIVE ($shortTripBadge)' : 'STANDBY',
                          isLive: _isTripActive,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      routeTitle,
                      style: const TextStyle(color: AppTheme.primaryTeal, fontWeight: FontWeight.w600, fontSize: 13.5),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Operator: $_assignedOperator • Capacity: $_assignedCapacity Seats',
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: _isOfflineSimulated
                        ? AppTheme.warning.withValues(alpha: 0.6)
                        : AppTheme.surfaceBorder,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Telemetry Stream (3.0s Interval)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 15),
                          ),
                        ),
                        Icon(
                          _isOfflineSimulated ? Icons.cloud_off_rounded : Icons.wifi_tethering_rounded,
                          color: _isOfflineSimulated ? AppTheme.warning : AppTheme.primaryTeal,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Coordinates: ${_lat.toStringAsFixed(4)}° N, ${_lng.toStringAsFixed(4)}° E',
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _isOfflineSimulated
                          ? 'Cellular Drop Handled — SQLite Queued: ${_offlineQueue.length} points'
                          : 'Network Online — Streaming Direct via Socket.IO',
                      style: TextStyle(
                        color: _isOfflineSimulated ? AppTheme.warning : AppTheme.primaryTeal,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    if (_isTripActive) ...[
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        onPressed: _toggleConnectionAndFlush,
                        icon: Icon(
                          _isOfflineSimulated ? Icons.sync_rounded : Icons.signal_cellular_off_rounded,
                          size: 18,
                          color: AppTheme.warning,
                        ),
                        label: Text(
                          _isOfflineSimulated
                              ? 'Reconnect & Flush SQLite Queue (${_offlineQueue.length})'
                              : 'Simulate Cellular Drop (Test Offline Queue)',
                          style: const TextStyle(color: AppTheme.warning, fontWeight: FontWeight.w600, fontSize: 12.5),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: AppTheme.warning.withValues(alpha: 0.5)),
                          minimumSize: const Size(double.infinity, 44),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 28),
              if (!_isTripActive)
                RaastaPrimaryButton(
                  label: 'Start Active Trip & Share GPS',
                  icon: Icons.play_arrow_rounded,
                  isLoading: _isLoading,
                  onPressed: _toggleTrip,
                )
              else
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _toggleTrip,
                  icon: const Icon(Icons.stop_circle_outlined, color: Colors.white),
                  label: const Text(
                    'End Trip & Stop Telemetry',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.danger,
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}