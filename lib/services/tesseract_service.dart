import 'dart:io';
import 'package:flutter_tesseract_ocr/flutter_tesseract_ocr.dart';
import 'package:image/image.dart' as img;

class TesseractService {
  Future<String> preprocessImage(File file) async {
    final bytes = await file.readAsBytes();
    img.Image? image = img.decodeImage(bytes);
    if (image == null) return file.path;

    image = img.grayscale(image);
    final resized = img.copyResize(image, width: 1200);

    for (int y = 0; y < resized.height; y++) {
      for (int x = 0; x < resized.width; x++) {
        final p = resized.getPixelSafe(x, y);
        final l = img.getLuminance(p);
        final v = l > 150 ? 255 : 0;
        resized.setPixelRgba(x, y, v, v, v);
      }
    }

    final tmp = File('${Directory.systemTemp.path}/${DateTime.now().millisecondsSinceEpoch}.png');
    await tmp.writeAsBytes(img.encodePng(resized));
    return tmp.path;
  }

  Future<String> extractText(String imagePath) async {
    final text = await FlutterTesseractOcr.extractText(imagePath, language: 'chi_sim+eng');
    return text;
  }

  Map<String, dynamic> parseFieldsFromText(String rawText) {
    final s = rawText.replaceAll(RegExp(r'[^\x00-\x7F\u4e00-\u9fa5\d\-\/:\s年月日天]'), ' ');

    DateTime? prodDate;
    final patterns = [
      RegExp(r'(20\d{2}[\-/.]?\d{1,2}[\-/.]?\d{1,2})'),
      RegExp(r'(\d{4}年\d{1,2}月\d{1,2}日)'),
      RegExp(r'(\d{2}[./-]\d{1,2}[./-]\d{1,2})'),
    ];
    for (final p in patterns) {
      final m = p.firstMatch(s);
      if (m != null) {
        final raw = m.group(0)!.replaceAll(RegExp(r'[年月日\s]'), '-').replaceAll('/', '-').replaceAll('.', '-');
        try {
          final parts = raw.split('-').where((e) => e.isNotEmpty).toList();
          if (parts.length >= 3) {
            final y = int.parse(parts[0]);
            final mo = int.parse(parts[1]);
            final d = int.parse(parts[2]);
            prodDate = DateTime(y, mo, d);
            break;
          }
        } catch (e) {
          continue;
        }
      }
    }

    int? shelfDays;
    final shelfPatterns = [
      RegExp(r'(\d+)\s*天'),
      RegExp(r'(\d+)\s*月'),
      RegExp(r'(\d+)\s*年'),
      RegExp(r'(\d+)\s*[Mm]'),
    ];
    for (final p in shelfPatterns) {
      final m = p.firstMatch(s);
      if (m != null) {
        final v = int.tryParse(m.group(1)!);
        if (v != null) {
          if (p.pattern.contains('天')) shelfDays = v;
          else if (p.pattern.contains('月') || p.pattern.contains('[Mm]')) shelfDays = v * 30;
          else if (p.pattern.contains('年')) shelfDays = v * 365;
          break;
        }
      }
    }

    String? name;
    final lines = s.split(RegExp(r'[\n\r]+')).map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    if (lines.isNotEmpty) name = lines.first;
    final keywords = ['纯', '牛奶', '鸡蛋', '面包', '酸奶', '饮料', '肉', '猪', '牛', '鸡', '鱼'];
    for (final l in lines) {
      for (final k in keywords) if (l.contains(k)) { name = l; break; }
    }

    return {'name': name ?? '', 'productionDate': prodDate?.toIso8601String(), 'shelfDays': shelfDays, 'raw': rawText};
  }

  Future<Map<String, dynamic>> recognizeFromFile(File file) async {
    final pre = await preprocessImage(file);
    final text = await extractText(pre);
    final parsed = parseFieldsFromText(text);
    return parsed;
  }
}
