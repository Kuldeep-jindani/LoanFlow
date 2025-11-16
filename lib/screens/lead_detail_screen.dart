import 'package:flutter/material.dart';
import 'package:loanflow/models/lead_model.dart';
import 'package:loanflow/models/applicant_model.dart';
import 'package:loanflow/services/lead_service.dart';
import 'package:loanflow/services/applicant_service.dart';
import 'package:loanflow/screens/create_lead_screen.dart';
import 'package:intl/intl.dart';

class LeadDetailScreen extends StatefulWidget {
  final String leadId;

  const LeadDetailScreen({super.key, required this.leadId});

  @override
  State<LeadDetailScreen> createState() => _LeadDetailScreenState();
}

class _LeadDetailScreenState extends State<LeadDetailScreen> {
  LeadModel? _lead;
  List<ApplicantModel> _applicants = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    _lead = await LeadService.getLeadById(widget.leadId);
    _applicants = await ApplicantService.getApplicantsByLeadId(widget.leadId);
    setState(() => _isLoading = false);
  }

  String _formatLoanType(String type) {
    switch (type) {
      case 'home': return 'Home Loan';
      case 'mortgage': return 'Mortgage';
      case 'self_construction': return 'Self Construction';
      default: return type;
    }
  }

  String _formatStage(String stage) {
    switch (stage) {
      case 'leads': return 'Lead';
      case 'logged_in': return 'Logged In';
      case 'completed': return 'Completed';
      case 'stage_update': return 'Stage Update';
      default: return stage;
    }
  }

  Color _getStageColor(String stage) {
    switch (stage) {
      case 'leads': return Theme.of(context).colorScheme.primary;
      case 'logged_in': return Color(0xFFF59E0B);
      case 'completed': return Color(0xFF10B981);
      case 'stage_update': return Color(0xFF8B5CF6);
      default: return Theme.of(context).colorScheme.primary;
    }
  }

  Future<void> _deleteLead() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Lead'),
        content: Text('Are you sure you want to delete this lead?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      for (var applicant in _applicants) {
        await ApplicantService.deleteApplicant(applicant.id);
      }
      final success = await LeadService.deleteLead(widget.leadId);
      if (success && mounted) {
        Navigator.pop(context, true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text('Lead Details')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_lead == null) {
      return Scaffold(
        appBar: AppBar(title: Text('Lead Details')),
        body: Center(child: Text('Lead not found')),
      );
    }

    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');
    final primaryApplicant = _applicants.firstWhere((a) => a.isPrimary, orElse: () => _applicants.first);
    final coApplicants = _applicants.where((a) => !a.isPrimary).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Lead Details'),
        actions: [
          IconButton(
            icon: Icon(Icons.edit),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CreateLeadScreen(
                    existingLead: _lead,
                    existingApplicants: _applicants,
                  ),
                ),
              );
              _loadData();
            },
          ),
          IconButton(
            icon: Icon(Icons.delete),
            onPressed: _deleteLead,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Status', style: Theme.of(context).textTheme.titleMedium),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: _getStageColor(_lead!.stage).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _formatStage(_lead!.stage),
                            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: _getStageColor(_lead!.stage),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    _InfoRow(icon: Icons.account_balance, label: 'Loan Type', value: _formatLoanType(_lead!.loanType)),
                    SizedBox(height: 12),
                    _InfoRow(
                      icon: Icons.person,
                      label: 'Customer Type',
                      value: _lead!.customerType == 'salaried' ? 'Salaried' : 'Self Employed',
                    ),
                    if (_lead!.stage == 'logged_in' && _lead!.valuationStatus != null) ...[
                      SizedBox(height: 12),
                      _InfoRow(
                        icon: _lead!.valuationStatus == 'done' ? Icons.check_circle : Icons.pending,
                        label: 'Valuation',
                        value: _lead!.valuationStatus == 'done' ? 'Completed' : 'Pending',
                      ),
                    ],
                    if (_lead!.landValuePerSqft != null) ...[
                      SizedBox(height: 12),
                      _InfoRow(
                        icon: Icons.square_foot,
                        label: 'Land Value/Sq.Ft',
                        value: '₹${_lead!.landValuePerSqft!.toStringAsFixed(2)}',
                      ),
                    ],
                    if (_lead!.constructionValue != null) ...[
                      SizedBox(height: 12),
                      _InfoRow(
                        icon: Icons.construction,
                        label: 'Construction Value',
                        value: '₹${_lead!.constructionValue!.toStringAsFixed(2)}',
                      ),
                    ],
                    SizedBox(height: 16),
                    Divider(),
                    SizedBox(height: 8),
                    Text(
                      'Created: ${dateFormat.format(_lead!.createdAt)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Updated: ${dateFormat.format(_lead!.updatedAt)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 24),
            Text('Primary Applicant', style: Theme.of(context).textTheme.headlineMedium),
            SizedBox(height: 12),
            _ApplicantCard(applicant: primaryApplicant),
            if (coApplicants.isNotEmpty) ...[
              SizedBox(height: 24),
              Text('Co-Applicants', style: Theme.of(context).textTheme.headlineMedium),
              SizedBox(height: 12),
              ...coApplicants.map((coApplicant) => Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: _ApplicantCard(applicant: coApplicant),
              )),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ApplicantCard extends StatelessWidget {
  final ApplicantModel applicant;

  const _ApplicantCard({required this.applicant});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(applicant.fullName, style: Theme.of(context).textTheme.titleLarge),
            SizedBox(height: 16),
            _DetailRow(label: 'Father Name', value: applicant.fatherName),
            SizedBox(height: 8),
            _DetailRow(label: 'Mother Name', value: applicant.motherName),
            SizedBox(height: 8),
            _DetailRow(label: 'Spouse Name', value: applicant.spouseName),
            SizedBox(height: 12),
            Divider(),
            SizedBox(height: 12),
            _DetailRow(label: 'Aadhar', value: applicant.aadharNumber),
            SizedBox(height: 8),
            _DetailRow(label: 'PAN', value: applicant.panNumber),
            SizedBox(height: 8),
            _DetailRow(label: 'Mobile', value: applicant.mobileNumber),
            SizedBox(height: 12),
            Divider(),
            SizedBox(height: 12),
            _DetailRow(label: 'Property Address', value: applicant.propertyAddress),
            SizedBox(height: 8),
            _DetailRow(label: 'Current Address', value: applicant.currentAddress),
            if (applicant.itrUsername != null && applicant.itrUsername!.isNotEmpty) ...[
              SizedBox(height: 12),
              Divider(),
              SizedBox(height: 12),
              _DetailRow(label: 'ITR Username', value: applicant.itrUsername!),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
