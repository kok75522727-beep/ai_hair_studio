import 'package:flutter/material.dart';

class HairBot {
  final String id;
  final String title;
  final String subtitleMy;
  final IconData icon;
  final Color accentColor;
  final bool isVipOnly;

  const HairBot({
    required this.id,
    required this.title,
    required this.subtitleMy,
    required this.icon,
    required this.accentColor,
    this.isVipOnly = false,
  });
}

const List<HairBot> hairBotsList = [
  HairBot(
    id: 'color',
    title: 'Hair Color',
    subtitleMy: 'ဆေးဆိုးချင်တယ်',
    icon: Icons.palette_rounded,
    accentColor: Color(0xFFEC4899),
    isVipOnly: false, // Free + VIP
  ),
  HairBot(
    id: 'haircut',
    title: 'Haircut',
    subtitleMy: 'ဆံပင်ညှပ်ချင်တယ်',
    icon: Icons.content_cut_rounded,
    accentColor: Color(0xFFA855F7),
    isVipOnly: true, // AI Generative
  ),
  HairBot(
    id: 'styler',
    title: 'Hair Styler',
    subtitleMy: 'ပုံသွင်းချင်တယ်',
    icon: Icons.auto_awesome_rounded,
    accentColor: Color(0xFF8B5CF6),
    isVipOnly: true,
  ),
  HairBot(
    id: 'care',
    title: 'Hair Care',
    subtitleMy: 'ပြုပြင်ထိန်းသိမ်းမယ်',
    icon: Icons.water_drop_rounded,
    accentColor: Color(0xFF38BDF8),
    isVipOnly: false,
  ),
  HairBot(
    id: 'length',
    title: 'Hair Length',
    subtitleMy: 'အရှည်အတို စမ်းမယ်',
    icon: Icons.straighten_rounded,
    accentColor: Color(0xFFF472B6),
    isVipOnly: true,
  ),
  HairBot(
    id: 'gray',
    title: 'Gray Hair',
    subtitleMy: 'ဆံပင်ဖြူ ပြင်ချင်တယ်',
    icon: Icons.shield_rounded,
    accentColor: Color(0xFF818CF8),
    isVipOnly: false,
  ),
];
