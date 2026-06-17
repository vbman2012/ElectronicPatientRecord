import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import '../services/dashboard_service.dart';
import '../core/theme.dart';
import '../models/audit.dart';
import 'login_screen.dart';
import 'patient_list_screen.dart';
import 'patient_form_screen.dart';
import 'audit_logs_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<Map<String, dynamic>> _summaryFuture;

  @override
  void initState() {
    super.initState();
    _refreshDashboard();
  }

  void _refreshDashboard() {
    setState(() {
      _summaryFuture = Provider.of<DashboardService>(context, listen: false).getDashboardSummary();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final isSuperAdmin = authService.currentUser?.role == 'super_admin';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clinical Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshDashboard,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authService.logout();
              if (mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: AppTheme.surfaceColor),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: AppTheme.primaryColor,
                child: Icon(Icons.person, size: 36, color: Colors.white),
              ),
              accountName: Text(authService.currentUser?.fullName ?? 'No Name'),
              accountEmail: Text(authService.currentUser?.email ?? ''),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard_outlined),
              title: const Text('Dashboard'),
              selected: true,
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.people_alt_outlined),
              title: const Text('Patients Registry'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PatientListScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.person_add_alt_1_outlined),
              title: const Text('Register Patient'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PatientFormScreen()),
                ).then((_) => _refreshDashboard());
              },
            ),
            if (isSuperAdmin)
              ListTile(
                leading: const Icon(Icons.history_toggle_off_rounded),
                title: const Text('System Audit Trail'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AuditLogsScreen()),
                  );
                },
              ),
            const Spacer(),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('API Base Path'),
              subtitle: Text(
                authService.isAuthenticated ? "Connected" : "Disconnected",
                style: const TextStyle(fontSize: 12),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _refreshDashboard();
          await _summaryFuture;
        },
        child: FutureBuilder<Map<String, dynamic>>(
          future: _summaryFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: AppTheme.errorColor),
                      const SizedBox(height: 16),
                      Text(
                        'Failed to load dashboard metrics:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppTheme.textSecondary),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _refreshDashboard,
                        child: const Text('Retry Connection'),
                      )
                    ],
                  ),
                ),
              );
            }

            final data = snapshot.data!;
            final totalPatients = data['total_patients'] as int;
            final visitsToday = data['visits_today'] as int;
            final totalDocs = data['total_documents'] as int;
            final vitalWarnings = data['abnormal_vitals_count'] as int;
            final recentActivities = data['recent_activities'] as List<AuditLogModel>;

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Welcome Header
                  Text(
                    'Welcome back, ${authService.currentUser?.fullName.split(" ").first}',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Here is a quick overview of your medical facility status.',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 24),

                  // Metrics Cards Grid
                  LayoutBuilder(builder: (context, constraints) {
                    final isWide = constraints.maxWidth > 600;
                    return GridView.count(
                      crossAxisCount: isWide ? 4 : 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: isWide ? 1.5 : 1.25,
                      children: [
                        _buildMetricCard(
                          context,
                          title: 'Total Patients',
                          value: totalPatients.toString(),
                          icon: Icons.people_rounded,
                          color: AppTheme.primaryColor,
                        ),
                        _buildMetricCard(
                          context,
                          title: 'Visits Today',
                          value: visitsToday.toString(),
                          icon: Icons.calendar_today_rounded,
                          color: AppTheme.secondaryColor,
                        ),
                        _buildMetricCard(
                          context,
                          title: 'Vitals Alerts',
                          value: vitalWarnings.toString(),
                          icon: Icons.warning_amber_rounded,
                          color: vitalWarnings > 0 ? AppTheme.errorColor : AppTheme.successColor,
                        ),
                        _buildMetricCard(
                          context,
                          title: 'Medical Docs',
                          value: totalDocs.toString(),
                          icon: Icons.description_rounded,
                          color: AppTheme.primaryLight,
                        ),
                      ],
                    );
                  }),
                  const SizedBox(height: 32),

                  // Quick Actions Bar
                  Text('Quick Clinical Operations', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const PatientFormScreen()),
                            ).then((_) => _refreshDashboard());
                          },
                          icon: const Icon(Icons.person_add_rounded),
                          label: const Text('Add Patient'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const PatientListScreen()),
                            );
                          },
                          icon: const Icon(Icons.search),
                          label: const Text('Find Patient'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Recent Activity Feed
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Recent Activity Feed', style: Theme.of(context).textTheme.titleLarge),
                      TextButton(
                        onPressed: isSuperAdmin ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const AuditLogsScreen()),
                          );
                        } : null,
                        child: const Text('View All Logs'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (recentActivities.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'No recent activities recorded.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: recentActivities.length,
                      itemBuilder: (context, index) {
                        final log = recentActivities[index];
                        final formattedTime = DateFormat('yyyy-MM-dd HH:mm').format(log.timestamp);
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppTheme.darkBackground,
                              child: Icon(
                                _getAuditIcon(log.entityType),
                                color: AppTheme.primaryLight,
                              ),
                            ),
                            title: Text('${log.action.toUpperCase()} (${log.entityType})'),
                            subtitle: Text(
                              'By: ${log.userEmail ?? "System"} • $formattedTime',
                              style: const TextStyle(fontSize: 12),
                            ),
                            trailing: log.details != null ? const Icon(Icons.info_outline, size: 18) : null,
                          ),
                        );
                      },
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMetricCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textSecondary,
                  ),
                ),
                Icon(icon, color: color, size: 20),
              ],
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getAuditIcon(String entityType) {
    switch (entityType.toLowerCase()) {
      case 'patient':
        return Icons.person;
      case 'visit':
        return Icons.medical_services_rounded;
      case 'document':
        return Icons.description_rounded;
      case 'sugar_reading':
        return Icons.bloodtype;
      case 'bp_reading':
        return Icons.monitor_heart;
      default:
        return Icons.info_outline;
    }
  }
}
