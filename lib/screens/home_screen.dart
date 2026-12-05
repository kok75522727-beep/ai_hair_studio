import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../models/bot_model.dart';
import '../services/billing_service.dart';
import 'vip_screen.dart';

class HomeScreen extends StatefulWidget {
  final BillingService billingService;
  const HomeScreen({super.key, required this.billingService});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  CameraController? _cameraController;
  File? _selectedGalleryImage;
  final ImagePicker _picker = ImagePicker();
  final SpeechToText _speech = SpeechToText();

  bool _isListening = false;
  String _activeBotId = '';
  Color? _arHairTint;
  String _botMessage = 'မင်္ဂလာပါခင်ဗျာ!\nသင်ဘာလုပ်ချင်လဲ?\nဥပမာ - “ဆံပင်ဆေးဆိုးပါ”';
  int _navIndex = 0;

  @override
  void initState() {
    super.initState();
    _initPermissionsAndCamera();
  }

  Future<void> _initPermissionsAndCamera() async {
    await [Permission.camera, Permission.microphone].request();
    final cameras = await availableCameras();
    if (cameras.isNotEmpty) {
      final frontCam = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      _cameraController = CameraController(frontCam, ResolutionPreset.medium, enableAudio: false);
      await _cameraController!.initialize();
      if (mounted) setState(() {});
    }
  }

