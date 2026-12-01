import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/network/api_service.dart';
import '../../models/transit_models.dart';
import '../../widgets/raasta_widgets.dart';

class RoutePlannerTab extends StatefulWidget {
  final ValueChanged<TransitRouteModel> onTrackOnMap;
  const RoutePlannerTab({super.key, required this.onTrackOnMap});

  @override
  State<RoutePlannerTab> createState() => _RoutePlannerTabState();
}

class _RoutePlannerTabState extends State<RoutePlannerTab> {
  final _originController = TextEditingController();
  final _destController = TextEditingController();
  final _apiService = ApiService();

  List<TransitRouteModel> _routes = [];
  bool _loading = true;
  TransitRouteModel? _selectedRoute;

  @override
  void initState() {
    super.initState();
    _searchRoutes();
  }

  Future<void> _searchRoutes() async {
    setState(() => _loading = true);
    final results = await _apiService.fetchRoutes(
      origin: _originController.text.trim(),
      destination: _destController.text.trim(),
    );
    if (!mounted) return;
    setState(() {
      _routes = results;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedRoute != null) {
      return _RouteDetailView(
        route: _selectedRoute!,
        onBack: () => setState(() => _selectedRoute = null),
        onTrackOnMap: () => widget.onTrackOnMap(_selectedRoute!),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Plan Your Journey',
            style: TextStyle(color: AppTheme.textPrimary, fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          const Text(
            'Search multi-operator local routes & segment fares',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.surfaceBorder),
            ),
            child: Column(
              children: [
                TextField(
                  controller: _originController,
                  onChanged: (_) => _searchRoutes(),
                  style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                  decoration: const InputDecoration(
                    hintText: 'Origin stop (e.g. Expo Center, Thokar)',
                    prefixIcon: Icon(Icons.my_location_rounded, color: AppTheme.primaryTeal, size: 20),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _destController,
                  onChanged: (_) => _searchRoutes(),
                  style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                  decoration: const InputDecoration(
                    hintText: 'Destination stop (e.g. Kalma Chowk, Liberty)',
                    prefixIcon: Icon(Icons.location_on_rounded, color: AppTheme.warning, size: 20),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Available Routes (${_routes.length})',
            style: const TextStyle(color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryTeal))
                : ListView.separated(
              itemCount: _routes.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final r = _routes[i];
                final isLive = r.status == 'LIVE';
                return GestureDetector(
                  onTap: () => setState(() => _selectedRoute = r),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.surfaceBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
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
                                r.code,
                                style: const TextStyle(
                                  color: AppTheme.background,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                r.name,
                                style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            StatusPill(text: isLive ? 'LIVE' : 'Last-Known', isLive: isLive),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${r.operatorName} • ${r.stops.length} Stops • Fare Rs. ${r.fare}',
                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteDetailView extends StatelessWidget {
  final TransitRouteModel route;
  final VoidCallback onBack;
  final VoidCallback onTrackOnMap;

  const _RouteDetailView({
    required this.route,
    required this.onBack,
    required this.onTrackOnMap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back_rounded, color: AppTheme.textPrimary),
              ),
              Expanded(
                child: Text(
                  '${route.code} • ${route.name}',
                  style: const TextStyle(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Operator: ${route.operatorName}  |  Full Fare: Rs. ${route.fare}',
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: ListView.builder(
              itemCount: route.stops.length,
              itemBuilder: (context, index) {
                final stop = route.stops[index];
                final isLast = index == route.stops.length - 1;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: index == 0 ? AppTheme.primaryTeal : AppTheme.surface,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppTheme.primaryTeal, width: 2.5),
                          ),
                        ),
                        if (!isLast)
                          Container(width: 2, height: 38, color: AppTheme.primaryTeal.withValues(alpha: 0.4)),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              stop.name,
                              style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 14),
                            ),
                            Text(
                              'Rs. ${stop.segmentFare}',
                              style: const TextStyle(color: AppTheme.primaryTeal, fontWeight: FontWeight.w700, fontSize: 12.5),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          RaastaPrimaryButton(
            label: 'Track Live Bus on Map',
            icon: Icons.map_rounded,
            onPressed: onTrackOnMap,
          ),
        ],
      ),
    );
  }
}