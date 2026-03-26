import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/header_widget.dart';
import '../widgets/segment_toggle.dart';
import '../widgets/bank_segment_toggle.dart';
import '../widgets/company_chips_section.dart';
import '../widgets/validation_dialog.dart';
import '../services/api_service.dart';

class ReportDetailScreen extends StatefulWidget {
  final String proposalId;
  final bool isNew;

  const ReportDetailScreen({
    super.key,
    required this.proposalId,
    this.isNew = false,
  });

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> {
  int _selectedSegment = 0;
  int _selectedBankSegment = 0;
  ReportDetail? _detail;
  bool _isLoading = true;
  String? _error;
  late TextEditingController _custIdController;
  late TextEditingController _proposalIdController;
  late TextEditingController _customerNameController;
  late TextEditingController _businessSegmentController;
  bool _isNewRequest = false;
  bool _isCustIdFetched = true;
  final Map<String, TextEditingController> _accLimitCtrls = {};
  final Map<String, TextEditingController> _origLimitCtrls = {};
  final Map<String, FocusNode> _accLimitFocusNodes = {};

  @override
  void initState() {
    super.initState();
    _custIdController = TextEditingController();
    _proposalIdController = TextEditingController();
    _customerNameController = TextEditingController();
    _businessSegmentController = TextEditingController();

    _isNewRequest = widget.isNew;
    _isCustIdFetched = !_isNewRequest;

    if (_isNewRequest) {
      _isLoading = false;
    } else {
      _loadDetail();
    }
  }

  void _generateMockDetail() {
    final now = DateTime.now();
    setState(() {
      _customerNameController.text = "Generated Corp Pvt Ltd";
      _businessSegmentController.text = "Finance";
      
      _detail = ReportDetail(
        custId: _custIdController.text,
        proposalId: _proposalIdController.text,
        customerName: _customerNameController.text,
        businessSegment: _businessSegmentController.text,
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
        companyNames: [_customerNameController.text, 'Clover Corp', 'Tech Solutions'],
        sisterCompanyNames: ['Sister Corp A'],
      );
      
      for (var acc in _detail!.accounts) {
        if (acc.typeOfAccount.toLowerCase().contains('current')) {
          acc.isSelected = true;
        }
      }
      _detail!.accounts.sort((a, b) => a.typeOfAccount.compareTo(b.typeOfAccount));
      
      _isCustIdFetched = true;
    });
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
        _businessSegmentController.text = detail.businessSegment;
        
        if (detail.customerName.isNotEmpty && !detail.companyNames.contains(detail.customerName)) {
          detail.companyNames.insert(0, detail.customerName);
        }

        if (_isNewRequest) {
          for (var acc in detail.accounts) {
             if (acc.typeOfAccount.toLowerCase().contains('current')) acc.isSelected = true;
          }
        }
        detail.accounts.sort((a, b) => a.typeOfAccount.compareTo(b.typeOfAccount));
        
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
    _businessSegmentController.dispose();
    for (var c in _accLimitCtrls.values) { c.dispose(); }
    for (var c in _origLimitCtrls.values) { c.dispose(); }
    for (var f in _accLimitFocusNodes.values) { f.dispose(); }
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final detail = _detail;
    if (detail == null) return;

    final selectedAccounts = detail.accounts.where((a) => a.isSelected).length;

    if (selectedAccounts > 5) {
      ValidationDialog.show(
        context,
        'Max 5 accounts can be selected.',
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: AppColors.primaryBlue),
      ),
    );
    await Future.delayed(const Duration(seconds: 5));
    if (mounted) {
      Navigator.pop(context); // pop loading dialog
    }

    try {
      detail.proposalId = _proposalIdController.text;
      detail.custId = _custIdController.text;
      detail.customerName = _customerNameController.text;
      detail.businessSegment = _businessSegmentController.text;

      await ApiService.saveReport(
        oldProposalId: widget.proposalId,
        proposalId: detail.proposalId,
        custId: detail.custId,
        customerName: detail.customerName,
        businessSegment: detail.businessSegment,
        startDate: detail.startDate,
        endDate: detail.endDate,
        status: 'UNDER-PROCESS',
        accounts: detail.accounts,
        companyNames: detail.companyNames,
        sisterCompanyNames: detail.sisterCompanyNames,
      );
      if (mounted) {
        Navigator.pop(context);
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
      detail.proposalId = _proposalIdController.text;
      detail.custId = _custIdController.text;
      detail.customerName = _customerNameController.text;
      detail.businessSegment = _businessSegmentController.text;

      final message = await ApiService.saveReport(
        oldProposalId: widget.proposalId,
        proposalId: detail.proposalId,
        custId: detail.custId,
        customerName: detail.customerName,
        businessSegment: detail.businessSegment,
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
          if (_selectedSegment == 0) ...[
            BankSegmentToggle(
              selectedIndex: _selectedBankSegment,
              onChanged: (index) {
                setState(() => _selectedBankSegment = index);
              },
            ),
            const SizedBox(height: 16),
          ],
          if (_selectedSegment != 0) const SizedBox(height: 8),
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
                            if (_isCustIdFetched && _detail != null) ...[
                              const SizedBox(height: 32),
                              _buildAccountDetails(),
                              const SizedBox(height: 32),
                              _buildCompanyDetails(),
                              const SizedBox(height: 32),
                              _buildActionButtons(),
                            ],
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
                      child: GestureDetector(
                        onTap: () {
                           if (_custIdController.text.isNotEmpty && _isNewRequest && !_isCustIdFetched) {
                             _generateMockDetail();
                           } else if (_custIdController.text.isNotEmpty && !_isNewRequest) {
                             setState(() {
                               _customerNameController.text = "Generated Corp Pvt Ltd";
                               _businessSegmentController.text = "Finance";
                             });
                           }
                        },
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
                    ),
                  ],
                ),
              ),
              if (_isCustIdFetched) ...[
                const SizedBox(width: 40),
                _buildFormField(
                  label: 'Proposal ID',
                  required: false,
                  child: SizedBox(
                    height: 44,
                    child: TextField(
                      controller: _proposalIdController,
                      readOnly: false,
                      decoration: const InputDecoration(
                        hintText: 'Proposal ID',
                      ),
                      onChanged: (val) {
                        if (_detail != null) {
                          _detail!.proposalId = val;
                        }
                      },
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (_isCustIdFetched) ...[
            const SizedBox(height: 20),
            // Row 2: Customer name + Business Segment
            Row(
              children: [
                _buildFormField(
                  label: 'Customer name',
                  required: true,
                  child: SizedBox(
                    height: 44,
                    child: TextField(
                      controller: _customerNameController,
                      readOnly: true,
                      decoration: InputDecoration(
                        hintText: 'Enter customer name',
                        fillColor: AppColors.grey200,
                        filled: true,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 40),
                _buildFormField(
                  label: 'Business Segment',
                  required: true,
                  child: SizedBox(
                    height: 44,
                    child: DropdownButtonFormField<String>(
                      initialValue: _businessSegmentController.text.isNotEmpty && ['Manufacturing', 'IT services', 'Retail', 'Finance', 'Healthcare'].contains(_businessSegmentController.text) ? _businessSegmentController.text : null,
                      items: const ['Manufacturing', 'IT services', 'Retail', 'Finance', 'Healthcare']
                          .map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 14))))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          _businessSegmentController.text = val;
                          if (_detail != null) _detail!.businessSegment = val;
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'Select segment',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.borderColor)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.borderColor)),
                      ),
                      icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.grey600),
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
                        _detail != null ? dateFormat.format(_detail!.startDate) : '',
                        onTap: () => _pickDate(isStart: true),
                      ),
                      const SizedBox(width: 12),
                      _buildDatePicker(
                        _detail != null ? dateFormat.format(_detail!.endDate) : '',
                        onTap: () => _pickDate(isStart: false),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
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
          height: 350,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.grey200),
          ),
          child: Column(
            children: [
              Container(
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.lightBlue.withValues(alpha: 0.5),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(11)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    SizedBox(width: 60, child: Row(
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: Checkbox(
                            value: detail.accounts.isNotEmpty && detail.accounts.every((a) => a.isSelected),
                            onChanged: (val) {
                              if (val == true) {
                                int selected = 0;
                                for (var a in detail.accounts) {
                                  if (selected < 5 && !a.typeOfAccount.toLowerCase().contains('saving')) {
                                    // Let saving accounts be selectable? Yes. 
                                    a.isSelected = true;
                                    selected++;
                                  } else if (selected < 5) {
                                    a.isSelected = true;
                                    selected++;
                                  } else {
                                    a.isSelected = false;
                                  }
                                }
                                if (detail.accounts.length > 5) {
                                  ValidationDialog.show(context, 'Max 5 accounts can be selected.');
                                }
                              } else {
                                for (var a in detail.accounts) {
                                  a.isSelected = false;
                                }
                              }
                              setState(() {});
                            },
                            activeColor: AppColors.primaryBlue,
                          ),
                        ),
                      ],
                    )),
                    Expanded(child: Text('Account number', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.grey600))),
                    Expanded(child: Text('Type of account', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.grey600))),
                    SizedBox(width: 70, child: Text('CC/OD', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.grey600))),
                    Expanded(child: Text('Account limit (₹)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.grey600))),
                    Expanded(child: Text('Original limit (₹)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.grey600))),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: detail.accounts.map((account) {
                      final isSavings = account.typeOfAccount.toLowerCase().contains('saving');
                      return Container(
                        height: 52,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          border: Border(bottom: BorderSide(color: AppColors.grey200)),
                        ),
                        child: Row(
                          children: [
                            SizedBox(width: 60, child: Align(alignment: Alignment.centerLeft, child: Checkbox(
                              value: account.isSelected,
                              onChanged: (val) {
                                if (val == true) {
                                  if (detail.accounts.where((a) => a.isSelected).length >= 5) {
                                    ValidationDialog.show(context, 'Max 5 accounts can be selected.');
                                    return;
                                  }
                                }
                                setState(() {
                                  account.isSelected = val ?? false;
                                });
                              },
                              activeColor: AppColors.primaryBlue,
                            ))),
                            Expanded(child: Text(account.accountNumber, style: const TextStyle(fontSize: 14))),
                            Expanded(child: Text(account.typeOfAccount, style: const TextStyle(fontSize: 14))),
                            SizedBox(width: 70, child: Align(alignment: Alignment.centerLeft, child: Switch(
                              value: isSavings ? false : account.isCCOD,
                              onChanged: isSavings ? null : (val) {
                                setState(() {
                                  account.isCCOD = val;
                                  if (val) {
                                    account.originalLimit ??= 40000;
                                    account.accountLimit ??= account.originalLimit! + 20000;
                                    _accLimitFocusNodes.putIfAbsent(account.accountNumber, () => FocusNode());
                                    WidgetsBinding.instance.addPostFrameCallback((_) {
                                      _accLimitFocusNodes[account.accountNumber]?.requestFocus();
                                    });
                                  }
                                });
                              },
                              activeThumbColor: AppColors.primaryBlue,
                            ))),
                            Expanded(child: isSavings ? const SizedBox.shrink() : _buildEditableCell(account, true)),
                            Expanded(child: isSavings ? const SizedBox.shrink() : _buildEditableCell(account, false)),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEditableCell(AccountDetail account, bool isAccountLimit) {
    if (account.isCCOD) {
      if (!_accLimitCtrls.containsKey(account.accountNumber)) {
        _accLimitCtrls[account.accountNumber] = TextEditingController(text: account.accountLimit?.toStringAsFixed(0) ?? '');
      }
      if (!_origLimitCtrls.containsKey(account.accountNumber)) {
        _origLimitCtrls[account.accountNumber] = TextEditingController(text: account.originalLimit?.toStringAsFixed(0) ?? '');
      }
      if (!_accLimitFocusNodes.containsKey(account.accountNumber)) {
        _accLimitFocusNodes[account.accountNumber] = FocusNode();
      }

      final ctrl = isAccountLimit ? _accLimitCtrls[account.accountNumber]! : _origLimitCtrls[account.accountNumber]!;
      
      final currentVal = isAccountLimit ? account.accountLimit : account.originalLimit;
      if (ctrl.text != (currentVal?.toStringAsFixed(0) ?? '')) {
         ctrl.text = currentVal?.toStringAsFixed(0) ?? '';
      }

      return SizedBox(
        height: 36,
        child: Focus(
          onFocusChange: (focused) {
            if (!focused) {
              final numVal = double.tryParse(ctrl.text);
              if (isAccountLimit) {
                account.accountLimit = numVal;
              } else {
                account.originalLimit = numVal;
              }
            }
          },
          child: TextField(
            controller: ctrl,
            focusNode: isAccountLimit ? _accLimitFocusNodes[account.accountNumber] : null,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 13),
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            ),
            onChanged: (val) {
               final numVal = double.tryParse(val);
               if (isAccountLimit) {
                 account.accountLimit = numVal;
               } else {
                 account.originalLimit = numVal;
               }
            },
          ),
        ),
      );
    }
    
    final value = isAccountLimit ? account.accountLimit : account.originalLimit;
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
      ],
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
          lockedIndex: 0,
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
