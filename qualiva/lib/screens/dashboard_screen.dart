import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../models/inspection_item.dart';
import '../services/auth_service.dart';
import '../services/qualiva_store.dart';
import '../widgets/inspection_tile.dart';
import 'eligibility_checker_screen.dart';
import 'government_services_screen.dart';
import 'inspection_detail_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';

class _GovService {
  const _GovService({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.store,
    required this.onViewAll,
  });

  final QualivaStore store;
  final VoidCallback onViewAll;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _searchController = TextEditingController();

  static const List<_GovService> _services = <_GovService>[
    _GovService(
      title: 'Certificates',
      subtitle: 'Income, birth & domicile',
      icon: Icons.badge_outlined,
      color: AppColors.primary,
    ),
    _GovService(
      title: 'Health & Welfare',
      subtitle: 'Insurance & medical aid',
      icon: Icons.health_and_safety_outlined,
      color: AppColors.success,
    ),
    _GovService(
      title: 'Housing Schemes',
      subtitle: 'Subsidies & grants',
      icon: Icons.home_work_outlined,
      color: AppColors.info,
    ),
    _GovService(
      title: 'Education Aid',
      subtitle: 'Scholarships & loans',
      icon: Icons.school_outlined,
      color: AppColors.warning,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showProfileSheet(BuildContext context) {
    final String name = AuthService.instance.currentUserName ?? 'Qualiva User';
    final String email =
        AuthService.instance.currentUserEmail ?? 'guest@qualiva.app';

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.primarySoft,
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'Q',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(name, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 2),
              Text(email, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.fact_check_outlined),
                title: const Text('My Applications & Checks'),
                onTap: () {
                  Navigator.of(context).pop();
                  widget.onViewAll();
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout_rounded),
                title: const Text('Sign Out'),
                onTap: () {
                  AuthService.instance.signOut();
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Signed out.')),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _openEligibilityChecker(BuildContext context) {
    int age = 25;
    double income = 250000;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            final bool eligible = age >= 18 && income <= 500000;
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Eligibility Checker',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Quickly verify eligibility for welfare and subsidy schemes.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 18),
                  Text('Age: $age years'),
                  Slider(
                    value: age.toDouble(),
                    min: 10,
                    max: 80,
                    divisions: 70,
                    onChanged: (double value) =>
                        setModalState(() => age = value.round()),
                  ),
                  Text('Annual Income: ₹${income.round()}'),
                  Slider(
                    value: income,
                    min: 50000,
                    max: 1500000,
                    divisions: 29,
                    onChanged: (double value) =>
                        setModalState(() => income = value),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: (eligible ? AppColors.success : AppColors.warning)
                          .withOpacity(0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          eligible
                              ? Icons.verified_rounded
                              : Icons.info_outline_rounded,
                          color:
                              eligible ? AppColors.success : AppColors.warning,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            eligible
                                ? 'Likely eligible for standard welfare & subsidy schemes.'
                                : 'Limited eligibility based on age or income threshold.',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: eligible
                                  ? AppColors.success
                                  : AppColors.warning,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Done'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final String query = _searchController.text.trim().toLowerCase();
    final List<_GovService> filteredServices = _services.where((_GovService s) {
      return query.isEmpty ||
          s.title.toLowerCase().contains(query) ||
          s.subtitle.toLowerCase().contains(query);
    }).toList();

    final List<InspectionItem> activities = widget.store
        .filterInspections(query: _searchController.text)
        .take(3)
        .toList();

    final String userName =
        AuthService.instance.currentUserName ?? 'Qualiva User';

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: <Widget>[
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) =>
                      const NotificationsScreen(),
                ),
              );
            },
            icon: const Icon(Icons.notifications_outlined),
          ),
          IconButton(
            tooltip: 'User Profile',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) =>
                      ProfileScreen(store: widget.store),
                ),
              );
            },
            icon: CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primarySoft,
              child: Text(
                userName.isNotEmpty ? userName[0].toUpperCase() : 'Q',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        children: <Widget>[
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search government services or activities...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    ),
            ),
          ),
          const SizedBox(height: 16),
          _EligibilityBanner(
            onCheck: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) =>
                      const EligibilityCheckerScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 22),
          Text(
            'Government Services',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            itemCount: filteredServices.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.2,
            ),
            itemBuilder: (BuildContext context, int index) {
              final _GovService service = filteredServices[index];
              return Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (BuildContext context) =>
                            GovernmentServicesScreen(store: widget.store),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: service.color.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            service.icon,
                            color: service.color,
                            size: 20,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          service.title,
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          service.subtitle,
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Recent Activities',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              TextButton(
                onPressed: widget.onViewAll,
                child: const Text('View all'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final InspectionItem item in activities)
            InspectionTile(
              item: item,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext context) => InspectionDetailScreen(
                      store: widget.store,
                      inspectionId: item.id,
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _EligibilityBanner extends StatelessWidget {
  const _EligibilityBanner({required this.onCheck});

  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[AppColors.primaryDark, AppColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'ELIGIBILITY CHECKER',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.white70,
                  letterSpacing: 1.1,
                ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Find schemes you qualify for',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Answer 2 quick questions to check instant eligibility.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: onCheck,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primaryDark,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.verified_outlined, size: 18),
            label: const Text('Check Eligibility'),
          ),
        ],
      ),
    );
  }
}
