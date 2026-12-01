import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/network/api_service.dart';
import '../../models/transit_models.dart';
import '../../widgets/raasta_widgets.dart';
import 'route_planner_tab.dart';
import 'live_map_tab.dart';

class PassengerShell extends StatefulWidget {
  final String userName;
  const PassengerShell({super.key, this.userName = 'Hammad'});

  @override
  State<PassengerShell> createState() => _PassengerShellState();
}

class _PassengerShellState extends State<PassengerShell> {
  int _currentIndex = 0;
  TransitRouteModel? _selectedMapRoute;

  @override
  Widget build(BuildContext context) {
    final pages = [
      // Index 0: Home Dashboard
      _PassengerHomeTab(
        userName: widget.userName,
        onSwitchTab: (index) => setState(() => _currentIndex = index),
      ),
      // Index 1: Routes Planner (Wired!)
      RoutePlannerTab(
        onTrackOnMap: (route) {
          setState(() {
            _selectedMapRoute = route;
            _currentIndex = 2; // Automatically switches to Live Map tab
          });
        },
      ),
      // Index 2: Live OpenStreetMap (Wired!)
      LiveMapTab(activeRoute: _selectedMapRoute),
      // Index 3: AI Chat Placeholder
      const _PlaceholderTab(
        title: 'RaastaLink AI Assistant',
        icon: Icons.chat_bubble_outline_rounded,
      ),
      // Index 4: Profile & SOS Placeholder
      const _PlaceholderTab(
        title: 'Commuter Profile & SOS',
        icon: Icons.person_outline_rounded,
      ),
    ];

    return Scaffold(
      body: SafeArea(child: pages[_currentIndex]),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppTheme.surfaceBorder, width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppTheme.background,
          selectedItemColor: AppTheme.primaryTeal,
          unselectedItemColor: AppTheme.textSecondary,
          selectedFontSize: 11.5,
          unselectedFontSize: 11.5,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.alt_route_rounded),
              label: 'Routes',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.map_outlined),
              label: 'Live Map',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline_rounded),
              label: 'AI Chat',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class _PassengerHomeTab extends StatefulWidget {
  final String userName;
  final ValueChanged<int> onSwitchTab;

  const _PassengerHomeTab({required this.userName, required this.onSwitchTab});

  @override
  State<_PassengerHomeTab> createState() => _PassengerHomeTabState();
}

class _PassengerHomeTabState extends State<_PassengerHomeTab> {
  final _apiService = ApiService();
  late Future<List<TransitRouteModel>> _routesFuture;

  @override
  void initState() {
    super.initState();
    _routesFuture = _apiService.fetchRoutes();
  }

  @override
  Widget build(BuildContext context) {
    final initials = widget.userName.isNotEmpty
        ? widget.userName.trim().split(' ').map((e) => e[0]).take(2).join().toUpperCase()
        : 'HR';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, ${widget.userName}',
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Where are you commuting today?',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 13.5),
                  ),
                ],
              ),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primaryTeal.withValues(alpha: 0.14),
                  border: Border.all(color: AppTheme.primaryTeal, width: 1.5),
                ),
                alignment: Alignment.center,
                child: Text(
                  initials,
                  style: const TextStyle(
                    color: AppTheme.primaryTeal,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () => widget.onSwitchTab(1),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.surfaceBorder),
              ),
              child: const Row(
                children: [
                  Icon(Icons.search_rounded, color: AppTheme.primaryTeal, size: 22),
                  SizedBox(width: 12),
                  Text(
                    'Search route, stop, or operator...',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.38,
            children: [
              _ActionTile(
                icon: Icons.location_on_outlined,
                title: 'Live Tracking',
                subtitle: '14 buses active',
                accent: AppTheme.primaryTeal,
                onTap: () => widget.onSwitchTab(2),
              ),
              _ActionTile(
                icon: Icons.tune_rounded,
                title: 'Plan Route',
                subtitle: 'Multi-operator',
                accent: AppTheme.primaryTeal,
                onTap: () => widget.onSwitchTab(1),
              ),
              _ActionTile(
                icon: Icons.qr_code_2_rounded,
                title: 'QR Boarding',
                subtitle: 'Scan & validate',
                accent: AppTheme.primaryTeal,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('QR Boarding Pass modal ready for Sprint 2')),
                  );
                },
              ),
              _ActionTile(
                icon: Icons.shield_outlined,
                title: 'SOS Safety',
                subtitle: '1-tap alert ready',
                accent: AppTheme.danger,
                isDangerCard: true,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: AppTheme.danger,
                      content: Text('SOS Emergency Alert trigger ready'),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Active Nearby Shuttle',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              GestureDetector(
                onTap: () => widget.onSwitchTab(2),
                child: const Text(
                  'View Map',
                  style: TextStyle(
                    color: AppTheme.primaryTeal,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FutureBuilder<List<TransitRouteModel>>(
            future: _routesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(color: AppTheme.primaryTeal),
                  ),
                );
              }
              final route = (snapshot.data != null && snapshot.data!.isNotEmpty)
                  ? snapshot.data!.first
                  : TransitRouteModel(
                id: 'c1',
                code: 'C-1',
                name: 'City Corridor Express',
                operatorName: 'Al-Buraq Transit',
                fare: 80,
                status: 'LIVE',
              );

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.surfaceBorder),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryTeal,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            route.code,
                            style: const TextStyle(
                              color: AppTheme.background,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                route.name,
                                style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                route.operatorName,
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        StatusPill(text: '${route.status} • 3s', isLive: route.status == 'LIVE'),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(color: AppTheme.surfaceBorder, height: 1),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _MetricLabel(label: 'ETA:', value: '~${route.etaMinutes} min (Est.)'),
                        _MetricLabel(
                          label: 'Seats:',
                          value: '${route.boardedSeats} / ${route.totalSeats} (Est.)',
                          highlight: true,
                        ),
                        _MetricLabel(label: 'Fare:', value: 'Rs. ${route.fare}'),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => widget.onSwitchTab(3),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryTeal.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.primaryTeal.withValues(alpha: 0.45)),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ask RaastaLink AI Assistant',
                          style: TextStyle(
                            color: AppTheme.primaryTeal,
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '"Which bus goes to Kalma Chowk?"',
                          style: TextStyle(color: AppTheme.textSecondary, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryTeal,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.arrow_forward_rounded, color: AppTheme.background, size: 20),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final bool isDangerCard;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    this.isDangerCard = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDangerCard ? AppTheme.danger.withValues(alpha: 0.45) : AppTheme.surfaceBorder,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: accent, size: 20),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: isDangerCard ? const Color(0xFFFCA5A5) : AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11.5),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricLabel extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _MetricLabel({required this.label, required this.value, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(fontSize: 12),
        children: [
          TextSpan(text: '$label ', style: const TextStyle(color: AppTheme.textSecondary)),
          TextSpan(
            text: value,
            style: TextStyle(
              color: highlight ? AppTheme.primaryTeal : AppTheme.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  final String title;
  final IconData icon;
  const _PlaceholderTab({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: AppTheme.primaryTeal),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}