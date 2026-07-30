import 'dart:convert';
import 'dart:io';

import 'package:google_generative_ai/google_generative_ai.dart';

class ReceiptScanResult {
  const ReceiptScanResult({
    this.merchantName,
    this.amount,
    this.date,
    this.category,
  });

  final String? merchantName;
  final double? amount;
  final DateTime? date;
  final String? category;
}

class GeminiReceiptScanner {
  GeminiReceiptScanner({GenerativeModel? model})
      : _model = model ?? _createModel();

  static const _apiKey = String.fromEnvironment('GEMINI_API_KEY');

  final GenerativeModel _model;

  static GenerativeModel _createModel() {
    if (_apiKey.isEmpty) {
      throw StateError(
        'Missing GEMINI_API_KEY. Run with --dart-define=GEMINI_API_KEY=your_key.',
      );
    }

    return GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: _apiKey,
      generationConfig: GenerationConfig(responseMimeType: 'application/json'),
    );
  }

  Future<ReceiptScanResult> scan(File receipt) async {
    final imageBytes = await receipt.readAsBytes();
    final response = await _model.generateContent([
      Content.multi([
         TextPart(
          'Read this receipt. Respond with a JSON object only, using these keys: '
          'merchant_name (string or null), amount (number or null), '
          'date (YYYY-MM-DD or null), category (one of Food, Transport, '
          'Shopping, Entertainment, Health, Utilities, Other, or null). '
          'Use the final amount paid as amount. Do not guess values.',
        ),
        DataPart(_mimeTypeFor(receipt.path), imageBytes),
      ]),
    ]);

    final text = response.text?.trim();
    if (text == null || text.isEmpty) {
      throw const FormatException('Gemini returned no receipt data.');
    }

    final data = jsonDecode(_jsonObject(text)) as Map<String, dynamic>;
    return ReceiptScanResult(
      merchantName: _stringOrNull(data['merchant_name']),
      amount: _doubleOrNull(data['amount']),
      date: _dateOrNull(data['date']),
      category: _stringOrNull(data['category']),
    );
  }

  static String _mimeTypeFor(String path) {
    final extension = path.split('.').last.toLowerCase();
    return switch (extension) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };
  }

  static String _jsonObject(String value) {
    final withoutFence = value
        .replaceFirst(RegExp(r'^```(?:json)?\s*'), '')
        .replaceFirst(RegExp(r'\s*```$'), '');
    final start = withoutFence.indexOf('{');
    final end = withoutFence.lastIndexOf('}');
    if (start == -1 || end == -1 || end < start) {
      throw const FormatException('Gemini did not return a JSON object.');
    }
    return withoutFence.substring(start, end + 1);
  }

  static String? _stringOrNull(Object? value) {
    final result = value?.toString().trim();
    return result == null || result.isEmpty || result == 'null' ? null : result;
  }

  static double? _doubleOrNull(Object? value) =>
      value is num ? value.toDouble() : double.tryParse(value?.toString() ?? '');

  static DateTime? _dateOrNull(Object? value) =>
      DateTime.tryParse(value?.toString() ?? '');
}
