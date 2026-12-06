import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/ai_hair_service.dart';
import '../services/billing_service.dart';
import 'history_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  final BillingService billingService;
  const HomeScreen({super.key, required this.billingService});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final AiHairService _aiHairService = AiHairService();
  final ImagePicker _imagePicker = ImagePicker();

  int _navIndex = 0;

  // Camera state
  CameraController? _cameraController;
  bool _isCameraInit = false;
  String? _cameraError;
  bool _useFrontCamera = true;

  // Photo & AI Makeover state
  Uint8List? _originalPhotoBytes;
  Uint8List? _aiResultPhotoBytes;
  bool _showBefore = false;
  bool _isProcessingAi = false;
  String _statusMessage = 'Live ဖွင့်ထားပါသည် • ပုံရိုက်ပါ သို့မဟုတ် ပုံထည့်ပါ';
  String _selectedCategory = 'Auto';
  int _autoSeed = 0;

  final List> _categories = const [
    {
      'title': 'Hair Color',
      'icon': Icons.palette_rounded,
      'prompt': 'Change hair color to a natural rich Cherry Wine Red tone',
    },
    {
      'title': 'Haircut',
      'icon': Icons.content_cut_rounded,
      'prompt': 'Give a modern layered haircut that fits the face shape naturally',
    },
    {
      'title': 'Hair Styler',
      'icon': Icons.auto_awesome_rounded,
      'prompt': 'Style the hair into soft natural waves with healthy volume',
    },
    {
      'title': 'Hair Care',
      'icon': Icons.spa_rounded,
      'prompt': 'Make hair look deeply nourished, smooth, and naturally shiny',
    },
    {
      'title': 'Hair Length',
      'icon': Icons.straighten_rounded,
      'prompt': 'Adjust hair length to a flattering medium shoulder-grazing length',
    },
    {
      'title': 'Gray Hair',
      'icon': Icons.face_retouching_natural_rounded,
      'prompt': 'Naturally blend and cover gray hair with a rich dark brown shade',
    },
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;

    if (state == AppLifecycleState.inactive) {
      controller.dispose();
      setState(() => _isCameraInit = false);
    } else if (state == AppLifecycleState.resumed &&
        _originalPhotoBytes == null) {
      _initCamera();
    }
  }

  Future<void> _initCamera() async {
    setState(() {
      _isCameraInit = false;
      _cameraError = null;
    });

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _cameraError = 'Camera မတွေ့ပါ — Gallery မှ ပုံထည့်သုံးပါ');
        return;
      }

      final lensDirection = _useFrontCamera
          ? CameraLensDirection.front
          : CameraLensDirection.back;

      final selectedCamera = cameras.firstWhere(
        (c) => c.lensDirection == lensDirection,
        orElse: () => cameras.first,
      );

      await _cameraController?.dispose();
      final controller = CameraController(
        selectedCamera,
        ResolutionPreset.high,
        enableAudio: false,
      );

      _cameraController = controller;
      await controller.initialize();

      if (!mounted) return;
      setState(() {
        _isCameraInit = true;
        _cameraError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cameraError = 'Camera ဖွင့်မရပါ — Gallery မှ ပုံထည့်သုံးပါ';
      });
    }
  }

  Future<void> _switchToLiveMode() async {
    setState(() {
      _originalPhotoBytes = null;
      _aiResultPhotoBytes = null;
      _showBefore = false;
      _statusMessage = 'Live Camera ဖွင့်နေပါသည်...';
    });
    await _initCamera();
    if (!mounted) return;
    setState(() {
      _statusMessage = 'Live ဖွင့်ထားပါသည် • ပုံရိုက်ပါ သို့မဟုတ် ပုံထည့်ပါ';
    });
  }

  Future<void> _captureAndSendToAi({String? overrideCategory}) async {
    if (_isProcessingAi) return;
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) {
      setState(() {
        _statusMessage = 'Camera အသင့်မဖြစ်သေးပါ — Gallery မှ ပုံထည့်ပါ';
      });
      return;
    }

    try {
      final XFile capturedFile = await controller.takePicture();
      final Uint8List bytes = await capturedFile.readAsBytes();

      setState(() {
        _originalPhotoBytes = bytes;
        _aiResultPhotoBytes = null;
        _showBefore = false;
      });

      await _sendBytesToAi(bytes, overrideCategory: overrideCategory);
    } catch (e) {
      setState(() {
        _statusMessage = 'ဓာတ်ပုံရိုက်ယူ၍ မရပါ — ပြန်စမ်းကြည့်ပါ';
      });
    }
  }

  Future<void> _pickFromGalleryAndSendToAi({String? overrideCategory}) async {
    if (_isProcessingAi) return;

    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );
      if (pickedFile == null) return;

      final Uint8List bytes = await pickedFile.readAsBytes();

      setState(() {
        _originalPhotoBytes = bytes;
        _aiResultPhotoBytes = null;
        _showBefore = false;
      });

      await _sendBytesToAi(bytes, overrideCategory: overrideCategory);
    } catch (e) {
      setState(() {
        _statusMessage = 'Gallery မှ ပုံရွေးချယ်၍ မရပါ';
      });
    }
  }

  Future<void> _onCategoryOrAutoPressed(String label, {String? prompt}) async {
    if (_isProcessingAi) return;

    final bool isAuto = label == 'Auto';
    final int nextSeed = isAuto ? _autoSeed + 1 : _autoSeed;

    setState(() {
      _selectedCategory = label;
      if (isAuto) _autoSeed = nextSeed;
    });

    // ပုံရွေးထားပြီးသား (သို့မဟုတ် ရိုက်ထားပြီးသား) ရှိနေရင် အဲဒီပုံကိုပဲ AI ဆီ ပို့မယ်
    if (_originalPhotoBytes != null) {
      await _sendBytesToAi(
        _originalPhotoBytes!,
        overrideCategory: isAuto ? null : prompt,
        seedOverride: nextSeed,
      );
      return;
    }

    // Live မှာ ရှိနေချိန် နှိပ်လိုက်ရင် Live frame ကို ဓာတ်ပုံရိုက်ပြီး AI ဆီ ပို့မယ်
    if (_isCameraInit && _cameraController != null) {
      await _captureAndSendToAi(overrideCategory: isAuto ? null : prompt);
    } else {
      // Camera မရရင် Gallery က ပုံရွေးခိုင်းမယ်
      await _pickFromGalleryAndSendToAi(overrideCategory: isAuto ? null : prompt);
    }
  }

  Future<void> _sendBytesToAi(
    Uint8List sourceBytes, {
    String? overrideCategory,
    int? seedOverride,
  }) async {
    setState(() {
      _isProcessingAi = true;
      _showBefore = false;
      _statusMessage = 'AI ဆီ ပို့နေပါသည် • ဆံပင်ပြောင်းလဲနေပါသည်...';
    });

    final AiHairResult result = await _aiHairService.transformHair(
      sourceImageBytes: sourceBytes,
      requestedCategoryOrPrompt: overrideCategory,
      autoSeed: seedOverride ?? _autoSeed,
    );

    if (!mounted) return;

    setState(() {
      _isProcessingAi = false;
      _statusMessage = result.message;
      if (result.success && result.imageBytes != null) {
        _aiResultPhotoBytes = result.imageBytes;
      } else {
        _aiResultPhotoBytes = null;
      }
    });
  }

  Widget _buildViewport() {
    final bool hasPhoto = _originalPhotoBytes != null;
    final Uint8List? activePhoto = hasPhoto
        ? (_showBefore
            ? _originalPhotoBytes
            : (_aiResultPhotoBytes ?? _originalPhotoBytes))
        : null;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF140C24),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFA855F7).withOpacity(0.45),
          width: 1.4,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (hasPhoto && activePhoto != null)
            Image.memory(activePhoto, fit: BoxFit.cover)
          else if (_isCameraInit && _cameraController != null)
            CameraPreview(_cameraController!)
          else
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _cameraError != null
                          ? Icons.videocam_off_rounded
                          : Icons.camera_alt_rounded,
                      color: const Color(0xFFC084FC),
                      size: 46,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _cameraError ?? 'Camera ဖွင့်နေပါသည်...',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),

          // Top mode pill + Before/After toggle
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        hasPhoto ? Icons.photo_rounded : Icons.fiber_manual_record,
                        color: hasPhoto
                            ? const Color(0xFFC084FC)
                            : const Color(0xFFEF4444),
                        size: 13,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        hasPhoto
                            ? (_aiResultPhotoBytes != null
                                ? (_showBefore ? 'BEFORE' : 'AI RESULT')
                                : 'CAPTURED PHOTO')
                            : 'LIVE PREVIEW',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasPhoto && _aiResultPhotoBytes != null)
                  GestureDetector(
                    onTap: () => setState(() => _showBefore = !_showBefore),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF7E22CE).withOpacity(0.9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _showBefore ? 'AI ရလဒ်ပြရန်' : 'မူလပုံ (Before)',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Loading overlay while AI processes image
          if (_isProcessingAi)
            Container(
              color: Colors.black.withOpacity(0.65),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Color(0xFFC084FC)),
                    SizedBox(height: 12),
                    Text(
                      'AI မှ ဆံပင်ပြောင်းလဲနေပါသည်...',
                      style: TextStyle(color: Colors.white, fontSize: 13.5),
                    ),
                  ],
                ),
              ),
            ),

          // Bottom status banner
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: Colors.black.withOpacity(0.68),
              child: Text(
                _statusMessage,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudioBody() {
    return SafeArea(
      child: Column(
        children: [
          // Top action bar: Live / Snap / Gallery / Flip
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
            child: Row(
              children: [
                _ActionPillButton(
                  icon: Icons.videocam_rounded,
                  label: 'Live',
                  onTap: _switchToLiveMode,
                ),
                const SizedBox(width: 8),
                _ActionPillButton(
                  icon: Icons.camera_rounded,
                  label: 'ပုံရိုက်',
                  onTap: () => _captureAndSendToAi(),
                ),
                const SizedBox(width: 8),
                _ActionPillButton(
                  icon: Icons.photo_library_rounded,
                  label: 'ပုံထည့်',
                  onTap: () => _pickFromGalleryAndSendToAi(),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () {
                    setState(() => _useFrontCamera = !_useFrontCamera);
                    _switchToLiveMode();
                  },
                  icon: const Icon(Icons.flip_camera_android_rounded,
                      color: Color(0xFFC084FC)),
                  tooltip: 'Flip Camera',
                ),
              ],
            ),
          ),

          // Main Viewport
          Expanded(flex: 5, child: _buildViewport()),

          // Auto button + 6 Categories
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton.icon(
                      onPressed: _isProcessingAi
                          ? null
                          : () => _onCategoryOrAutoPressed('Auto'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF9333EA),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.auto_fix_high_rounded, size: 19),
                      label: Text(
                        _selectedCategory == 'Auto'
                            ? 'Auto AI Makeover (1-Tap)'
                            : 'Auto AI Makeover • $_selectedCategory',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _categories.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 2.3,
                      ),
                      itemBuilder: (context, index) {
                        final item = _categories[index];
                        final String title = item['title'] as String;
                        final IconData icon = item['icon'] as IconData;
                        final String prompt = item['prompt'] as String;
                        final bool isSelected = _selectedCategory == title;

                        return GestureDetector(
                          onTap: _isProcessingAi
                              ? null
                              : () => _onCategoryOrAutoPressed(title,
                                  prompt: prompt),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF3B1566)
                                  : const Color(0xFF170F29),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFFC084FC)
                                    : Colors.white12,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(icon,
                                    color: const Color(0xFFC084FC), size: 16),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      _buildStudioBody(),
      const HistoryScreen(),
      ProfileScreen(billingService: widget.billingService),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0B0714),
      body: pages[_navIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _navIndex,
        onTap: (i) => setState(() => _navIndex = i),
        backgroundColor: const Color(0xFF120B22),
        selectedItemColor: const Color(0xFFC084FC),
        unselectedItemColor: Colors.white54,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_rounded),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _ActionPillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionPillButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1033),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFA855F7).withOpacity(0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFFC084FC), size: 15),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}