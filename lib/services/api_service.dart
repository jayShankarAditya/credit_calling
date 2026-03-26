import '../models/models.dart';

class ApiService {
  /// Fetch all reports (static data, filtered locally)
  static Future<List<Report>> fetchReports({String? search}) async {
    // Simulate a brief load delay for natural UX
    await Future.delayed(const Duration(milliseconds: 300));
    return SampleData.getReports(search: search);
  }

  /// Fetch a single report detail by proposalId
  static Future<ReportDetail> fetchReportDetail(String proposalId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return SampleData.getReportDetail(proposalId);
  }

  /// Submit or draft a report (no-op with static data)
  static Future<String> saveReport({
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
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));
    SampleData.saveReport(
      oldProposalId: oldProposalId,
      proposalId: proposalId,
      custId: custId,
      customerName: customerName,
      businessSegment: businessSegment,
      startDate: startDate,
      endDate: endDate,
      status: status,
      accounts: accounts,
      companyNames: companyNames,
      sisterCompanyNames: sisterCompanyNames,
    );
    return status == 'SUBMITTED'
        ? 'Report submitted successfully'
        : 'Report saved as draft';
  }
}
