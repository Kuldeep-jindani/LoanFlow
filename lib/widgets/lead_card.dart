import 'package:flutter/material.dart';
import 'package:loanflow/models/lead_model.dart';
import 'package:loanflow/models/applicant_model.dart';
import 'package:intl/intl.dart';

class LeadCard extends StatelessWidget {
  final LeadModel lead;
  final ApplicantModel? primaryApplicant;
  final VoidCallback onTap;

  const LeadCard({
    super.key,
    required this.lead,
    this.primaryApplicant,
    required this.onTap,
  });

  Color _getStageColor(String stage, BuildContext context) {
    switch (stage) {
      case 'leads':
        return Theme.of(context).colorScheme.primary;
      case 'logged_in':
        return Color(0xFFF59E0B);
      case 'completed':
        return Color(0xFF10B981);
      case 'stage_update':
        return Color(0xFF8B5CF6);
      default:
        return Theme.of(context).colorScheme.primary;
    }
  }

  String _formatStage(String stage) {
    switch (stage) {
      case 'leads':
        return 'Lead';
      case 'logged_in':
        return 'Logged In';
      case 'completed':
        return 'Completed';
      case 'stage_update':
        return 'Stage Update';
      default:
        return stage;
    }
  }

  String _formatLoanType(String type) {
    switch (type) {
      case 'home':
        return 'Home Loan';
      case 'mortgage':
        return 'Mortgage';
      case 'self_construction':
        return 'Self Construction';
      default:
        return type;
    }
  }

  @override
  Widget build(BuildContext context) {
    final stageColor = _getStageColor(lead.stage, context);
    final dateFormat = DateFormat('dd MMM yyyy');

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      primaryApplicant?.fullName ?? 'No Applicant',
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(width: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: stageColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _formatStage(lead.stage),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: stageColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.account_balance, size: 16, color: Theme.of(context).colorScheme.primary),
                  SizedBox(width: 6),
                  Text(
                    _formatLoanType(lead.loanType),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  SizedBox(width: 16),
                  Icon(Icons.person, size: 16, color: Theme.of(context).colorScheme.primary),
                  SizedBox(width: 6),
                  Text(
                    lead.customerType == 'salaried' ? 'Salaried' : 'Self Employed',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              if (lead.stage == 'logged_in' && lead.valuationStatus != null) ...[
                SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      lead.valuationStatus == 'done' ? Icons.check_circle : Icons.pending,
                      size: 16,
                      color: lead.valuationStatus == 'done' ? Color(0xFF10B981) : Color(0xFFF59E0B),
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Valuation ${lead.valuationStatus == 'done' ? 'Done' : 'Pending'}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: lead.valuationStatus == 'done' ? Color(0xFF10B981) : Color(0xFFF59E0B),
                      ),
                    ),
                  ],
                ),
              ],
              SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 14, color: Theme.of(context).brightness == Brightness.light 
                    ? Color(0xFF64748B) 
                    : Color(0xFF94A3B8)),
                  SizedBox(width: 6),
                  Text(
                    'Updated: ${dateFormat.format(lead.updatedAt)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
