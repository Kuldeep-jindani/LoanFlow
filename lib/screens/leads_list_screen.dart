import 'package:flutter/material.dart';
import 'package:loanflow/models/lead_model.dart';
import 'package:loanflow/models/applicant_model.dart';
import 'package:loanflow/services/lead_service.dart';
import 'package:loanflow/services/applicant_service.dart';
import 'package:loanflow/widgets/lead_card.dart';
import 'package:loanflow/screens/lead_detail_screen.dart';
import 'package:loanflow/screens/create_lead_screen.dart';

class LeadsListScreen extends StatefulWidget {
  final String? initialFilter;

  const LeadsListScreen({super.key, this.initialFilter});

  @override
  State<LeadsListScreen> createState() => _LeadsListScreenState();
}

class _LeadsListScreenState extends State<LeadsListScreen> {
  List<LeadModel> _allLeads = [];
  List<LeadModel> _filteredLeads = [];
  Map<String, ApplicantModel> _primaryApplicants = {};
  String _selectedFilter = 'all';
  bool _isLoading = true;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedFilter = widget.initialFilter ?? 'all';
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    _allLeads = await LeadService.getAllLeads();
    _applyFilter();
    
    for (var lead in _filteredLeads) {
      final applicant = await ApplicantService.getPrimaryApplicant(lead.id);
      if (applicant != null) {
        _primaryApplicants[lead.id] = applicant;
      }
    }
    
    setState(() => _isLoading = false);
  }

  void _applyFilter() {
    if (_selectedFilter == 'all') {
      _filteredLeads = List.from(_allLeads);
    } else {
      _filteredLeads = _allLeads.where((l) => l.stage == _selectedFilter).toList();
    }
    
    final query = _searchController.text.toLowerCase();
    if (query.isNotEmpty) {
      _filteredLeads = _filteredLeads.where((l) {
        final applicant = _primaryApplicants[l.id];
        return l.loanType.toLowerCase().contains(query) ||
               l.customerType.toLowerCase().contains(query) ||
               l.stage.toLowerCase().contains(query) ||
               (applicant?.fullName.toLowerCase().contains(query) ?? false);
      }).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('All Leads'),
      ),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search leads...',
                    prefixIcon: Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _applyFilter());
                          },
                        )
                      : null,
                  ),
                  onChanged: (value) => setState(() => _applyFilter()),
                ),
                SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChip(
                        label: 'All',
                        isSelected: _selectedFilter == 'all',
                        onTap: () {
                          setState(() {
                            _selectedFilter = 'all';
                            _applyFilter();
                          });
                        },
                      ),
                      SizedBox(width: 8),
                      _FilterChip(
                        label: 'Leads',
                        isSelected: _selectedFilter == 'leads',
                        onTap: () {
                          setState(() {
                            _selectedFilter = 'leads';
                            _applyFilter();
                          });
                        },
                      ),
                      SizedBox(width: 8),
                      _FilterChip(
                        label: 'Logged In',
                        isSelected: _selectedFilter == 'logged_in',
                        onTap: () {
                          setState(() {
                            _selectedFilter = 'logged_in';
                            _applyFilter();
                          });
                        },
                      ),
                      SizedBox(width: 8),
                      _FilterChip(
                        label: 'Completed',
                        isSelected: _selectedFilter == 'completed',
                        onTap: () {
                          setState(() {
                            _selectedFilter = 'completed';
                            _applyFilter();
                          });
                        },
                      ),
                      SizedBox(width: 8),
                      _FilterChip(
                        label: 'Stage Update',
                        isSelected: _selectedFilter == 'stage_update',
                        onTap: () {
                          setState(() {
                            _selectedFilter = 'stage_update';
                            _applyFilter();
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
              ? Center(child: CircularProgressIndicator())
              : _filteredLeads.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inbox, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No leads found',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadData,
                    child: ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _filteredLeads.length,
                      itemBuilder: (context, index) {
                        final lead = _filteredLeads[index];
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
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => CreateLeadScreen()),
          );
          _loadData();
        },
        child: Icon(Icons.add),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected 
            ? Theme.of(context).colorScheme.primary 
            : Theme.of(context).brightness == Brightness.light
              ? Color(0xFFF8FAFC)
              : Color(0xFF1E2430),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected 
              ? Theme.of(context).colorScheme.primary 
              : Theme.of(context).brightness == Brightness.light
                ? Color(0xFFE8EDF2)
                : Color(0xFF2A3340),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: isSelected 
              ? Colors.white 
              : Theme.of(context).brightness == Brightness.light
                ? Color(0xFF1C1C1C)
                : Color(0xFFE0E0E0),
          ),
        ),
      ),
    );
  }
}
