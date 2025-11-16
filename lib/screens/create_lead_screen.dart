import 'package:flutter/material.dart';
import 'package:loanflow/models/lead_model.dart';
import 'package:loanflow/models/applicant_model.dart';
import 'package:loanflow/services/lead_service.dart';
import 'package:loanflow/services/applicant_service.dart';
import 'package:loanflow/services/user_service.dart';
import 'package:loanflow/screens/ocr_camera_screen.dart';

class CreateLeadScreen extends StatefulWidget {
  final LeadModel? existingLead;
  final List<ApplicantModel>? existingApplicants;

  const CreateLeadScreen({super.key, this.existingLead, this.existingApplicants});

  @override
  State<CreateLeadScreen> createState() => _CreateLeadScreenState();
}

class _CreateLeadScreenState extends State<CreateLeadScreen> {
  int _currentStep = 0;
  final _formKey = GlobalKey<FormState>();
  
  String _loanType = 'home';
  String _customerType = 'salaried';
  String _stage = 'leads';
  String? _valuationStatus;
  double? _landValuePerSqft;
  double? _constructionValue;
  
  final _primaryApplicant = <String, TextEditingController>{
    'fullName': TextEditingController(),
    'fatherName': TextEditingController(),
    'motherName': TextEditingController(),
    'spouseName': TextEditingController(),
    'aadharNumber': TextEditingController(),
    'panNumber': TextEditingController(),
    'mobileNumber': TextEditingController(),
    'propertyAddress': TextEditingController(),
    'currentAddress': TextEditingController(),
    'itrUsername': TextEditingController(),
    'itrPassword': TextEditingController(),
  };
  
  final List<Map<String, TextEditingController>> _coApplicants = [];

  @override
  void initState() {
    super.initState();
    if (widget.existingLead != null) {
      _loanType = widget.existingLead!.loanType;
      _customerType = widget.existingLead!.customerType;
      _stage = widget.existingLead!.stage;
      _valuationStatus = widget.existingLead!.valuationStatus;
      _landValuePerSqft = widget.existingLead!.landValuePerSqft;
      _constructionValue = widget.existingLead!.constructionValue;
      
      if (widget.existingApplicants != null) {
        for (var applicant in widget.existingApplicants!) {
          if (applicant.isPrimary) {
            _primaryApplicant['fullName']!.text = applicant.fullName;
            _primaryApplicant['fatherName']!.text = applicant.fatherName;
            _primaryApplicant['motherName']!.text = applicant.motherName;
            _primaryApplicant['spouseName']!.text = applicant.spouseName;
            _primaryApplicant['aadharNumber']!.text = applicant.aadharNumber;
            _primaryApplicant['panNumber']!.text = applicant.panNumber;
            _primaryApplicant['mobileNumber']!.text = applicant.mobileNumber;
            _primaryApplicant['propertyAddress']!.text = applicant.propertyAddress;
            _primaryApplicant['currentAddress']!.text = applicant.currentAddress;
            _primaryApplicant['itrUsername']!.text = applicant.itrUsername ?? '';
            _primaryApplicant['itrPassword']!.text = applicant.itrPassword ?? '';
          } else {
            final coApplicantControllers = _createCoApplicantControllers();
            coApplicantControllers['fullName']!.text = applicant.fullName;
            coApplicantControllers['fatherName']!.text = applicant.fatherName;
            coApplicantControllers['motherName']!.text = applicant.motherName;
            coApplicantControllers['spouseName']!.text = applicant.spouseName;
            coApplicantControllers['aadharNumber']!.text = applicant.aadharNumber;
            coApplicantControllers['panNumber']!.text = applicant.panNumber;
            coApplicantControllers['mobileNumber']!.text = applicant.mobileNumber;
            coApplicantControllers['propertyAddress']!.text = applicant.propertyAddress;
            coApplicantControllers['currentAddress']!.text = applicant.currentAddress;
            _coApplicants.add(coApplicantControllers);
          }
        }
      }
    }
  }

  @override
  void dispose() {
    _primaryApplicant.values.forEach((controller) => controller.dispose());
    for (var coApplicant in _coApplicants) {
      coApplicant.values.forEach((controller) => controller.dispose());
    }
    super.dispose();
  }

  Map<String, TextEditingController> _createCoApplicantControllers() => {
    'fullName': TextEditingController(),
    'fatherName': TextEditingController(),
    'motherName': TextEditingController(),
    'spouseName': TextEditingController(),
    'aadharNumber': TextEditingController(),
    'panNumber': TextEditingController(),
    'mobileNumber': TextEditingController(),
    'propertyAddress': TextEditingController(),
    'currentAddress': TextEditingController(),
  };

