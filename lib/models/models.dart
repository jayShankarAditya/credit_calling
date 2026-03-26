enum ReportStatus { completed, drafted, failed, underProcess }

class Report {
  final String proposalId;
  final String custId;
  final String customerName;
  final String businessSegment;
  final String phoneNumber;
  final ReportStatus status;
  final DateTime createdAt;
  final DateTime processedAt;

  Report({
    required this.proposalId,
    required this.custId,
    required this.customerName,
    required this.businessSegment,
    required this.phoneNumber,
    required this.status,
    required this.createdAt,
    required this.processedAt,
  });
}

class AccountDetail {
  final int? id;
  final String accountNumber;
  final String typeOfAccount;
  double? accountLimit;
  double? originalLimit;
  bool isSelected;
  bool isCCOD;

  AccountDetail({
    this.id,
    required this.accountNumber,
    required this.typeOfAccount,
    this.accountLimit,
    this.originalLimit,
    this.isSelected = false,
    this.isCCOD = false,
  });
}

class ReportDetail {
  String custId;
  String proposalId;
  String customerName;
  String businessSegment;
  DateTime startDate;
  DateTime endDate;
  List<AccountDetail> accounts;
  List<String> companyNames;
  List<String> sisterCompanyNames;

  ReportDetail({
    required this.custId,
    required this.proposalId,
    required this.customerName,
    required this.businessSegment,
    required this.startDate,
    required this.endDate,
    required this.accounts,
    required this.companyNames,
    required this.sisterCompanyNames,
  });
}

// ── Static sample data ──────────────────────────────────────────────────

class SampleData {
  static final List<Map<String, String>> _reportData = [
    {'proposalId': 'PROP1001', 'custId': 'CUST5001', 'name': 'Amar Industries Pvt. Ltd.', 'segment': 'Manufacturing', 'phone': '+91 9800000000', 'pan': 'AABCI1234A', 'status': 'COMPLETED'},
    {'proposalId': 'PROP1002', 'custId': 'CUST5002', 'name': 'TechVision Solutions', 'segment': 'IT Services', 'phone': '+91 9800111111', 'pan': 'BBTCS5678B', 'status': 'DRAFTED'},
    {'proposalId': 'PROP1003', 'custId': 'CUST5003', 'name': 'GreenLeaf Enterprises', 'segment': 'Retail', 'phone': '+91 9800222222', 'pan': 'CCGLE9012C', 'status': 'FAILED'},
    {'proposalId': 'PROP1004', 'custId': 'CUST5004', 'name': 'Skyline Constructions', 'segment': 'Finance', 'phone': '+91 9800333333', 'pan': 'DDSKC3456D', 'status': 'COMPLETED'},
    {'proposalId': 'PROP1005', 'custId': 'CUST5005', 'name': 'Bright Future Ltd.', 'segment': 'Healthcare', 'phone': '+91 9800444444', 'pan': 'EEBFL7890E', 'status': 'DRAFTED'},
    {'proposalId': 'PROP1006', 'custId': 'CUST5006', 'name': 'Pinnacle Trading Co.', 'segment': 'Manufacturing', 'phone': '+91 9800555555', 'pan': 'FFPTC2345F', 'status': 'FAILED'},
    {'proposalId': 'PROP1007', 'custId': 'CUST5007', 'name': 'Nova Innovations', 'segment': 'IT Services', 'phone': '+91 9800666666', 'pan': 'GGNOI6789G', 'status': 'COMPLETED'},
    {'proposalId': 'PROP1008', 'custId': 'CUST5008', 'name': 'Silverline Exports', 'segment': 'Retail', 'phone': '+91 9800777777', 'pan': 'HHSLE1234H', 'status': 'DRAFTED'},
    {'proposalId': 'PROP1009', 'custId': 'CUST5009', 'name': 'Apex Manufacturing', 'segment': 'Finance', 'phone': '+91 9800888888', 'pan': 'IIAPM5678I', 'status': 'FAILED'},
    {'proposalId': 'PROP1010', 'custId': 'CUST5010', 'name': 'Goldstar Retail', 'segment': 'Healthcare', 'phone': '+91 9800999999', 'pan': 'JJGSR9012J', 'status': 'COMPLETED'},
  ];

  static ReportStatus _parseStatus(String status) {
    switch (status) {
      case 'COMPLETED':
        return ReportStatus.completed;
      case 'FAILED':
        return ReportStatus.failed;
      case 'UNDER-PROCESS':
      case 'SUBMITTED':
        return ReportStatus.underProcess;
      default:
        return ReportStatus.drafted;
    }
  }

