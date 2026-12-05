import 'package:flutter/material.dart';
import '../services/billing_service.dart';

class VipScreen extends StatelessWidget {
  final BillingService billingService;

  const VipScreen({super.key, required this.billingService});

  @override
  Widget build(BuildContext context) {
    final fallbackPlans = [
      {'id': 'vip_weekly', 'title': 'Weekly VIP', 'price': 'SGD 3.98 / week', 'tag': 'စမ်းသုံးရန်'},
      {'id': 'vip_monthly', 'title': 'Monthly VIP', 'price': 'SGD 11.98 / month', 'tag': 'လူကြိုက်အများဆုံး'},
      {'id': 'vip_yearly', 'title': 'Yearly VIP', 'price': 'SGD 44.98 / year', 'tag': '70% သက်သာသည်'},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0B0714),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('👑 AI Hair Studio VIP', style: TextStyle(color: Colors.white)),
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
                    'VIP အဖွဲ့ဝင် အကျိုးခံစားခွင့်များ',
                    style: TextStyle(color: Colors.amber, fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),
                  Text('✨ Haircut, Hair Length, Styler အကန့်အသတ်မရှိ စမ်းသပ်နိုင်ခြင်း',
                      style: TextStyle(color: Colors.white, fontSize: 13)),
                  SizedBox(height: 6),
                  Text('✨ ဆံပင်အရောင် ၂၀+ မျိုးလုံးကို Live Camera ဖြင့် သုံးနိုင်ခြင်း',
                      style: TextStyle(color: Colors.white, fontSize: 13)),
                  SizedBox(height: 6),
                  Text('✨ Watermark မပါဘဲ HD အရည်အသွေးဖြင့် သိမ်းဆည်းနိုင်ခြင်း',
                      style: TextStyle(color: Colors.white, fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ...fallbackPlans.map((plan) {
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
                            Text(plan['title']!,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.amber.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(plan['tag']!,
                                  style: const TextStyle(color: Colors.amber, fontSize: 10)),
                            )
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(plan['price']!, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                      ],
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF9333EA),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        final matched = billingService.products
                            .where((p) => p.id == plan['id'])
                            .toList();
                        if (matched.isNotEmpty) {
                          billingService.buySubscription(matched.first);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Play Console တွင် Product ID ချိတ်ဆက်ပြီးပါက ဝယ်ယူနိုင်ပါမည်'),
                            ),
                          );
                        }
                      },
                      child: const Text('Subscribe', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              );
            }),
            const Spacer(),
            TextButton(
              onPressed: () => billingService.restorePurchases(),
              child: const Text('Restore Purchases (ဝယ်ယူထားမှု ပြန်ယူရန်)',
                  style: TextStyle(color: Colors.white60, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}
