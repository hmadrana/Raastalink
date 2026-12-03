import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/network/api_service.dart';
import '../../models/transit_models.dart';
import '../../widgets/raasta_widgets.dart';
import '../auth/login_screen.dart';

class OperatorPortalScreen extends StatefulWidget {
  const OperatorPortalScreen({super.key});

  @override
  State<OperatorPortalScreen> createState() => _OperatorPortalScreenState();
}

class _OperatorPortalScreenState extends State<OperatorPortalScreen> {
  final _apiService = ApiService();

  // Bus form controllers
  final _busNumberController = TextEditingController();
  final _busOperatorController = TextEditingController(text: 'Operator Test');
  final _busCapacityController = TextEditingController(text: '40');

  // Route form controllers
  final _routeCodeController = TextEditingController();
  final _routeNameController = TextEditingController();
  final _routeOperatorController = TextEditingController(text: 'Operator Test');
  final _routeFareController = TextEditingController(text: '80');

  List<TransitRouteModel> _routes = [];
  bool _isLoadingRoutes = true;
  bool _isSubmittingBus = false;
  bool _isSubmittingRoute = false;

  @override
  void initState() {
    super.initState();
    _loadRoutes();
  }

  @override
  void dispose() {
    _busNumberController.dispose();
    _busOperatorController.dispose();
    _busCapacityController.dispose();
    _routeCodeController.dispose();
    _routeNameController.dispose();
    _routeOperatorController.dispose();
    _routeFareController.dispose();
    super.dispose();
  }

