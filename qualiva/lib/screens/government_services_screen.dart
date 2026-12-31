import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/government_service.dart';
import '../services/qualiva_store.dart';
import '../widgets/empty_state.dart';
import 'government_service_detail_screen.dart';
import 'saved_schemes_screen.dart';

class GovernmentServicesScreen extends StatefulWidget {
  const GovernmentServicesScreen({
    super.key,
    this.initialCategory,
    this.store,
  });

  final String? initialCategory;
  final QualivaStore? store;

  @override
  State<GovernmentServicesScreen> createState() =>
      _GovernmentServicesScreenState();
}

class _GovernmentServicesScreenState extends State<GovernmentServicesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _categoryColor(String category) {
    return switch (category) {
      'Education' => AppColors.warning,
      'Employment' => AppColors.secondary,
      'Agriculture' => AppColors.primaryDark,
      'Healthcare' => AppColors.success,
      'Women Welfare' => const Color(0xFFDB2777),
      'Certificates' => AppColors.primary,
      'Housing' => AppColors.info,
      _ => AppColors.primary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final String query = _searchController.text;
    final List<GovernmentService> services =
        GovernmentService.catalog.where((GovernmentService service) {
      final bool matchesCategory =
          _selectedCategory == null || service.category == _selectedCategory;
      return matchesCategory && service.matchesQuery(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Government Services'),
        actions: widget.store == null
            ? null
            : <Widget>[
                IconButton(
                  tooltip: 'Saved Schemes',
                  icon: const Icon(Icons.bookmarks_outlined),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (BuildContext context) =>
                            SavedSchemesScreen(store: widget.store!),
                      ),
                    );
                  },
                ),
              ],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search schemes or services...',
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
          ),
          SizedBox(
            height: 44,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('All'),
                    selected: _selectedCategory == null,
                    onSelected: (_) => setState(() => _selectedCategory = null),
                  ),
                ),
                for (final String category in GovernmentService.categories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(category),
                      selected: _selectedCategory == category,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = category),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: services.isEmpty
                ? const EmptyState(
                    icon: Icons.account_balance_outlined,
                    title: 'No services found',
                    message: 'Try a different keyword or category filter.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: services.length,
                    itemBuilder: (BuildContext context, int index) {
                      final GovernmentService service = services[index];
                      final Color accent = _categoryColor(service.category);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (BuildContext context) =>
                                    GovernmentServiceDetailScreen(
                                  service: service,
                                  store: widget.store,
                                ),
                              ),
                            );
                          },
                          child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      service.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: accent.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      service.category,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(color: accent),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                service.description,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Text(
                                    service.department,
                                    style:
                                        Theme.of(context).textTheme.labelSmall,
                                  ),
                                  Text(
                                    service.processingTime,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(color: accent),
                                  ),
                                ],
                              ),
                            ],
                          ),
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
