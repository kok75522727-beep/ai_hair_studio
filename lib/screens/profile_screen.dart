import 'package:flutter/material.dart';
import '../services/billing_service.dart';

class ProfileScreen extends StatelessWidget {
  final BillingService billingService;
  const ProfileScreen({super.key, required this.billingService});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0714),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Profile', style: TextStyle(color: Colors.white)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1033),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFA855F7).withOpacity(0.4)),
            ),
            child: const Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: Color(0xFF7E22CE),
                  child: Icon(Icons.person_rounded, color: Colors.white, size: 28),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Guest Studio User',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'UI Mode • Login & Plan ကို နောက်မှ ထည့်ပါမည်',
                        style: TextStyle(color: Colors.white60, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            tileColor: const Color(0xFF150E26),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            leading: const Icon(Icons.language_rounded, color: Color(0xFFC084FC)),
            title: const Text('Language', style: TextStyle(color: Colors.white)),
            subtitle: const Text('မြန်မာ / English', style: TextStyle(color: Colors.white60, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