  static final Map<String, ReportDetail> _reportDetailsCache = {};

  static List<Report> getReports({String? search}) {
    final baseDate = DateTime.now().subtract(const Duration(days: 2));
    var reports = _reportData.asMap().entries.map((entry) {
      final r = entry.value;
      final idx = entry.key;
      final created = baseDate.add(Duration(hours: idx));
      final processed = created.add(Duration(minutes: 1, seconds: 30));
      return Report(
        proposalId: r['proposalId']!,
        custId: r['custId']!,
        customerName: r['name']!,
        businessSegment: r['segment']!,
        phoneNumber: r['phone']!,
        status: _parseStatus(r['status']!),
        createdAt: created,
        processedAt: processed,
      );
    }).toList();

    if (search != null && search.isNotEmpty) {
      final q = search.toLowerCase();
      reports = reports.where((r) =>
        r.custId.toLowerCase().contains(q) ||
        r.phoneNumber.toLowerCase().contains(q) ||
        r.customerName.toLowerCase().contains(q) ||
        r.proposalId.toLowerCase().contains(q)
      ).toList();
    }

    return reports;
  }

  static void saveReport({
    String? oldProposalId,
    required String proposalId,
    required String custId,
    required String customerName,
    required String businessSegment,
    required DateTime startDate,
    required DateTime endDate,
    required String status,
    required List<AccountDetail> accounts,
    required List<String> companyNames,
    required List<String> sisterCompanyNames,
  }) {
    final searchParam = oldProposalId ?? proposalId;
    final existingIndex = _reportData.indexWhere((r) => r['proposalId'] == searchParam);
    final newData = {
      'proposalId': proposalId,
      'custId': custId,
      'name': customerName,
      'segment': businessSegment,
      'phone': '',
      'status': status,
    };
    if (existingIndex >= 0) {
      _reportData[existingIndex] = newData;
    } else {
      _reportData.insert(0, newData);
    }
    
    if (oldProposalId != null && oldProposalId != proposalId && _reportDetailsCache.containsKey(oldProposalId)) {
      _reportDetailsCache.remove(oldProposalId);
    }

    _reportDetailsCache[proposalId] = ReportDetail(
      proposalId: proposalId,
      custId: custId,
      customerName: customerName,
      businessSegment: businessSegment,
      startDate: startDate,
      endDate: endDate,
      accounts: accounts,
      companyNames: companyNames,
      sisterCompanyNames: sisterCompanyNames,
    );
  }

  static ReportDetail getReportDetail(String proposalId) {
    if (_reportDetailsCache.containsKey(proposalId)) {
      return _reportDetailsCache[proposalId]!;
    }

    final r = _reportData.firstWhere(
      (r) => r['proposalId'] == proposalId,
      orElse: () => _reportData.first,
    );

    final now = DateTime.now();
    return ReportDetail(
      custId: r['custId']!,
      proposalId: r['proposalId']!,
      customerName: r['name']!,
      businessSegment: r['segment']!,
      startDate: DateTime(now.year, now.month, 1),
      endDate: now,
      accounts: [
        AccountDetail(id: 1, accountNumber: '12****3456', typeOfAccount: 'Saving Account', accountLimit: 200000, originalLimit: 150000),
        AccountDetail(id: 2, accountNumber: '98****7654', typeOfAccount: 'Current Account', accountLimit: 60000, originalLimit: 40000),
        AccountDetail(id: 3, accountNumber: '56****1234', typeOfAccount: 'Saving Account', accountLimit: 200000, originalLimit: 150000),
        AccountDetail(id: 4, accountNumber: '34****9012', typeOfAccount: 'Current Account', accountLimit: 200000, originalLimit: 150000),
        AccountDetail(id: 5, accountNumber: '78****5678', typeOfAccount: 'Saving Account', accountLimit: 50000, originalLimit: 50000),
        AccountDetail(id: 6, accountNumber: '90****4321', typeOfAccount: 'Current Account', accountLimit: 120000, originalLimit: 100000),
      ],
      companyNames: [r['name']!, 'Clover Infotech Pvt. Ltd.', 'Wipro Technologies', 'Infosys BPO Ltd.', 'TCS Digital'],
      sisterCompanyNames: ['Clover Academy', 'Clover Solutions'],
    );
  }
}
