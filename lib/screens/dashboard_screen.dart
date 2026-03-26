import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/header_widget.dart';
import '../widgets/segment_toggle.dart';
import '../screens/coming_soon_screen.dart';
import '../screens/report_detail_screen.dart';
import '../services/api_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedSegment = 0; // 0 = SME, 1 = Retail
  String _searchQuery = '';
  List<Report> _reports = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final reports = await ApiService.fetchReports(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
      );
      setState(() {
        _reports = reports;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HeaderWidget(),
          SegmentToggle(
            selectedIndex: _selectedSegment,
            onChanged: (index) {
              setState(() => _selectedSegment = index);
            },
          ),
          if (_selectedSegment != 0) const SizedBox(height: 8),
          // Show Coming Soon for Retail
          if (_selectedSegment == 1)
            const Expanded(child: ComingSoonScreen())
          else
            Expanded(child: _buildDashboardContent()),
        ],
      ),
    );
  }

  Widget _buildDashboardContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: [
          // Action Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ElevatedButton.icon(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ReportDetailScreen(proposalId: '', isNew: true),
                    ),
                  );
                  _loadReports();
                },
                icon: const Icon(Icons.add, size: 20),
                label: const Text('New Request'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              Row(
                children: [
                  SizedBox(
                    width: 320,
                    height: 44,
                    child: TextField(
                      onChanged: (val) {
                        _searchQuery = val;
                      },
                      onSubmitted: (_) => _loadReports(),
                      decoration: InputDecoration(
                        hintText: 'Search by Cust ID',
                        hintStyle: TextStyle(
                          color: AppColors.grey400,
                          fontSize: 13,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        suffixIcon: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: _loadReports,
                            child: Container(
                              margin: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: AppColors.primaryBlue,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Icon(
                                Icons.search,
                                color: AppColors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: AppColors.borderColor),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.refresh, color: AppColors.white),
                      onPressed: _loadReports,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Data Table or loading/error state
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryBlue,
                    ),
                  )
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.error_outline,
                                size: 48, color: AppColors.statusFailed),
                            const SizedBox(height: 12),
                            Text(
                              'Failed to load reports',
                              style: TextStyle(
                                fontSize: 16,
                                color: AppColors.grey600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton.icon(
                              onPressed: _loadReports,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Retry'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryBlue,
                                foregroundColor: AppColors.white,
                              ),
                            ),
                          ],
                        ),
                      )
                    : Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.grey200),
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return SingleChildScrollView(
                              scrollDirection: Axis.vertical,
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minWidth: constraints.maxWidth,
                                  ),
                                  child: _buildDataTable(),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildDataTable() {
    return DataTable(
      showCheckboxColumn: false,
      columnSpacing: 24,
      headingRowColor: WidgetStateProperty.all(
        AppColors.lightBlue.withValues(alpha: 0.5),
      ),
      headingRowHeight: 52,
      dataRowMinHeight: 52,
      dataRowMaxHeight: 56,
      columns: const [
        DataColumn(label: Text('Proposal ID')),
        DataColumn(label: Text('Cust ID')),
        DataColumn(label: Text('Customer name')),
        DataColumn(label: Text('Business Segment')),
        DataColumn(label: Text('Created at')),
        DataColumn(label: Text('Processed at')),
        DataColumn(label: Text('Status')),
        DataColumn(label: Text('Action')),
      ],
      rows: _reports.map((report) {
        return DataRow(
          onSelectChanged: (_) async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ReportDetailScreen(
                  proposalId: report.proposalId,
                ),
              ),
            );
            // Refresh the list when returning from detail
            _loadReports();
          },
          cells: [
            DataCell(Text(report.proposalId)),
            DataCell(Text(report.custId)),
            DataCell(Text(report.customerName)),
            DataCell(Text(report.businessSegment)),
            DataCell(Text(report.status == ReportStatus.drafted || report.status == ReportStatus.underProcess ? '' : DateFormat('dd-MMM-yyyy HH:mm:ss').format(report.createdAt))),
            DataCell(Text(report.status == ReportStatus.drafted || report.status == ReportStatus.underProcess ? '' : DateFormat('dd-MMM-yyyy HH:mm:ss').format(report.processedAt))),
            DataCell(_buildStatusBadge(report.status)),
            DataCell(_buildAction(report.status)),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildStatusBadge(ReportStatus status) {
    Color color;
    String label;
    IconData icon;

    switch (status) {
      case ReportStatus.completed:
        color = AppColors.statusCompleted;
        label = 'COMPLETED';
        icon = Icons.check_circle;
      case ReportStatus.drafted:
        color = AppColors.statusDrafted;
        label = 'DRAFTED';
        icon = Icons.edit_note;
      case ReportStatus.failed:
        color = AppColors.statusFailed;
        label = 'FAILED';
        icon = Icons.error;
      case ReportStatus.underProcess:
        color = AppColors.primaryBlue;
        label = 'UNDER-PROCESS';
        icon = Icons.sync;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildAction(ReportStatus status) {
    if (status == ReportStatus.completed) {
      return SizedBox(
        width: 120,
        child: ElevatedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.download, size: 16),
          label: const Text('Download'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryBlue,
            foregroundColor: AppColors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      );
    } else if (status == ReportStatus.failed) {
      return SizedBox(
        width: 120,
        child: ElevatedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.refresh, size: 16),
          label: const Text('Re-trigger'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryBlue,
            foregroundColor: AppColors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
