import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class _EligibilityResult {
  const _EligibilityResult({
    required this.schemeName,
    required this.category,
    required this.isEligible,
    required this.reason,
  });

  final String schemeName;
  final String category;
  final bool isEligible;
  final String reason;
}

class EligibilityCheckerScreen extends StatefulWidget {
  const EligibilityCheckerScreen({super.key});

  @override
  State<EligibilityCheckerScreen> createState() =>
      _EligibilityCheckerScreenState();
}

class _EligibilityCheckerScreenState extends State<EligibilityCheckerScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _ageController =
      TextEditingController(text: '24');
  final TextEditingController _incomeController =
      TextEditingController(text: '250000');

  String _occupation = 'Student';
  bool _isFirstTimeHomebuyer = false;
  bool _isResident = true;

  List<_EligibilityResult>? _results;

  static const List<String> _occupations = <String>[
    'Student',
    'Salaried',
    'Self-Employed',
    'Farmer',
    'Unemployed',
  ];

  @override
  void dispose() {
    _ageController.dispose();
    _incomeController.dispose();
    super.dispose();
  }

  void _checkEligibility() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final int age = int.parse(_ageController.text.trim());
    final double income = double.parse(_incomeController.text.trim());

    final List<_EligibilityResult> evaluated = <_EligibilityResult>[
      _EligibilityResult(
        schemeName: 'Public Health Insurance Card',
        category: 'Health & Welfare',
        isEligible: _isResident && income <= 500000,
        reason: !_isResident
            ? 'Requires valid state residency.'
            : income <= 500000
                ? 'Meets annual income limit (≤ ₹5,00,000).'
                : 'Exceeds income limit (≤ ₹5,00,000).',
      ),
      _EligibilityResult(
        schemeName: 'Merit Scholarship Portal',
        category: 'Education',
        isEligible: _occupation == 'Student' && age <= 30 && income <= 600000,
        reason: _occupation != 'Student'
            ? 'Available only for active students.'
            : age > 30
                ? 'Maximum eligible age is 30 years.'
                : income <= 600000
                    ? 'Matches student, age, and income criteria.'
                    : 'Exceeds income limit (≤ ₹6,00,000).',
      ),
      _EligibilityResult(
        schemeName: 'Affordable Housing Subsidy',
        category: 'Housing',
        isEligible: _isResident &&
            age >= 21 &&
            _isFirstTimeHomebuyer &&
            income <= 1200000,
        reason: !_isFirstTimeHomebuyer
            ? 'Only for first-time homebuyers.'
            : age < 21
                ? 'Minimum eligible age is 21 years.'
                : income <= 1200000 && _isResident
                    ? 'Qualifies for interest & down-payment subsidy.'
                    : 'Requires residency and income ≤ ₹12,00,000.',
      ),
      _EligibilityResult(
        schemeName: 'Skill Development Training',
        category: 'Employment',
        isEligible: age >= 18 &&
            age <= 45 &&
            (_occupation == 'Student' || _occupation == 'Unemployed'),
        reason: age < 18 || age > 45
            ? 'Eligible age range is 18–45 years.'
            : (_occupation == 'Student' || _occupation == 'Unemployed')
                ? 'Eligible for free vocational certification.'
                : 'Prioritized for students and job seekers.',
      ),
      _EligibilityResult(
        schemeName: 'Crop Insurance & Farmer Aid',
        category: 'Agriculture',
        isEligible: _isResident && _occupation == 'Farmer',
        reason: _occupation == 'Farmer' && _isResident
            ? 'Eligible for subsidized crop protection.'
            : 'Available only for registered resident farmers.',
      ),
    ];

    setState(() => _results = evaluated);
  }

  @override
  Widget build(BuildContext context) {
    final int eligibleCount =
        _results?.where((_EligibilityResult r) => r.isEligible).length ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Eligibility Checker')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Your Details',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: TextFormField(
                            controller: _ageController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Age (years)',
                            ),
                            validator: (String? value) {
                              final int? parsed = int.tryParse(value ?? '');
                              if (parsed == null ||
                                  parsed < 1 ||
                                  parsed > 120) {
                                return 'Enter valid age';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _incomeController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Annual Income (₹)',
                            ),
                            validator: (String? value) {
                              final double? parsed =
                                  double.tryParse(value ?? '');
                              if (parsed == null || parsed < 0) {
                                return 'Enter valid amount';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _occupation,
                      decoration: const InputDecoration(
                        labelText: 'Occupation',
                      ),
                      items: _occupations
                          .map(
                            (String item) => DropdownMenuItem<String>(
                              value: item,
                              child: Text(item),
                            ),
                          )
                          .toList(),
                      onChanged: (String? value) {
                        if (value != null) {
                          setState(() => _occupation = value);
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('State / Local Resident'),
                      value: _isResident,
                      onChanged: (bool value) =>
                          setState(() => _isResident = value),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('First-time Homebuyer'),
                      value: _isFirstTimeHomebuyer,
                      onChanged: (bool value) =>
                          setState(() => _isFirstTimeHomebuyer = value),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _checkEligibility,
                      icon: const Icon(Icons.verified_outlined),
                      label: const Text('Check Eligibility'),
                    ),
                  ],
                ),
              ),
            ),
            if (_results != null) ...<Widget>[
              const SizedBox(height: 20),
              Text(
                'Results ($eligibleCount of ${_results!.length} eligible)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 10),
              for (final _EligibilityResult result in _results!)
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: (result.isEligible
                              ? AppColors.success
                              : Theme.of(context).colorScheme.outline)
                          .withOpacity(0.14),
                      child: Icon(
                        result.isEligible
                            ? Icons.check_circle_outline
                            : Icons.cancel_outlined,
                        color: result.isEligible
                            ? AppColors.success
                            : Theme.of(context).colorScheme.outline,
                      ),
                    ),
                    title: Text(
                      result.schemeName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    subtitle: Text('${result.category} · ${result.reason}'),
                    trailing: Text(
                      result.isEligible ? 'Eligible' : 'Not Eligible',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: result.isEligible
                            ? AppColors.success
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