  Future<void> _pickFromGallery() async {
    final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      setState(() {
        _selectedGalleryImage = File(file.path);
        _botMessage = 'ဓာတ်ပုံ ရွေးချယ်ပြီးပါပြီ! ကြိုက်နှစ်သက်ရာ Bot ကို နှိပ်ပါ ✨';
      });
    }
  }

  void _selectBot(HairBot bot, {String voiceQuery = ''}) {
    if (bot.isVipOnly && !widget.billingService.isVip) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => VipScreen(billingService: widget.billingService)),
      );
      return;
    }

    setState(() {
      _activeBotId = bot.id;
      switch (bot.id) {
        case 'color':
          if (voiceQuery.contains('ရွှေ')) {
            _arHairTint = const Color(0xFFDAA520).withOpacity(0.22);
            _botMessage = '🎨 Hair Color AI:\nရွှေအိုရောင် (Golden Blonde) ပြောင်းပေးထားပါတယ် ✨';
          } else {
            _arHairTint = const Color(0xFFBE185D).withOpacity(0.22);
            _botMessage = '🎨 Hair Color AI:\nCherry Wine Red အရောင် ပြောင်းပေးထားပါတယ် ✨';
          }
          break;
        case 'gray':
          _arHairTint = const Color(0xFF1E1B4B).withOpacity(0.28);
          _botMessage = '🛡️ Gray Hair AI:\nဆံပင်ဖြူများကို သဘာဝအနက်ရောင်ဖြင့် ဖုံးအုပ်ပေးထားပါတယ် ✨';
          break;
        case 'haircut':
          _botMessage = '✂️ Haircut AI:\nမျက်နှာပုံစံနှင့် လိုက်ဖက်မည့် Layered Bob Cut ကို ပြင်ဆင်နေပါတယ် ✨';
          break;
        case 'styler':
          _botMessage = '💇‍♀️ Hair Styler AI:\nKorean Soft Wave ပုံစံ ပုံသွင်းပေးနေပါတယ် ✨';
          break;
        case 'care':
          _arHairTint = null;
          _botMessage = '💧 Hair Care AI:\nဆံသားခြောက်သွေ့မှု သက်သာစေရန် Keratin Serum သုံးဖို့ အကြံပြုပါတယ် ✨';
          break;
        case 'length':
          _botMessage = '📏 Hair Length AI:\nပခုံးကျော် အရှည်ပုံစံဖြင့် တွက်ချက်ပြသနေပါတယ် ✨';
          break;
      }
    });
  }

  Future<void> _toggleVoiceListening() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          localeId: 'my_MM',
          onResult: (result) {
            final text = result.recognizedWords.toLowerCase();
            setState(() => _botMessage = '🗣️ "$text"');
            if (result.finalResult) {
              _routeVoiceCommand(text);
              setState(() => _isListening = false);
            }
          },
        );
      }
    } else {
      await _speech.stop();
      setState(() => _isListening = false);
    }
  }

  void _routeVoiceCommand(String text) {
    if (text.contains('ဖြူ') || text.contains('ဖုံး')) {
      _selectBot(hairBotsList.firstWhere((b) => b.id == 'gray'), voiceQuery: text);
    } else if (text.contains('ညှပ်')) {
      _selectBot(hairBotsList.firstWhere((b) => b.id == 'haircut'), voiceQuery: text);
    } else if (text.contains('ပုံသွင်း') || text.contains('ကောက်')) {
      _selectBot(hairBotsList.firstWhere((b) => b.id == 'styler'), voiceQuery: text);
    } else if (text.contains('ထိန်းသိမ်း')) {
      _selectBot(hairBotsList.firstWhere((b) => b.id == 'care'), voiceQuery: text);
    } else if (text.contains('အရှည်') || text.contains('အတို')) {
      _selectBot(hairBotsList.firstWhere((b) => b.id == 'length'), voiceQuery: text);
    } else {
      _selectBot(hairBotsList.firstWhere((b) => b.id == 'color'), voiceQuery: text);
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0714),
      body: SafeArea(
        child: Column(
          children: [
            // Top Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [Color(0xFFA855F7), Color(0xFFEC4899)]),
                    ),
                    child: const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('AI Hair Studio',
                            style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
                        Text('Your Hair • Our AI Magic ✨',
                            style: TextStyle(color: Colors.white60, fontSize: 11)),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => VipScreen(billingService: widget.billingService)),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFB45309)]),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.amberAccent),
                      ),
                      child: Text(
                        widget.billingService.isVip ? '👑 VIP ACTIVE' : '👑 VIP',
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Live Camera / Photo Viewport
            Expanded(
              flex: 5,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFA855F7).withOpacity(0.5)),
                  color: const Color(0xFF150E26),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (_selectedGalleryImage != null)
                      Image.file(_selectedGalleryImage!, fit: BoxFit.cover)
                    else if (_cameraController != null && _cameraController!.value.isInitialized)
                      CameraPreview(_cameraController!)
                    else
                      const Center(child: CircularProgressIndicator(color: Colors.purpleAccent)),

                    // AR Color Tint Overlay Preview
                    if (_arHairTint != null)
                      Container(color: _arHairTint),

                    // LIVE Badge
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _selectedGalleryImage != null ? Colors.indigo : Colors.redAccent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _selectedGalleryImage != null ? '🖼️ PHOTO' : '● LIVE',
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),

                    // AI Speech Bubble
                    Positioned(
                      top: 10,
                      right: 10,
                      width: MediaQuery.of(context).size.width * 0.58,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF16102E).withOpacity(0.88),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF818CF8)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const CircleAvatar(
                              radius: 16,
                              backgroundColor: Color(0xFF3B82F6),
                              child: Text('🤖', style: TextStyle(fontSize: 16)),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _botMessage,
                                style: const TextStyle(color: Colors.white, fontSize: 11.5, height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 10),

            // 6 AI Bots Grid
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: hairBotsList.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1.12,
                ),
                itemBuilder: (context, index) {
                  final bot = hairBotsList[index];
                  final isSelected = _activeBotId == bot.id;
                  return GestureDetector(
                    onTap: () => _selectBot(bot),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF581C87).withOpacity(0.6)
                            : const Color(0xFF1E1636),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected ? const Color(0xFFC084FC) : Colors.white12,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Icon(bot.icon, color: bot.accentColor, size: 20),
                              if (bot.isVipOnly && !widget.billingService.isVip)
                                const Icon(Icons.lock, color: Colors.amber, size: 13),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(bot.title,
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold)),
                              Text(bot.subtitleMy,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white70, fontSize: 9.5)),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Color(0xFF7E22CE), Color(0xFFA855F7)]),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text('AI Auto ✨',
                                style: TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Voice & Action Controls
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFFA855F7)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                    onPressed: _pickFromGallery,
                    icon: const Icon(Icons.photo_library_rounded, size: 18),
                    label: const Text('Gallery', style: TextStyle(fontSize: 12)),
                  ),
                  GestureDetector(
                    onTap: _toggleVoiceListening,
                    child: Column(
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: _isListening
                                  ? [Colors.pinkAccent, Colors.redAccent]
                                  : [const Color(0xFF9333EA), const Color(0xFF581C87)],
                            ),
                            border: Border.all(color: Colors.purpleAccent, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.purpleAccent.withOpacity(0.6),
                                blurRadius: 16,
                                spreadRadius: 2,
                              )
                            ],
                          ),
                          child: const Icon(Icons.mic_rounded, color: Colors.white, size: 28),
                        ),
                        const SizedBox(height: 4),
                        Text(_isListening ? 'Listening...' : 'Tap to Speak',
                            style: const TextStyle(color: Colors.white70, fontSize: 10.5)),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFFA855F7)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    ),
                    onPressed: () => _selectBot(hairBotsList.first, voiceQuery: 'ရွှေ'),
                    icon: const Icon(Icons.auto_fix_high_rounded, size: 18, color: Colors.amber),
                    label: const Text('Auto Magic', style: TextStyle(fontSize: 11.5)),
                  ),
                ],
              ),
            ),

            // Bottom Navigation Bar
            BottomNavigationBar(
              currentIndex: _navIndex,
              onTap: (idx) {
                setState(() => _navIndex = idx);
                if (idx == 2) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => VipScreen(billingService: widget.billingService)),
                  );
                }
              },
              backgroundColor: const Color(0xFF0F0A1C),
              type: BottomNavigationBarType.fixed,
              selectedItemColor: const Color(0xFFC084FC),
              unselectedItemColor: Colors.white54,
              selectedFontSize: 11,
              unselectedFontSize: 10,
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
                BottomNavigationBarItem(icon: Icon(Icons.history_rounded), label: 'History'),
                BottomNavigationBarItem(icon: Icon(Icons.workspace_premium_rounded), label: 'VIP'),
                BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
