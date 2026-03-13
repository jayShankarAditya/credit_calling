import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/header_widget.dart';
import '../widgets/segment_toggle.dart';
import '../widgets/company_chips_section.dart';
import '../widgets/validation_dialog.dart';
import '../services/api_service.dart';

class ReportDetailScreen extends StatefulWidget {
  final String proposalId;

  const ReportDetailScreen({
    super.key,
    required this.proposalId,
  });

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> {
  int _selectedSegment = 0;
  ReportDetail? _detail;
  bool _isLoading = true;
  String? _error;
  late TextEditingController _custIdController;
  late TextEditingController _proposalIdController;
  late TextEditingController _customerNameController;
  late TextEditingController _panController;

  @override
  void initState() {
    super.initState();
    _custIdController = TextEditingController();
    _proposalIdController = TextEditingController();
    _customerNameController = TextEditingController();
    _panController = TextEditingController();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final detail = await ApiService.fetchReportDetail(widget.proposalId);
      setState(() {
        _detail = detail;
        _custIdController.text = detail.custId;
        _proposalIdController.text = detail.proposalId;
        _customerNameController.text = detail.customerName;
        _panController.text = detail.panNo;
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
  void dispose() {
    _custIdController.dispose();
    _proposalIdController.dispose();
    _customerNameController.dispose();
    _panController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final detail = _detail;
    if (detail == null) return;

    if (detail.accounts.length > 5) {
      ValidationDialog.show(
        context,
        'List of accounts should not be more than 5.',
      );
      return;
    }

    try {
      final message = await ApiService.saveReport(
        proposalId: detail.proposalId,
        custId: _custIdController.text,
        customerName: _customerNameController.text,
        panNo: _panController.text,
        startDate: detail.startDate,
        endDate: detail.endDate,
        status: 'SUBMITTED',
        accounts: detail.accounts,
        companyNames: detail.companyNames,
        sisterCompanyNames: detail.sisterCompanyNames,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: AppColors.statusCompleted,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.statusFailed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _handleDraft() async {
    final detail = _detail;
    if (detail == null) return;

    try {
      final message = await ApiService.saveReport(
        proposalId: detail.proposalId,
        custId: _custIdController.text,
        customerName: _customerNameController.text,
        panNo: _panController.text,
        startDate: detail.startDate,
        endDate: detail.endDate,
        status: 'DRAFTED',
        accounts: detail.accounts,
        companyNames: detail.companyNames,
        sisterCompanyNames: detail.sisterCompanyNames,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: AppColors.statusDrafted,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.statusFailed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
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
          const SizedBox(height: 8),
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
                            Text('Failed to load report',
                                style: TextStyle(
                                    fontSize: 16, color: AppColors.grey600)),
                            const SizedBox(height: 8),
                            ElevatedButton.icon(
                              onPressed: _loadDetail,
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
                    : SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 40),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildCustomerHeader(),
                            const SizedBox(height: 32),
                            _buildAccountDetails(),
                            const SizedBox(height: 32),
                            _buildCompanyDetails(),
                            const SizedBox(height: 32),
                            _buildActionButtons(),
                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerHeader() {
    final dateFormat = DateFormat('dd-MMM-yyyy');
    final detail = _detail!;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.lightBlue.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightBlue),
      ),
      child: Column(
        children: [
          // Row 1: Cust ID + Proposal ID
          Row(
            children: [
              _buildFormField(
                label: 'Cust ID',
                required: true,
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: TextField(
                          controller: _custIdController,
                          decoration: const InputDecoration(
                            hintText: 'Enter Cust ID',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.arrow_forward,
                          color: AppColors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 40),
              _buildFormField(
                label: 'Proposal ID',
                required: true,
                child: SizedBox(
                  height: 44,
                  child: TextField(
                    controller: _proposalIdController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      hintText: 'Proposal ID',
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Row 2: Customer name + PAN
          Row(
            children: [
              _buildFormField(
                label: 'Customer name',
                required: true,
                child: SizedBox(
                  height: 44,
                  child: TextField(
                    controller: _customerNameController,
                    decoration: const InputDecoration(
                      hintText: 'Enter customer name',
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 40),
              _buildFormField(
                label: 'PAN no / Form 60',
                required: true,
                child: SizedBox(
                  height: 44,
                  child: TextField(
                    controller: _panController,
                    decoration: const InputDecoration(
                      hintText: 'Enter PAN no',
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Row 3: Date range
          Row(
            children: [
              _buildFormField(
                label: 'Date range',
                required: true,
                child: Row(
                  children: [
                    _buildDatePicker(
                      dateFormat.format(detail.startDate),
                      onTap: () => _pickDate(isStart: true),
                    ),
                    const SizedBox(width: 12),
                    _buildDatePicker(
                      dateFormat.format(detail.endDate),
                      onTap: () => _pickDate(isStart: false),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFormField({
    required String label,
    required bool required,
    required Widget child,
  }) {
    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 130,
            child: RichText(
              text: TextSpan(
                text: label,
                style: const TextStyle(
                  color: AppColors.black,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
                children: required
                    ? const [
                        TextSpan(
                          text: '*',
                          style: TextStyle(color: AppColors.statusFailed),
                        ),
                      ]
                    : null,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: child),
        ],
      ),
    );
  }

  Future<void> _pickDate({required bool isStart}) async {
    final detail = _detail!;
    final initial = isStart ? detail.startDate : detail.endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryBlue,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          detail.startDate = picked;
        } else {
          detail.endDate = picked;
        }
      });
    }
  }

  Widget _buildDatePicker(String dateText, {required VoidCallback onTap}) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.white,
            border: Border.all(color: AppColors.borderColor),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                dateText,
                style: const TextStyle(
                  color: AppColors.black,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.calendar_today,
                size: 16,
                color: AppColors.grey600,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAccountDetails() {
    final detail = _detail!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Account details',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.grey200),
          ),
          child: DataTable(
            columnSpacing: 24,
            headingRowColor: WidgetStateProperty.all(
              AppColors.lightBlue.withValues(alpha: 0.5),
            ),
            headingRowHeight: 52,
            dataRowMinHeight: 52,
            dataRowMaxHeight: 56,
            columns: const [
              DataColumn(label: Text('Account number')),
              DataColumn(label: Text('Type of account')),
              DataColumn(label: Text('Account limit (₹)')),
              DataColumn(label: Text('Original limit (₹)')),
            ],
            rows: detail.accounts.asMap().entries.map((entry) {
              final account = entry.value;
              return DataRow(
                cells: [
                  DataCell(Text(account.accountNumber)),
                  DataCell(Text(account.typeOfAccount)),
                  DataCell(_buildEditableCell(
                    account.accountLimit,
                    (val) {
                      setState(() {
                        account.accountLimit = val;
                      });
                    },
                  )),
                  DataCell(_buildEditableCell(
                    account.originalLimit,
                    (val) {
                      setState(() {
                        account.originalLimit = val;
                      });
                    },
                  )),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildEditableCell(double? value, ValueChanged<double?> onChanged) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value != null ? value.toStringAsFixed(0) : '________',
          style: TextStyle(
            color: value != null ? AppColors.black : AppColors.grey400,
            fontSize: 13,
            decoration: value == null ? TextDecoration.underline : null,
          ),
        ),
        const SizedBox(width: 8),
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => _showEditDialog(value, onChanged),
            child: Icon(
              Icons.edit,
              size: 16,
              color: AppColors.editIcon.withValues(alpha: 0.6),
            ),
          ),
        ),
      ],
    );
  }

  void _showEditDialog(double? currentValue, ValueChanged<double?> onChanged) {
    final controller = TextEditingController(
      text: currentValue?.toStringAsFixed(0) ?? '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Value'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            hintText: 'Enter amount',
            prefixText: '₹ ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(controller.text);
              onChanged(val);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Widget _buildCompanyDetails() {
    final detail = _detail!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Company details',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: 20),
        CompanyChipsSection(
          label: 'Company name',
          companies: detail.companyNames,
          onAdd: (name) {
            setState(() => detail.companyNames.add(name));
          },
          onRemove: (index) {
            setState(() => detail.companyNames.removeAt(index));
          },
        ),
        const SizedBox(height: 28),
        CompanyChipsSection(
          label: 'Sister company\nname',
          companies: detail.sisterCompanyNames,
          onAdd: (name) {
            setState(() => detail.sisterCompanyNames.add(name));
          },
          onRemove: (index) {
            setState(() => detail.sisterCompanyNames.removeAt(index));
          },
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Draft Button
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: ElevatedButton(
            onPressed: _handleDraft,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.draftButton,
              foregroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Draft',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(width: 20),
        // Submit Button
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: ElevatedButton(
            onPressed: _handleSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.submitButton,
              foregroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Submit',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
