import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class AiHairResult {
  final bool success;
  final Uint8List? imageBytes;
  final String appliedStyle;
  final String message;
  final bool isMockFallback;

  const AiHairResult({
    required this.success,
    this.imageBytes,
    required this.appliedStyle,
    required this.message,
    this.isMockFallback = false,
  });
}

class AiHairService {
  // လိုအပ်ပါက ဒီနေရာမှာ Gemini / AI API Key ထည့်စမ်းသပ်နိုင်ပါတယ် (လောလောဆယ် ဗလာထားပါ)
  static const String _apiKey = '';

  // Gemini image-capable model endpoint (လိုအပ်ပါက ပြောင်းသုံးနိုင်ပါတယ်)
  static const String _model = 'gemini-2.5-flash-image';

  static const List<String> _autoPresets = [
    'Natural Soft Wave Haircut & Warm Chestnut Color',
    'Modern Layered Bob & Rich Honey Brown Tone',
    'Clean Textured Crop & Natural Dark Espresso Look',
    'Sleek Shoulder Length & Subtle Caramel Highlights',
  ];

  /// ပုံ (Camera Capture သို့မဟုတ် Gallery Upload) ကို လက်ခံပြီး AI ဆံပင်ပြောင်းလဲမှု လုပ်ဆောင်မည်
  Future<AiHairResult> transformHair({
    required Uint8List sourceImageBytes,
    String mimeType = 'image/jpeg',
    String? requestedCategoryOrPrompt,
    int autoSeed = 0,
  }) async {
    final String selectedStyle = (requestedCategoryOrPrompt != null &&
            requestedCategoryOrPrompt.trim().isNotEmpty)
        ? requestedCategoryOrPrompt.trim()
        : _autoPresets[autoSeed % _autoPresets.length];

    // API Key မထည့်ရသေးရင် App မရပ်သွားစေဘဲ ရှင်းလင်းတဲ့ fallback ပြန်ပေးမယ်
    if (_apiKey.trim().isEmpty) {
      return AiHairResult(
        success: false,
        imageBytes: sourceImageBytes,
        appliedStyle: selectedStyle,
        message: 'AI API Key မထည့်ရသေးပါ။ မူလပုံကို ပြသထားပါသည်။',
        isMockFallback: true,
      );
    }

    final String prompt =
        'Edit only the person\'s hair in this photo to apply: "$selectedStyle". '
        'Keep the person\'s face, eyes, mouth, skin tone, expressions, clothing, and background completely unchanged. '
        'Make the hair look realistic, natural, and well-blended with the lighting.';

    final Uri uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=$_apiKey',
    );

    try {
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {'text': prompt},
                    {
                      'inlineData': {
                        'mimeType': mimeType,
                        'data': base64Encode(sourceImageBytes),
                      },
                    },
                  ],
                },
              ],
              'generationConfig': {
                'responseModalities': ['IMAGE', 'TEXT'],
              },
            }),
          )
          .timeout(const Duration(seconds: 45));

      if (response.statusCode != 200) {
        return AiHairResult(
          success: false,
          imageBytes: sourceImageBytes,
          appliedStyle: selectedStyle,
          message: 'AI Server Error (${response.statusCode})။ မူလပုံကို ဆက်ပြထားပါသည်။',
        );
      }

      final Map<String, dynamic> data =
          jsonDecode(response.body) as Map<String, dynamic>;
      final List<dynamic>? candidates = data['candidates'] as List<dynamic>?;

      if (candidates != null && candidates.isNotEmpty) {
        final Map<String, dynamic>? content =
            candidates.first['content'] as Map<String, dynamic>?;
        final List<dynamic>? parts = content?['parts'] as List<dynamic>?;

        if (parts != null) {
          for (final part in parts) {
            if (part is Map<String, dynamic> && part['inlineData'] != null) {
              final Map<String, dynamic> inlineData =
                  part['inlineData'] as Map<String, dynamic>;
              final String? base64Out = inlineData['data'] as String?;
              if (base64Out != null && base64Out.isNotEmpty) {
                return AiHairResult(
                  success: true,
                  imageBytes: base64Decode(base64Out),
                  appliedStyle: selectedStyle,
                  message: 'AI ဆံပင်ပြောင်းလဲမှု ပြီးစီးပါပြီ။',
                );
              }
            }
          }
        }
      }

      return AiHairResult(
        success: false,
        imageBytes: sourceImageBytes,
        appliedStyle: selectedStyle,
        message: 'AI ထံမှ ပုံရလဒ် ပြန်မရရှိပါ။ မူလပုံကို ပြသထားပါသည်။',
      );
    } catch (e) {
      return AiHairResult(
        success: false,
        imageBytes: sourceImageBytes,
        appliedStyle: selectedStyle,
        message: 'ချိတ်ဆက်မှု အခက်အခဲရှိပါသည်။ မူလပုံကို ပြသထားပါသည်။',
      );
    }
  }
}
