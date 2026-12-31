class GovernmentService {
  const GovernmentService({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.department,
    required this.processingTime,
    required this.purpose,
    required this.eligibilityRequirements,
    required this.requiredDocuments,
    required this.applicationInfo,
  });

  final String id;
  final String name;
  final String description;
  final String category;
  final String department;
  final String processingTime;
  final String purpose;
  final List<String> eligibilityRequirements;
  final List<String> requiredDocuments;
  final String applicationInfo;

  bool matchesQuery(String rawQuery) {
    final String query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return true;
    }
    return name.toLowerCase().contains(query) ||
        description.toLowerCase().contains(query) ||
        category.toLowerCase().contains(query) ||
        department.toLowerCase().contains(query);
  }

  static const List<String> categories = <String>[
    'Education',
    'Employment',
    'Agriculture',
    'Healthcare',
    'Women Welfare',
    'Certificates',
    'Housing',
  ];

  static const List<GovernmentService> catalog = <GovernmentService>[
    GovernmentService(
      id: 'GS-01',
      name: 'Income Certificate',
      description:
          'Official proof of annual family income required for scholarships, subsidies, and welfare schemes.',
      category: 'Certificates',
      department: 'Revenue Department',
      processingTime: '5–7 working days',
      purpose:
          'Certifies the total annual income of an individual or household from all sources so citizens can claim income-based benefits and fee concessions.',
      eligibilityRequirements: <String>[
        'Must be a permanent resident of the district/state.',
        'Applicant must be 18 years or older (or applied by a parent/guardian).',
        'Valid identity and address proof must be available.',
      ],
      requiredDocuments: <String>[
        'Government-issued photo ID (Aadhaar / Passport / Voter ID)',
        'Address proof (Utility bill or Ration card)',
        'Salary slips or self-declaration of annual income',
        'Passport-size photograph',
      ],
      applicationInfo:
          'Apply online via the State Revenue e-Portal or visit the nearest Taluk / Citizen Service Center with original documents for verification.',
    ),
    GovernmentService(
      id: 'GS-02',
      name: 'Birth & Domicile Certificate',
      description:
          'Digital issuance of birth registration and state residency certificates for legal and educational use.',
      category: 'Certificates',
      department: 'Civil Registration Office',
      processingTime: '3–5 working days',
      purpose:
          'Provides legally recognized proof of birth and long-term state residency for school admissions, passports, and government recruitment.',
      eligibilityRequirements: <String>[
        'Birth must be registered with the local municipal/panchayat authority.',
        'For domicile: continuous residency in the state for the prescribed period.',
      ],
      requiredDocuments: <String>[
        'Hospital discharge summary or birth record',
        'Parents’ identity and address proof',
        'School leaving certificate or voter ID (for domicile)',
      ],
      applicationInfo:
          'Submit the application digitally through the Civil Registration Portal. Download the digitally signed certificate once approved.',
    ),
    GovernmentService(
      id: 'GS-03',
      name: 'Public Health Insurance Card',
      description:
          'Cashless secondary and tertiary medical coverage for eligible families across empanelled hospitals.',
      category: 'Healthcare',
      department: 'Ministry of Health',
      processingTime: '7–10 working days',
      purpose:
          'Protects eligible households from high out-of-pocket hospitalization expenses by providing cashless coverage up to the annual scheme limit.',
      eligibilityRequirements: <String>[
        'Valid state/local residency.',
        'Annual family income within ₹5,00,000.',
        'Not currently covered by an equivalent employer-paid public health plan.',
      ],
      requiredDocuments: <String>[
        'Aadhaar card of all family members',
        'Ration card / Family ID',
        'Income certificate',
        'Recent family photograph',
      ],
      applicationInfo:
          'Enroll online through the Health Welfare Portal or at any empanelled hospital helpdesk / Common Service Center.',
    ),
    GovernmentService(
      id: 'GS-04',
      name: 'Maternal Care Assistance',
      description:
          'Financial support and nutrition benefits for expectant and new mothers under public welfare guidelines.',
      category: 'Women Welfare',
      department: 'Women & Child Welfare',
      processingTime: '10–14 working days',
      purpose:
          'Improves maternal and infant health outcomes by providing conditional cash transfers, prenatal checkups, and nutrition support.',
      eligibilityRequirements: <String>[
        'Expectant or lactating mothers aged 19 years or older.',
        'Registered at a local primary health center or Anganwadi.',
        'Active bank account linked to identity proof.',
      ],
      requiredDocuments: <String>[
        'Mother & Child Protection (MCP) card',
        'Identity proof (Aadhaar)',
        'Bank passbook copy (first page)',
      ],
      applicationInfo:
          'Register at the nearest Anganwadi or Primary Health Center, or submit forms via the Women & Child Welfare portal.',
    ),
    GovernmentService(
      id: 'GS-05',
      name: 'Affordable Housing Subsidy',
      description:
          'Interest subsidy and down-payment grant for first-time homebuyers in eligible income brackets.',
      category: 'Housing',
      department: 'Urban Development Board',
      processingTime: '15–21 working days',
      purpose:
          'Makes homeownership accessible by reducing home loan interest rates and offering direct capital subsidies for eligible first-time buyers.',
      eligibilityRequirements: <String>[
        'Applicant must be 21 years or older and a state resident.',
        'Must be a first-time homebuyer (no pucca house owned by family).',
        'Annual household income up to ₹12,00,000.',
      ],
      requiredDocuments: <String>[
        'Identity & address proof',
        'Income certificate / ITR for last 2 years',
        'Property sale agreement or allotment letter',
        'Bank loan sanction letter',
      ],
      applicationInfo:
          'Apply through the participating bank/housing finance company or directly on the Urban Development Housing Portal.',
    ),
    GovernmentService(
      id: 'GS-06',
      name: 'Merit Scholarship Portal',
      description:
          'Tuition and stipend assistance for high-performing school, undergraduate, and postgraduate students.',
      category: 'Education',
      department: 'Department of Education',
      processingTime: '14–30 working days',
      purpose:
          'Supports deserving students from low- and middle-income households so financial constraints do not interrupt higher education.',
      eligibilityRequirements: <String>[
        'Enrolled full-time at a recognized school, college, or university.',
        'Age 30 years or younger at the time of application.',
        'Annual family income up to ₹6,00,000.',
      ],
      requiredDocuments: <String>[
        'Student ID and bonafide enrollment certificate',
        'Previous academic mark sheets',
        'Family income certificate',
        'Bank account details',
      ],
      applicationInfo:
          'Create a student profile on the National/State Scholarship Portal, upload scanned documents, and submit before the academic deadline.',
    ),
    GovernmentService(
      id: 'GS-07',
      name: 'Skill Development Training',
      description:
          'Free vocational certification courses with placement support for youth and job seekers.',
      category: 'Employment',
      department: 'Labour & Skill Mission',
      processingTime: '3–5 working days',
      purpose:
          'Equips youth and job seekers with industry-recognized technical and soft skills to improve employability.',
      eligibilityRequirements: <String>[
        'Age between 18 and 45 years.',
        'Currently a student, recent graduate, or unemployed job seeker.',
        'Valid identity proof and bank account for stipend (where applicable).',
      ],
      requiredDocuments: <String>[
        'Identity proof (Aadhaar / Voter ID)',
        'Highest educational qualification certificate',
        'Passport-size photograph',
      ],
      applicationInfo:
          'Browse courses and enroll online via the Skill Mission Portal or register at an accredited training center.',
    ),
    GovernmentService(
      id: 'GS-08',
      name: 'Crop Insurance & Farmer Aid',
      description:
          'Subsidized crop protection against natural calamities and direct income support for small farmers.',
      category: 'Agriculture',
      department: 'Agriculture Welfare Dept.',
      processingTime: '7–12 working days',
      purpose:
          'Safeguards farmers’ livelihoods against weather events, pests, and crop loss through affordable insurance and seasonal grants.',
      eligibilityRequirements: <String>[
        'Must be a registered resident farmer cultivating notified crops.',
        'Valid land ownership record or tenant farming agreement.',
      ],
      requiredDocuments: <String>[
        'Land ownership / tenancy records',
        'Aadhaar card & bank passbook copy',
        'Sowing declaration certificate',
      ],
      applicationInfo:
          'Enroll before the seasonal cut-off date via the Agriculture Welfare Portal, cooperative bank, or Common Service Center.',
    ),
  ];
}