  Future<void> _scanDocument(String docType, bool isPrimary, int? coApplicantIndex) async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(builder: (context) => OCRCameraScreen(documentType: docType)),
    );
    
    if (result != null) {
      final controllers = isPrimary ? _primaryApplicant : _coApplicants[coApplicantIndex!];
      
      if (docType == 'aadhar') {
        if (result['aadhar'] != null) controllers['aadharNumber']?.text = result['aadhar']!;
        if (result['name'] != null && controllers['fullName']!.text.isEmpty) {
          controllers['fullName']?.text = result['name']!;
        }
        if (result['father_name'] != null && controllers['fatherName']!.text.isEmpty) {
          controllers['fatherName']?.text = result['father_name']!;
        }
        if (result['address'] != null && controllers['currentAddress']!.text.isEmpty) {
          controllers['currentAddress']?.text = result['address']!;
        }
      } else {
        if (result['pan'] != null) controllers['panNumber']?.text = result['pan']!;
        if (result['name'] != null && controllers['fullName']!.text.isEmpty) {
          controllers['fullName']?.text = result['name']!;
        }
        if (result['father_name'] != null && controllers['fatherName']!.text.isEmpty) {
          controllers['fatherName']?.text = result['father_name']!;
        }
      }
      
      setState(() {});
    }
  }

  Future<void> _saveLead() async {
    if (!_formKey.currentState!.validate()) return;

    final user = await UserService.getCurrentUser();
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('User not found')),
        );
      }
      return;
    }

    final leadId = widget.existingLead?.id ?? 'lead_${DateTime.now().millisecondsSinceEpoch}';
    final lead = LeadModel(
      id: leadId,
      createdByUserId: user.id,
      loanType: _loanType,
      customerType: _customerType,
      stage: _stage,
      valuationStatus: _valuationStatus,
      landValuePerSqft: _landValuePerSqft,
      constructionValue: _constructionValue,
      createdAt: widget.existingLead?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    bool success;
    if (widget.existingLead != null) {
      success = await LeadService.updateLead(lead);
      if (success && widget.existingApplicants != null) {
        for (var applicant in widget.existingApplicants!) {
          await ApplicantService.deleteApplicant(applicant.id);
        }
      }
    } else {
      success = await LeadService.createLead(lead);
    }

    if (success) {
      final primaryApplicant = ApplicantModel(
        id: 'app_${leadId}_primary',
        leadId: leadId,
        isPrimary: true,
        fullName: _primaryApplicant['fullName']!.text,
        fatherName: _primaryApplicant['fatherName']!.text,
        motherName: _primaryApplicant['motherName']!.text,
        spouseName: _primaryApplicant['spouseName']!.text,
        aadharNumber: _primaryApplicant['aadharNumber']!.text,
        panNumber: _primaryApplicant['panNumber']!.text,
        mobileNumber: _primaryApplicant['mobileNumber']!.text,
        propertyAddress: _primaryApplicant['propertyAddress']!.text,
        currentAddress: _primaryApplicant['currentAddress']!.text,
        itrUsername: _customerType == 'self_employed' ? _primaryApplicant['itrUsername']!.text : null,
        itrPassword: _customerType == 'self_employed' ? _primaryApplicant['itrPassword']!.text : null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      await ApplicantService.createApplicant(primaryApplicant);

      for (var i = 0; i < _coApplicants.length; i++) {
        final coApplicant = ApplicantModel(
          id: 'app_${leadId}_co_$i',
          leadId: leadId,
          isPrimary: false,
          fullName: _coApplicants[i]['fullName']!.text,
          fatherName: _coApplicants[i]['fatherName']!.text,
          motherName: _coApplicants[i]['motherName']!.text,
          spouseName: _coApplicants[i]['spouseName']!.text,
          aadharNumber: _coApplicants[i]['aadharNumber']!.text,
          panNumber: _coApplicants[i]['panNumber']!.text,
          mobileNumber: _coApplicants[i]['mobileNumber']!.text,
          propertyAddress: _coApplicants[i]['propertyAddress']!.text,
          currentAddress: _coApplicants[i]['currentAddress']!.text,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        await ApplicantService.createApplicant(coApplicant);
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save lead')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingLead != null ? 'Edit Lead' : 'Create Lead'),
      ),
      body: Form(
        key: _formKey,
        child: Stepper(
          type: StepperType.horizontal,
          currentStep: _currentStep,
          onStepContinue: () {
            if (_currentStep < 3) {
              setState(() => _currentStep++);
            } else {
              _saveLead();
            }
          },
          onStepCancel: () {
            if (_currentStep > 0) {
              setState(() => _currentStep--);
            } else {
              Navigator.pop(context);
            }
          },
          controlsBuilder: (context, details) => Padding(
            padding: EdgeInsets.only(top: 24),
            child: Row(
              children: [
                ElevatedButton(
                  onPressed: details.onStepContinue,
                  child: Text(_currentStep == 3 ? 'Save' : 'Continue'),
                ),
                SizedBox(width: 12),
                OutlinedButton(
                  onPressed: details.onStepCancel,
                  child: Text(_currentStep == 0 ? 'Cancel' : 'Back'),
                ),
              ],
            ),
          ),
          steps: [
            Step(
              title: Text('Type'),
              isActive: _currentStep >= 0,
              state: _currentStep > 0 ? StepState.complete : StepState.indexed,
              content: _buildStep1(),
            ),
            Step(
              title: Text('Primary'),
              isActive: _currentStep >= 1,
              state: _currentStep > 1 ? StepState.complete : StepState.indexed,
              content: _buildStep2(),
            ),
            Step(
              title: Text('Co-App'),
              isActive: _currentStep >= 2,
              state: _currentStep > 2 ? StepState.complete : StepState.indexed,
              content: _buildStep3(),
            ),
            Step(
              title: Text('Status'),
              isActive: _currentStep >= 3,
              content: _buildStep4(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Loan Type', style: Theme.of(context).textTheme.titleMedium),
      SizedBox(height: 12),
      _RadioTile(
        title: 'Home Loan',
        value: 'home',
        groupValue: _loanType,
        onChanged: (value) => setState(() => _loanType = value!),
      ),
      _RadioTile(
        title: 'Mortgage Loan',
        value: 'mortgage',
        groupValue: _loanType,
        onChanged: (value) => setState(() => _loanType = value!),
      ),
      _RadioTile(
        title: 'Self Construction Loan',
        value: 'self_construction',
        groupValue: _loanType,
        onChanged: (value) => setState(() => _loanType = value!),
      ),
      SizedBox(height: 24),
      Text('Customer Type', style: Theme.of(context).textTheme.titleMedium),
      SizedBox(height: 12),
      _RadioTile(
        title: 'Salaried',
        value: 'salaried',
        groupValue: _customerType,
        onChanged: (value) => setState(() => _customerType = value!),
      ),
      _RadioTile(
        title: 'Self Employed',
        value: 'self_employed',
        groupValue: _customerType,
        onChanged: (value) => setState(() => _customerType = value!),
      ),
    ],
  );

  Widget _buildStep2() => SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Primary Applicant', style: Theme.of(context).textTheme.titleMedium),
            Row(
              children: [
                IconButton(
                  icon: Icon(Icons.credit_card, color: Theme.of(context).colorScheme.primary),
                  onPressed: () => _scanDocument('aadhar', true, null),
                  tooltip: 'Scan Aadhar',
                ),
                IconButton(
                  icon: Icon(Icons.badge, color: Theme.of(context).colorScheme.primary),
                  onPressed: () => _scanDocument('pan', true, null),
                  tooltip: 'Scan PAN',
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: 16),
        ..._buildApplicantFields(_primaryApplicant, true),
      ],
    ),
  );

  List<Widget> _buildApplicantFields(Map<String, TextEditingController> controllers, bool isPrimary) => [
    TextFormField(
      controller: controllers['fullName'],
      decoration: InputDecoration(labelText: 'Full Name'),
      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
    ),
    SizedBox(height: 16),
    TextFormField(
      controller: controllers['fatherName'],
      decoration: InputDecoration(labelText: 'Father Name'),
      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
    ),
    SizedBox(height: 16),
    TextFormField(
      controller: controllers['motherName'],
      decoration: InputDecoration(labelText: 'Mother Name'),
      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
    ),
    SizedBox(height: 16),
    TextFormField(
      controller: controllers['spouseName'],
      decoration: InputDecoration(labelText: 'Spouse Name'),
      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
    ),
    SizedBox(height: 16),
    TextFormField(
      controller: controllers['aadharNumber'],
      decoration: InputDecoration(labelText: 'Aadhar Number'),
      keyboardType: TextInputType.number,
      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
    ),
    SizedBox(height: 16),
    TextFormField(
      controller: controllers['panNumber'],
      decoration: InputDecoration(labelText: 'PAN Number'),
      textCapitalization: TextCapitalization.characters,
      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
    ),
    SizedBox(height: 16),
    TextFormField(
      controller: controllers['mobileNumber'],
      decoration: InputDecoration(labelText: 'Mobile Number'),
      keyboardType: TextInputType.phone,
      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
    ),
    SizedBox(height: 16),
    TextFormField(
      controller: controllers['propertyAddress'],
      decoration: InputDecoration(labelText: 'Property Address'),
      maxLines: 2,
      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
    ),
    SizedBox(height: 16),
    TextFormField(
      controller: controllers['currentAddress'],
      decoration: InputDecoration(labelText: 'Current Address'),
      maxLines: 2,
      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
    ),
    if (isPrimary && _customerType == 'self_employed') ...[
      SizedBox(height: 16),
      TextFormField(
        controller: controllers['itrUsername'],
        decoration: InputDecoration(labelText: 'ITR Username/Email'),
      ),
      SizedBox(height: 16),
      TextFormField(
        controller: controllers['itrPassword'],
        decoration: InputDecoration(labelText: 'ITR Password'),
        obscureText: true,
      ),
    ],
  ];

  Widget _buildStep3() => SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Co-Applicants', style: Theme.of(context).textTheme.titleMedium),
            TextButton.icon(
              onPressed: () {
                setState(() => _coApplicants.add(_createCoApplicantControllers()));
              },
              icon: Icon(Icons.add),
              label: Text('Add'),
            ),
          ],
        ),
        if (_coApplicants.isEmpty)
          Padding(
            padding: EdgeInsets.all(32),
            child: Center(
              child: Text(
                'No co-applicants added',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey),
              ),
            ),
          )
        else
          ...List.generate(_coApplicants.length, (index) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Co-Applicant ${index + 1}', style: Theme.of(context).textTheme.titleSmall),
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.credit_card, size: 20, color: Theme.of(context).colorScheme.primary),
                          onPressed: () => _scanDocument('aadhar', false, index),
                        ),
                        IconButton(
                          icon: Icon(Icons.badge, size: 20, color: Theme.of(context).colorScheme.primary),
                          onPressed: () => _scanDocument('pan', false, index),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, size: 20, color: Colors.red),
                          onPressed: () {
                            setState(() {
                              _coApplicants[index].values.forEach((c) => c.dispose());
                              _coApplicants.removeAt(index);
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 12),
                ..._buildApplicantFields(_coApplicants[index], false),
                SizedBox(height: 24),
                Divider(),
              ],
            );
          }),
      ],
    ),
  );

  Widget _buildStep4() => SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Stage', style: Theme.of(context).textTheme.titleMedium),
        SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _stage,
          decoration: InputDecoration(labelText: 'Select Stage'),
          items: [
            DropdownMenuItem(value: 'leads', child: Text('Leads')),
            DropdownMenuItem(value: 'logged_in', child: Text('Logged In')),
            DropdownMenuItem(value: 'completed', child: Text('Completed')),
            DropdownMenuItem(value: 'stage_update', child: Text('Stage Update')),
          ],
          onChanged: (value) => setState(() => _stage = value!),
        ),
        if (_stage == 'logged_in') ...[
          SizedBox(height: 24),
          Text('Valuation Status', style: Theme.of(context).textTheme.titleMedium),
          SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _valuationStatus,
            decoration: InputDecoration(labelText: 'Select Valuation Status'),
            items: [
              DropdownMenuItem(value: 'pending', child: Text('Pending')),
              DropdownMenuItem(value: 'done', child: Text('Done')),
            ],
            onChanged: (value) => setState(() => _valuationStatus = value),
          ),
          if (_valuationStatus == 'done') ...[
            SizedBox(height: 16),
            TextFormField(
              decoration: InputDecoration(labelText: 'Land Value per Sq. Ft (₹)'),
              keyboardType: TextInputType.number,
              onChanged: (value) => _landValuePerSqft = double.tryParse(value),
            ),
            SizedBox(height: 16),
            TextFormField(
              decoration: InputDecoration(labelText: 'Construction Value (₹)'),
              keyboardType: TextInputType.number,
              onChanged: (value) => _constructionValue = double.tryParse(value),
            ),
          ],
        ],
      ],
    ),
  );
}

class _RadioTile extends StatelessWidget {
  final String title;
  final String value;
  final String groupValue;
  final ValueChanged<String?> onChanged;

  const _RadioTile({
    required this.title,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return RadioListTile<String>(
      title: Text(title),
      value: value,
      groupValue: groupValue,
      onChanged: onChanged,
      contentPadding: EdgeInsets.zero,
    );
  }
}