  Future<void> _loadRoutes() async {
    setState(() => _isLoadingRoutes = true);
    try {
      final fetched = await _apiService.fetchRoutes();
      if (!mounted) return;
      setState(() {
        _routes = fetched;
        _isLoadingRoutes = false;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingRoutes = false);
      final serverMsg = e.response?.data ?? e.message;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load routes (${e.response?.statusCode}): $serverMsg')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingRoutes = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load routes: $e')),
      );
    }
  }

  Future<void> _handleAddBus() async {
    final busNumber = _busNumberController.text.trim();
    if (busNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a bus number (e.g., LHR-512)')),
      );
      return;
    }

    setState(() => _isSubmittingBus = true);
    try {
      await _apiService.createBus(
        busNumber: busNumber,
        operatorName: _busOperatorController.text.trim(),
        capacity: int.tryParse(_busCapacityController.text.trim()) ?? 40,
      );
      if (!mounted) return;
      _busNumberController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.primaryTeal,
          content: Text(
            'Bus $busNumber registered in MongoDB!',
            style: const TextStyle(color: AppTheme.background, fontWeight: FontWeight.w700),
          ),
        ),
      );
    } on DioException catch (e) {
      if (!mounted) return;
      final serverMsg = e.response?.data ?? e.message;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Server error (${e.response?.statusCode}): $serverMsg')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error adding bus: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSubmittingBus = false);
    }
  }

  Future<void> _handleAddRoute() async {
    final code = _routeCodeController.text.trim();
    final name = _routeNameController.text.trim();
    if (code.isEmpty || name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter both Route Code and Corridor Name')),
      );
      return;
    }

    setState(() => _isSubmittingRoute = true);
    try {
      await _apiService.createRoute(
        code: code,
        name: name,
        operatorName: _routeOperatorController.text.trim(),
        fare: int.tryParse(_routeFareController.text.trim()) ?? 80,
      );
      if (!mounted) return;
      _routeCodeController.clear();
      _routeNameController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.primaryTeal,
          content: Text(
            'Corridor $code ($name) published!',
            style: const TextStyle(color: AppTheme.background, fontWeight: FontWeight.w700),
          ),
        ),
      );
      await _loadRoutes();
    } on DioException catch (e) {
      if (!mounted) return;
      final serverMsg = e.response?.data ?? e.message;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Server error (${e.response?.statusCode}): $serverMsg')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error creating route: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSubmittingRoute = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 760;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryTeal,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.admin_panel_settings_rounded, color: AppTheme.background, size: 20),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'RaastaLink Operator Portal',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 16),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh Live Routes',
            icon: const Icon(Icons.refresh_rounded, color: AppTheme.primaryTeal),
            onPressed: _loadRoutes,
          ),
          TextButton.icon(
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            ),
            icon: const Icon(Icons.logout_rounded, color: AppTheme.textSecondary, size: 18),
            label: const Text('Logout', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isWide ? 24 : 16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary Strip (side-by-side on wide screens, stacked cleanly on mobile)
                if (isWide)
                  Row(
                    children: [
                      Expanded(child: _buildStatCard('Active Corridors', '${_routes.length}', Icons.alt_route_rounded)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildStatCard('Seeded Fleet', 'LHR-409+', Icons.directions_bus_rounded)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildStatCard('API Status', 'LIVE', Icons.cloud_done_rounded)),
                    ],
                  )
                else ...[
                  _buildStatCard('Active Corridors', '${_routes.length}', Icons.alt_route_rounded),
                  const SizedBox(height: 12),
                  _buildStatCard('Seeded Fleet', 'LHR-409+', Icons.directions_bus_rounded),
                  const SizedBox(height: 12),
                  _buildStatCard('API Status', 'LIVE', Icons.cloud_done_rounded),
                ],
                const SizedBox(height: 24),

                // Two-column responsive forms on Web, stacked on mobile
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildRegisterBusCard()),
                      const SizedBox(width: 20),
                      Expanded(child: _buildPublishRouteCard()),
                    ],
                  )
                else ...[
                  _buildRegisterBusCard(),
                  const SizedBox(height: 20),
                  _buildPublishRouteCard(),
                ],

                const SizedBox(height: 28),
                const Text(
                  'Published Transit Corridors (MongoDB Live)',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),

                if (_isLoadingRoutes)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(color: AppTheme.primaryTeal),
                    ),
                  )
                else if (_routes.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.surfaceBorder),
                    ),
                    child: const Text(
                      'No corridors found in database yet. Publish one above!',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _routes.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final route = _routes[index];
                      return Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.surfaceBorder),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryTeal.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                route.code,
                                style: const TextStyle(
                                  color: AppTheme.primaryTeal,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    route.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${route.operatorName} • ${route.stops.length} Stops • Fare: Rs. ${route.fare}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryTeal.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                route.status,
                                style: const TextStyle(
                                  color: AppTheme.primaryTeal,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.surfaceBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryTeal, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterBusCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Register Fleet Bus',
            style: TextStyle(color: AppTheme.textPrimary, fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          const Text(
            'Onboard a new shuttle or Speedo vehicle into MongoDB',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12.5),
          ),
          const SizedBox(height: 16),
          RaastaTextField(
            controller: _busNumberController,
            hintText: 'Bus Number (e.g., LHR-512)',
            prefixIcon: Icons.directions_bus_outlined,
          ),
          const SizedBox(height: 12),
          RaastaTextField(
            controller: _busOperatorController,
            hintText: 'Operator Name',
            prefixIcon: Icons.business_outlined,
          ),
          const SizedBox(height: 12),
          RaastaTextField(
            controller: _busCapacityController,
            hintText: 'Seating Capacity (e.g., 40)',
            prefixIcon: Icons.event_seat_outlined,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          RaastaPrimaryButton(
            label: 'Register Bus',
            isLoading: _isSubmittingBus,
            onPressed: _handleAddBus,
          ),
        ],
      ),
    );
  }

  Widget _buildPublishRouteCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Publish Transit Corridor',
            style: TextStyle(color: AppTheme.textPrimary, fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          const Text(
            'Create a new route visible immediately on Passenger apps',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12.5),
          ),
          const SizedBox(height: 16),
          RaastaTextField(
            controller: _routeCodeController,
            hintText: 'Route Code (e.g., B-2)',
            prefixIcon: Icons.tag_rounded,
          ),
          const SizedBox(height: 12),
          RaastaTextField(
            controller: _routeNameController,
            hintText: 'Corridor Name (e.g., Thokar – Canal Link)',
            prefixIcon: Icons.route_outlined,
          ),
          const SizedBox(height: 12),
          RaastaTextField(
            controller: _routeFareController,
            hintText: 'Base Fare in PKR (e.g., 80)',
            prefixIcon: Icons.payments_outlined,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          RaastaPrimaryButton(
            label: 'Publish Route',
            isLoading: _isSubmittingRoute,
            onPressed: _handleAddRoute,
          ),
        ],
      ),
    );
  }
}