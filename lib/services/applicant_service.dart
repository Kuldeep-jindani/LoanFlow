import 'dart:convert';
import 'package:loanflow/models/applicant_model.dart';
import 'package:loanflow/services/local_storage_service.dart';
import 'package:flutter/foundation.dart';

class ApplicantService {
  static const String _storageKey = 'applicants';

  static Future<void> initializeSampleData() async {
    final existingApplicants = await getAllApplicants();
    if (existingApplicants.isEmpty) {
      final now = DateTime.now();
      final sampleApplicants = [
        ApplicantModel(
          id: 'app_001',
          leadId: 'lead_001',
          isPrimary: true,
          fullName: 'Amit Sharma',
          fatherName: 'Rakesh Sharma',
          motherName: 'Sunita Sharma',
          spouseName: 'Priya Sharma',
          aadharNumber: '1234 5678 9012',
          panNumber: 'ABCDE1234F',
          mobileNumber: '+91 98765 12345',
          propertyAddress: '123, MG Road, Bangalore, Karnataka 560001',
          currentAddress: '456, Indiranagar, Bangalore, Karnataka 560038',
          createdAt: now.subtract(Duration(days: 15)),
          updatedAt: now.subtract(Duration(days: 2)),
        ),
        ApplicantModel(
          id: 'app_002',
          leadId: 'lead_002',
          isPrimary: true,
          fullName: 'Vikram Patel',
          fatherName: 'Ramesh Patel',
          motherName: 'Lata Patel',
          spouseName: 'Neha Patel',
          aadharNumber: '2345 6789 0123',
          panNumber: 'BCDEF2345G',
          mobileNumber: '+91 98765 23456',
          propertyAddress: '789, SG Highway, Ahmedabad, Gujarat 380015',
          currentAddress: '789, SG Highway, Ahmedabad, Gujarat 380015',
          itrUsername: 'vikram.patel@email.com',
          itrPassword: 'secured123',
          createdAt: now.subtract(Duration(days: 10)),
          updatedAt: now.subtract(Duration(days: 1)),
        ),
        ApplicantModel(
          id: 'app_003',
          leadId: 'lead_002',
          isPrimary: false,
          fullName: 'Neha Patel',
          fatherName: 'Suresh Mehta',
          motherName: 'Kavita Mehta',
          spouseName: 'Vikram Patel',
          aadharNumber: '3456 7890 1234',
          panNumber: 'CDEFG3456H',
          mobileNumber: '+91 98765 34567',
          propertyAddress: '789, SG Highway, Ahmedabad, Gujarat 380015',
          currentAddress: '789, SG Highway, Ahmedabad, Gujarat 380015',
          createdAt: now.subtract(Duration(days: 10)),
          updatedAt: now.subtract(Duration(days: 1)),
        ),
        ApplicantModel(
          id: 'app_004',
          leadId: 'lead_003',
          isPrimary: true,
          fullName: 'Rohit Verma',
          fatherName: 'Mahesh Verma',
          motherName: 'Anjali Verma',
          spouseName: 'Pooja Verma',
          aadharNumber: '4567 8901 2345',
          panNumber: 'DEFGH4567I',
          mobileNumber: '+91 98765 45678',
          propertyAddress: '321, Park Street, Kolkata, West Bengal 700016',
          currentAddress: '654, Salt Lake, Kolkata, West Bengal 700091',
          createdAt: now.subtract(Duration(days: 5)),
          updatedAt: now.subtract(Duration(days: 5)),
        ),
        ApplicantModel(
          id: 'app_005',
          leadId: 'lead_004',
          isPrimary: true,
          fullName: 'Sanjay Gupta',
          fatherName: 'Rajendra Gupta',
          motherName: 'Meena Gupta',
          spouseName: 'Asha Gupta',
          aadharNumber: '5678 9012 3456',
          panNumber: 'EFGHI5678J',
          mobileNumber: '+91 98765 56789',
          propertyAddress: '987, Marine Drive, Mumbai, Maharashtra 400020',
          currentAddress: '987, Marine Drive, Mumbai, Maharashtra 400020',
          createdAt: now.subtract(Duration(days: 60)),
          updatedAt: now.subtract(Duration(days: 7)),
        ),
      ];
      for (var applicant in sampleApplicants) {
        await createApplicant(applicant);
      }
    }
  }

  static Future<List<ApplicantModel>> getAllApplicants() async {
    try {
      final jsonList = LocalStorageService.getList(_storageKey);
      if (jsonList != null) {
        final cleanList = <ApplicantModel>[];
        for (var item in jsonList) {
          try {
            final json = jsonDecode(item);
            cleanList.add(ApplicantModel.fromJson(json));
          } catch (e) {
            debugPrint('Skipping corrupted applicant entry: $e');
          }
        }
        if (cleanList.length != jsonList.length) {
          await _saveApplicantsList(cleanList);
        }
        return cleanList;
      }
      return [];
    } catch (e) {
      debugPrint('Error getting all applicants: $e');
      return [];
    }
  }

  static Future<bool> createApplicant(ApplicantModel applicant) async {
    try {
      final applicants = await getAllApplicants();
      applicants.add(applicant);
      return await _saveApplicantsList(applicants);
    } catch (e) {
      debugPrint('Error creating applicant: $e');
      return false;
    }
  }

  static Future<bool> updateApplicant(ApplicantModel applicant) async {
    try {
      final applicants = await getAllApplicants();
      final index = applicants.indexWhere((a) => a.id == applicant.id);
      if (index != -1) {
        applicants[index] = applicant.copyWith(updatedAt: DateTime.now());
        return await _saveApplicantsList(applicants);
      }
      return false;
    } catch (e) {
      debugPrint('Error updating applicant: $e');
      return false;
    }
  }

  static Future<bool> deleteApplicant(String applicantId) async {
    try {
      final applicants = await getAllApplicants();
      applicants.removeWhere((a) => a.id == applicantId);
      return await _saveApplicantsList(applicants);
    } catch (e) {
      debugPrint('Error deleting applicant: $e');
      return false;
    }
  }

  static Future<List<ApplicantModel>> getApplicantsByLeadId(String leadId) async {
    try {
      final applicants = await getAllApplicants();
      return applicants.where((a) => a.leadId == leadId).toList();
    } catch (e) {
      debugPrint('Error getting applicants by lead id: $e');
      return [];
    }
  }

  static Future<ApplicantModel?> getPrimaryApplicant(String leadId) async {
    try {
      final applicants = await getApplicantsByLeadId(leadId);
      return applicants.firstWhere((a) => a.isPrimary);
    } catch (e) {
      debugPrint('Error getting primary applicant: $e');
      return null;
    }
  }

  static Future<bool> _saveApplicantsList(List<ApplicantModel> applicants) async {
    try {
      final jsonList = applicants.map((a) => jsonEncode(a.toJson())).toList();
      return await LocalStorageService.saveList(_storageKey, jsonList);
    } catch (e) {
      debugPrint('Error saving applicants list: $e');
      return false;
    }
  }
}
