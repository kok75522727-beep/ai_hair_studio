import 'package:flutter/material.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0714),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('History', style: TextStyle(color: Colors.white)),
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.history_rounded, color: Color(0xFFC084FC), size: 54),
              SizedBox(height: 12),
              Text(
                'သိမ်းဆည်းထားသော စမ်းသပ်မှုများ မရှိသေးပါ',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 6),
              Text(
                'Home မှ ဆံပင်ပုံစံ သို့မဟုတ် အရောင် ရွေးချယ်စမ်းသပ်ပြီးနောက် ဤနေရာတွင် ပြန်ကြည့်နိုင်ပါမည်။',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white60, fontSize: 12.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
