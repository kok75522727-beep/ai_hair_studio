import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'services/billing_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final billingService = BillingService();
  runApp(AIHairStudioApp(billingService: billingService));
}

class AIHairStudioApp extends StatelessWidget {
  final BillingService billingService;
  const AIHairStudioApp({super.key, required this.billingService});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Hair Studio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B0714),
      ),
      home: HomeScreen(billingService: billingService),
    );
  }
}
