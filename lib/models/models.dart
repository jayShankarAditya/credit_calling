enum ReportStatus { completed, drafted, failed }

class Report {
  final String proposalId;
  final String custId;
  final String customerName;
  final String businessSegment;
  final String phoneNumber;
  final ReportStatus status;

  Report({
    required this.proposalId,
    required this.custId,
    required this.customerName,
    required this.businessSegment,
    required this.phoneNumber,
    required this.status,
  });
}

class AccountDetail {
  final int? id;
  final String accountNumber;
  final String typeOfAccount;
  double? accountLimit;
  double? originalLimit;

  AccountDetail({
    this.id,
    required this.accountNumber,
    required this.typeOfAccount,
    this.accountLimit,
    this.originalLimit,
  });
}

class ReportDetail {
  String custId;
  String proposalId;
  String customerName;
  String panNo;
  DateTime startDate;
  DateTime endDate;
  List<AccountDetail> accounts;
  List<String> companyNames;
  List<String> sisterCompanyNames;

  ReportDetail({
    required this.custId,
    required this.proposalId,
    required this.customerName,
    required this.panNo,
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
      default:
        return ReportStatus.drafted;
    }
  }

  static List<Report> getReports({String? search}) {
    var reports = _reportData.map((r) => Report(
      proposalId: r['proposalId']!,
      custId: r['custId']!,
      customerName: r['name']!,
      businessSegment: r['segment']!,
      phoneNumber: r['phone']!,
      status: _parseStatus(r['status']!),
    )).toList();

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

  static ReportDetail getReportDetail(String proposalId) {
    final r = _reportData.firstWhere(
      (r) => r['proposalId'] == proposalId,
      orElse: () => _reportData.first,
    );

    return ReportDetail(
      custId: r['custId']!,
      proposalId: r['proposalId']!,
      customerName: r['name']!,
      panNo: r['pan']!,
      startDate: DateTime(2024, 12, 22),
      endDate: DateTime(2025, 12, 21),
      accounts: [
        AccountDetail(id: 1, accountNumber: '2434343434343', typeOfAccount: 'Saving Account', accountLimit: 200000, originalLimit: 150000),
        AccountDetail(id: 2, accountNumber: '2434343434343', typeOfAccount: 'Over Draft Account', accountLimit: null, originalLimit: null),
        AccountDetail(id: 3, accountNumber: '2434343434343', typeOfAccount: 'Current Account', accountLimit: 200000, originalLimit: 150000),
        AccountDetail(id: 4, accountNumber: '2434343434343', typeOfAccount: 'Current Account', accountLimit: 200000, originalLimit: 150000),
      ],
      companyNames: ['Clover Infotech Pvt. Ltd.', 'Wipro Technologies', 'Infosys BPO Ltd.', 'TCS Digital'],
      sisterCompanyNames: ['Clover Academy', 'Clover Solutions'],
    );
  }
}
