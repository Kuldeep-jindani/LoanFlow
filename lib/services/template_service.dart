import 'dart:convert';
import 'package:loanflow/models/message_template_model.dart';
import 'package:loanflow/services/local_storage_service.dart';
import 'package:flutter/foundation.dart';

class TemplateService {
  static const String _storageKey = 'message_templates';

  static Future<void> initializeSampleData() async {
    final existingTemplates = await getAllTemplates();
    if (existingTemplates.isEmpty) {
      final now = DateTime.now();
      final sampleTemplates = [
        MessageTemplateModel(
          id: 'temp_001',
          title: 'Welcome Message',
          content: 'Dear {name}, Thank you for choosing our bank for your loan needs. We have received your application and will process it within 2-3 business days. For any queries, please contact us at +91 1800-XXX-XXXX.',
          createdAt: now.subtract(Duration(days: 30)),
          updatedAt: now.subtract(Duration(days: 30)),
        ),
        MessageTemplateModel(
          id: 'temp_002',
          title: 'Document Reminder',
          content: 'Hello {name}, This is a gentle reminder to submit the pending documents for your loan application. Required: Aadhar Card, PAN Card, 6 months bank statements. Please submit at the earliest to avoid delays.',
          createdAt: now.subtract(Duration(days: 20)),
          updatedAt: now.subtract(Duration(days: 5)),
        ),
        MessageTemplateModel(
          id: 'temp_003',
          title: 'Valuation Update',
          content: 'Dear {name}, We are pleased to inform you that the property valuation for your loan application has been completed successfully. Our team will contact you shortly with the next steps.',
          createdAt: now.subtract(Duration(days: 15)),
          updatedAt: now.subtract(Duration(days: 15)),
        ),
        MessageTemplateModel(
          id: 'temp_004',
          title: 'Loan Approval',
          content: 'Congratulations {name}! Your loan application has been approved. Loan Amount: ₹{amount}. Please visit our branch to complete the documentation process. Contact: +91 1800-XXX-XXXX',
          createdAt: now.subtract(Duration(days: 10)),
          updatedAt: now.subtract(Duration(days: 10)),
        ),
      ];
      for (var template in sampleTemplates) {
        await createTemplate(template);
      }
    }
  }

  static Future<List<MessageTemplateModel>> getAllTemplates() async {
    try {
      final jsonList = LocalStorageService.getList(_storageKey);
      if (jsonList != null) {
        final cleanList = <MessageTemplateModel>[];
        for (var item in jsonList) {
          try {
            final json = jsonDecode(item);
            cleanList.add(MessageTemplateModel.fromJson(json));
          } catch (e) {
            debugPrint('Skipping corrupted template entry: $e');
          }
        }
        if (cleanList.length != jsonList.length) {
          await _saveTemplatesList(cleanList);
        }
        return cleanList;
      }
      return [];
    } catch (e) {
      debugPrint('Error getting all templates: $e');
      return [];
    }
  }

  static Future<bool> createTemplate(MessageTemplateModel template) async {
    try {
      final templates = await getAllTemplates();
      templates.add(template);
      return await _saveTemplatesList(templates);
    } catch (e) {
      debugPrint('Error creating template: $e');
      return false;
    }
  }

  static Future<bool> updateTemplate(MessageTemplateModel template) async {
    try {
      final templates = await getAllTemplates();
      final index = templates.indexWhere((t) => t.id == template.id);
      if (index != -1) {
        templates[index] = template.copyWith(updatedAt: DateTime.now());
        return await _saveTemplatesList(templates);
      }
      return false;
    } catch (e) {
      debugPrint('Error updating template: $e');
      return false;
    }
  }

  static Future<bool> deleteTemplate(String templateId) async {
    try {
      final templates = await getAllTemplates();
      templates.removeWhere((t) => t.id == templateId);
      return await _saveTemplatesList(templates);
    } catch (e) {
      debugPrint('Error deleting template: $e');
      return false;
    }
  }

  static Future<MessageTemplateModel?> getTemplateById(String templateId) async {
    try {
      final templates = await getAllTemplates();
      return templates.firstWhere((t) => t.id == templateId);
    } catch (e) {
      debugPrint('Error getting template by id: $e');
      return null;
    }
  }

  static Future<bool> _saveTemplatesList(List<MessageTemplateModel> templates) async {
    try {
      final jsonList = templates.map((t) => jsonEncode(t.toJson())).toList();
      return await LocalStorageService.saveList(_storageKey, jsonList);
    } catch (e) {
      debugPrint('Error saving templates list: $e');
      return false;
    }
  }
}
