import 'dart:convert';
import 'dart:typed_data';
import 'package:google_generative_ai/google_generative_ai.dart';

class AiService {
  final String apiKey;

  AiService({required this.apiKey});

  /// Parse user voice intent
  Future<Map<String, dynamic>> parseVoiceInput(String text) async {
    final model = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: apiKey,
    );

    final prompt = '''
Anda adalah asisten keuangan pribadi. Ekstrak informasi dari teks berikut menjadi JSON.
Teks: "$text"

Format balasan HANYA JSON tanpa awalan/akhiran markdown dengan kunci berikut:
{
  "amount": (angka murni tanpa titik/koma),
  "transactionType": ("income" atau "expense"),
  "description": (deskripsi singkat maksimal 5 kata),
  "category": (kategori tebakan singkat)
}
''';

    final response = await model.generateContent([Content.text(prompt)]);
    final rawJson = _cleanJson(response.text ?? '{}');
    return jsonDecode(rawJson);
  }

  /// Parse receipt image
  Future<Map<String, dynamic>> parseReceiptImage(Uint8List imageBytes, String mimeType) async {
    final model = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: apiKey,
    );

    final prompt = '''
Anda adalah asisten keuangan pribadi. Baca gambar struk belanja ini dan ekstrak informasinya menjadi JSON.
Cari total harga akhir yang harus dibayar.

Format balasan HANYA JSON tanpa awalan/akhiran markdown dengan kunci berikut:
{
  "amount": (angka murni dari total bayar tanpa titik/koma),
  "transactionType": "expense",
  "description": (nama toko / merchant dari struk),
  "category": (tebakan kategori struk misal Makanan, Belanja, dll)
}
''';

    final response = await model.generateContent([
      Content.multi([
        TextPart(prompt),
        DataPart(mimeType, imageBytes),
      ])
    ]);
    
    final rawJson = _cleanJson(response.text ?? '{}');
    return jsonDecode(rawJson);
  }

  String _cleanJson(String text) {
    var cleaned = text.trim();
    if (cleaned.startsWith('```json')) {
      cleaned = cleaned.substring(7);
    } else if (cleaned.startsWith('```')) {
      cleaned = cleaned.substring(3);
    }
    if (cleaned.endsWith('```')) {
      cleaned = cleaned.substring(0, cleaned.length - 3);
    }
    return cleaned.trim();
  }
}
