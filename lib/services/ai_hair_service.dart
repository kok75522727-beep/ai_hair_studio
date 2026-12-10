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
  // ဒီနေရာမှာ Gemini API Key ထည့်ပါ (ဥပမာ 'AIzaSy...')
  static const String _apiKey = 'AQ.Ab8RN6KToydRl-PpxPlq4Ykh5_dUzHdYCv1KHZyDN11g5BcHnA';

  // Gemini image-capable model
  static const String _model = 'gemini-2.5-flash-image';

  static const List<String> _autoPresets = [
    'Natural Soft Wave Haircut & Warm Chestnut Color',
    'Modern Layered Bob & Rich Honey Brown Tone',
    'Clean Textured Crop & Natural Dark Espresso Look',
    'Sleek Shoulder Length & Subtle Caramel Highlights',
  ];

  String _buildCategoryInstruction(String styleText) {
    final String s = styleText.toLowerCase();

    if (s.contains('hair color') ||
        s.contains('color') ||
        s.contains('tone') ||
        s.contains('shade') ||
        s.contains('highlight')) {
      return 'Change hair color and tone while keeping the existing haircut shape, layers, and length as consistent as possible.';
    }
    if (s.contains('haircut') ||
        s.contains('bob') ||
        s.contains('crop') ||
        s.contains('layered')) {
      return 'Reshape the haircut, layers, and hair outline naturally to fit the person\'s face shape.';
    }
    if (s.contains('hair styler') ||
        s.contains('styler') ||
        s.contains('style') ||
        s.contains('waves') ||
        s.contains('volume')) {
      return 'Style the hair with natural waves, texture, and volume while keeping realistic hair flow.';
    }
    if (s.contains('hair care') ||
        s.contains('care') ||
        s.contains('nourished') ||
        s.contains('smooth') ||
        s.contains('shiny')) {
      return 'Make the existing hair look healthier, smoother, softer, and naturally shiny without changing the main cut.';
    }
    if (s.contains('hair length') ||
        s.contains('length') ||
        s.contains('shoulder') ||
        s.contains('short') ||
        s.contains('long')) {
      return 'Adjust overall hair length naturally while keeping the face and background untouched.';
    }
    if (s.contains('gray hair') || s.contains('gray') || s.contains('grey')) {
      return 'Naturally blend and cover gray hair strands with a natural hair shade.';
    }

    return 'Apply a balanced, natural hair makeover suited to the person while keeping face and background unchanged.';
  }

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

    if (_apiKey.trim().isEmpty || _apiKey.trim() == 'AIza...') {
      return AiHairResult(
        success: false,
        imageBytes: sourceImageBytes,
        appliedStyle: selectedStyle,
        message: 'ai_hair_service.dart ထဲတွင် API Key ထည့်ရန် လိုအပ်ပါသည်။ မူလပုံကို ပြသထားပါသည်။',
        isMockFallback: true,
      );
    }

    final String categoryFocus = _buildCategoryInstruction(selectedStyle);

    final String prompt =
        'You are a professional hair and beauty photo editor. '
        'Edit ONLY the person\'s hair in this photo to apply: "$selectedStyle". '
        'Task instruction: $categoryFocus '
        'Strictly keep the person\'s face, facial structure, eyes, eyebrows, nose, mouth, expressions, skin tone, ears, neck, clothing, and background completely unchanged. '
        'Make the hair look realistic, natural, and well-blended with the lighting.';

    final String cleanKey = _apiKey.trim();
    final Uri uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=$cleanKey',
    );

    try {
      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': cleanKey,
            },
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
        String detail = '';
        try {
          final errJson = jsonDecode(response.body);
          if (errJson is Map && errJson['error'] is Map) {
            detail = (errJson['error']['message'] ?? '').toString();
          }
        } catch (_) {}
        final shortDetail = detail.isNotEmpty
            ? ' (${detail.length > 70 ? detail.substring(0, 70) : detail})'
            : '';
        return AiHairResult(
          success: false,
          imageBytes: sourceImageBytes,
          appliedStyle: selectedStyle,
          message: 'AI Server Error (${response.statusCode})$shortDetail',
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
```[cite: 16]

ဒါကို save လုပ်ပြီး push တင်စမ်းကြည့်ပါ အကို—တစ်ခုခု ထူးခြားရင် ဒါမှမဟုတ် error တစ်ခုခု ပေါ်ရင် ပြန်ပြောပေးပါ။