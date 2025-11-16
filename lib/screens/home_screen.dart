import 'package:flutter/material.dart';
import 'package:loanflow/models/lead_model.dart';
import 'package:loanflow/models/applicant_model.dart';
import 'package:loanflow/services/lead_service.dart';
import 'package:loanflow/services/applicant_service.dart';
import 'package:loanflow/widgets/stat_card.dart';
import 'package:loanflow/widgets/lead_card.dart';
import 'package:loanflow/screens/lead_detail_screen.dart';
import 'package:loanflow/screens/create_lead_screen.dart';
import 'package:loanflow/screens/leads_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<LeadModel> _allLeads = [];
  List<LeadModel> _recentLeads = [];
  Map<String, ApplicantModel> _primaryApplicants = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    _allLeads = await LeadService.getAllLeads();
    _recentLeads = _allLeads.take(5).toList();
    
    for (var lead in _recentLeads) {
      final applicant = await ApplicantService.getPrimaryApplicant(lead.id);
      if (applicant != null) {
        _primaryApplicants[lead.id] = applicant;
      }
    }
    
    setState(() => _isLoading = false);
  }

  int get _leadsCount => _allLeads.where((l) => l.stage == 'leads').length;
  int get _loggedInCount => _allLeads.where((l) => l.stage == 'logged_in').length;
  int get _completedCount => _allLeads.where((l) => l.stage == 'completed').length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('LoanFlow'),
        actions: [
          IconButton(
            icon: Icon(Icons.add_circle_outline),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => CreateLeadScreen()),
              );
              _loadData();
            },
          ),
        ],
      ),
      body: _isLoading
        ? Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _loadData,
            child: SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Overview', style: Theme.of(context).textTheme.headlineMedium),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Total Leads',
                          value: _allLeads.length.toString(),
                          icon: Icons.people,
                          iconColor: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          title: 'Active Leads',
                          value: _leadsCount.toString(),
                          icon: Icons.hourglass_empty,
                          iconColor: Theme.of(context).colorScheme.primary,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => LeadsListScreen(initialFilter: 'leads'),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Logged In',
                          value: _loggedInCount.toString(),
                          icon: Icons.task_alt,
                          iconColor: Color(0xFFF59E0B),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => LeadsListScreen(initialFilter: 'logged_in'),
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          title: 'Completed',
                          value: _completedCount.toString(),
                          icon: Icons.check_circle,
                          iconColor: Color(0xFF10B981),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => LeadsListScreen(initialFilter: 'completed'),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Recent Leads', style: Theme.of(context).textTheme.headlineMedium),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => LeadsListScreen()),
                          );
                        },
                        child: Text('View All'),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  if (_recentLeads.isEmpty)
                    Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Column(
                          children: [
                            Icon(Icons.inbox, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              'No leads yet',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: _recentLeads.length,
                      itemBuilder: (context, index) {
                        final lead = _recentLeads[index];
                        final applicant = _primaryApplicants[lead.id];
                        return LeadCard(
                          lead: lead,
                          primaryApplicant: applicant,
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => LeadDetailScreen(leadId: lead.id),
                              ),
                            );
                            _loadData();
                          },
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
    );
  }
}
