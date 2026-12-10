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
  static const String _apiKey = 'AQ.Ab8RN6KToydRl-PpxPlq4Ykh5_dUzHdYCv1KHZyDN11g5BcHnA';
  static const String _model = 'gemini-2.5-flash-image';

  static const List<String> _autoPresets = [
    'Natural Soft Wave Haircut & Warm Chestnut Color',
    'Modern Layered Bob & Rich Honey Brown Tone',
    'Clean Textured Crop & Natural Dark Espresso Look',
    'Sleek Shoulder Length & Subtle Caramel Highlights',
  ];

  String _buildCategoryInstruction(String styleText) {
    final String s = styleText.toLowerCase();
    if (s.contains('color') || s.contains('tone') || s.contains('shade') || s.contains('highlight')) {
      return 'Change hair color and tone while keeping existing haircut shape and length consistent.';
    }
    if (s.contains('haircut') || s.contains('bob') || s.contains('crop') || s.contains('layered')) {
      return 'Reshape haircut, layers, and hair outline naturally to fit the face.';
    }
    if (s.contains('styler') || s.contains('style') || s.contains('waves') || s.contains('volume')) {
      return 'Style the hair with natural waves, texture, and volume.';
    }
    if (s.contains('care') || s.contains('nourished') || s.contains('smooth') || s.contains('shiny')) {
      return 'Make existing hair look healthier, smoother, softer, and naturally shiny.';
    }
    if (s.contains('length') || s.contains('shoulder') || s.contains('short') || s.contains('long')) {
      return 'Adjust overall hair length naturally while keeping face and background untouched.';
    }
    if (s.contains('gray') || s.contains('grey')) {
      return 'Naturally blend and cover gray hair strands with a natural shade.';
    }
    return 'Apply a natural hair makeover while keeping face and background unchanged.';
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

    final String cleanKey = _apiKey.trim();
    if (cleanKey.isEmpty) {
      return AiHairResult(
        success: false,
        imageBytes: sourceImageBytes,
        appliedStyle: selectedStyle,
        message: 'API Key မထည့်ရသေးပါ။ မူလပုံကို ပြသထားပါသည်။',
        isMockFallback: true,
      );
    }

    final String categoryFocus = _buildCategoryInstruction(selectedStyle);
    final String prompt =
        'Edit ONLY the person\'s hair in this photo to apply: "$selectedStyle". '
        'Focus: $categoryFocus '
        'Keep the person\'s face, eyes, eyebrows, nose, mouth, skin tone, expressions, clothing, and background completely unchanged. '
        'Make the hair look realistic, natural, and well-blended with the lighting.';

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
