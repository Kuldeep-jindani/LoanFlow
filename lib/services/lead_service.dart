import 'dart:convert';
import 'package:loanflow/models/lead_model.dart';
import 'package:loanflow/services/local_storage_service.dart';
import 'package:flutter/foundation.dart';

class LeadService {
  static const String _storageKey = 'leads';

  static Future<void> initializeSampleData() async {
    final existingLeads = await getAllLeads();
    if (existingLeads.isEmpty) {
      final now = DateTime.now();
      final sampleLeads = [
        LeadModel(
          id: 'lead_001',
          createdByUserId: 'user_001',
          loanType: 'home',
          customerType: 'salaried',
          stage: 'logged_in',
          valuationStatus: 'done',
          landValuePerSqft: 5500,
          constructionValue: 3200000,
          createdAt: now.subtract(Duration(days: 15)),
          updatedAt: now.subtract(Duration(days: 2)),
        ),
        LeadModel(
          id: 'lead_002',
          createdByUserId: 'user_001',
          loanType: 'mortgage',
          customerType: 'self_employed',
          stage: 'logged_in',
          valuationStatus: 'pending',
          createdAt: now.subtract(Duration(days: 10)),
          updatedAt: now.subtract(Duration(days: 1)),
        ),
        LeadModel(
          id: 'lead_003',
          createdByUserId: 'user_001',
          loanType: 'self_construction',
          customerType: 'salaried',
          stage: 'leads',
          createdAt: now.subtract(Duration(days: 5)),
          updatedAt: now.subtract(Duration(days: 5)),
        ),
        LeadModel(
          id: 'lead_004',
          createdByUserId: 'user_001',
          loanType: 'home',
          customerType: 'salaried',
          stage: 'completed',
          valuationStatus: 'done',
          landValuePerSqft: 6200,
          constructionValue: 4500000,
          createdAt: now.subtract(Duration(days: 60)),
          updatedAt: now.subtract(Duration(days: 7)),
        ),
      ];
      for (var lead in sampleLeads) {
        await createLead(lead);
      }
    }
  }

  static Future<List<LeadModel>> getAllLeads() async {
    try {
      final jsonList = LocalStorageService.getList(_storageKey);
      if (jsonList != null) {
        final cleanList = <LeadModel>[];
        for (var item in jsonList) {
          try {
            final json = jsonDecode(item);
            cleanList.add(LeadModel.fromJson(json));
          } catch (e) {
            debugPrint('Skipping corrupted lead entry: $e');
          }
        }
        if (cleanList.length != jsonList.length) {
          await _saveLeadsList(cleanList);
        }
        return cleanList;
      }
      return [];
    } catch (e) {
      debugPrint('Error getting all leads: $e');
      return [];
    }
  }

  static Future<bool> createLead(LeadModel lead) async {
    try {
      final leads = await getAllLeads();
      leads.add(lead);
      return await _saveLeadsList(leads);
    } catch (e) {
      debugPrint('Error creating lead: $e');
      return false;
    }
  }

  static Future<bool> updateLead(LeadModel lead) async {
    try {
      final leads = await getAllLeads();
      final index = leads.indexWhere((l) => l.id == lead.id);
      if (index != -1) {
        leads[index] = lead.copyWith(updatedAt: DateTime.now());
        return await _saveLeadsList(leads);
      }
      return false;
    } catch (e) {
      debugPrint('Error updating lead: $e');
      return false;
    }
  }

  static Future<bool> deleteLead(String leadId) async {
    try {
      final leads = await getAllLeads();
      leads.removeWhere((l) => l.id == leadId);
      return await _saveLeadsList(leads);
    } catch (e) {
      debugPrint('Error deleting lead: $e');
      return false;
    }
  }

  static Future<LeadModel?> getLeadById(String leadId) async {
    try {
      final leads = await getAllLeads();
      return leads.firstWhere((l) => l.id == leadId);
    } catch (e) {
      debugPrint('Error getting lead by id: $e');
      return null;
    }
  }

  static Future<List<LeadModel>> getLeadsByStage(String stage) async {
    try {
      final leads = await getAllLeads();
      return leads.where((l) => l.stage == stage).toList();
    } catch (e) {
      debugPrint('Error getting leads by stage: $e');
      return [];
    }
  }

  static Future<List<LeadModel>> searchLeads(String query) async {
    try {
      final leads = await getAllLeads();
      final lowerQuery = query.toLowerCase();
      return leads.where((l) => 
        l.loanType.toLowerCase().contains(lowerQuery) ||
        l.customerType.toLowerCase().contains(lowerQuery) ||
        l.stage.toLowerCase().contains(lowerQuery)
      ).toList();
    } catch (e) {
      debugPrint('Error searching leads: $e');
      return [];
    }
  }

  static Future<bool> _saveLeadsList(List<LeadModel> leads) async {
    try {
      final jsonList = leads.map((l) => jsonEncode(l.toJson())).toList();
      return await LocalStorageService.saveList(_storageKey, jsonList);
    } catch (e) {
      debugPrint('Error saving leads list: $e');
      return false;
    }
  }
}
