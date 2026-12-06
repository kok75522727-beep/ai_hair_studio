import 'package:flutter/material.dart';
import '../services/billing_service.dart';

class VipScreen extends StatelessWidget {
  final BillingService billingService;

  const VipScreen({super.key, required this.billingService});

  @override
  Widget build(BuildContext context) {
    final plans = [
      {'id': 'vip_weekly', 'title': 'Weekly VIP', 'price': 'SGD 3.98 / week', 'tag': 'စမ်းသုံးရန်'},
      {'id': 'vip_monthly', 'title': 'Monthly VIP', 'price': 'SGD 11.98 / month', 'tag': 'လူကြိုက်အများဆုံး'},
      {'id': 'vip_yearly', 'title': 'Yearly VIP', 'price': 'SGD 44.98 / year', 'tag': '70% သက်သာသည်'},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0B0714),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('👑 Plan & VIP Preview', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF4C1D95), Color(0xFF831843)],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFF59E0B), width: 1.5),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'UI အဆင့်တွင် Plan Logic ကို ခေတ္တရပ်ထားပါသည်',
                    style: TextStyle(color: Colors.amber, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• UI နှင့် Feature Flow ကို အရင်အချောသတ်မည်\n• Plan / Billing ကို နောက်ပိုင်း အဆင့်တွင် ချိတ်ဆက်မည်',
                    style: TextStyle(color: Colors.white, fontSize: 12.5, height: 1.45),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            ...plans.map((plan) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1033),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFA855F7).withOpacity(0.5)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              plan['title']!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.amber.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                plan['tag']!,
                                style: const TextStyle(color: Colors.amber, fontSize: 10),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          plan['price']!,
                          style: const TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF9333EA),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${plan['title']} UI Preview — Billing ကို နောက်မှ ချိတ်ပါမည်'),
                          ),
                        );
                      },
                      child: const Text('Preview', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}