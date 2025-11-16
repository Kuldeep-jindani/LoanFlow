import 'package:flutter/material.dart';
import 'package:loanflow/theme.dart';
import 'package:loanflow/services/local_storage_service.dart';
import 'package:loanflow/services/user_service.dart';
import 'package:loanflow/services/lead_service.dart';
import 'package:loanflow/services/applicant_service.dart';
import 'package:loanflow/services/template_service.dart';
import 'package:loanflow/screens/main_navigation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await LocalStorageService.init();
  
  await UserService.initializeSampleData();
  await LeadService.initializeSampleData();
  await ApplicantService.initializeSampleData();
  await TemplateService.initializeSampleData();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LoanFlow',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      home: MainNavigation(),
    );
  }
}
