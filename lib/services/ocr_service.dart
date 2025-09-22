import 'dart:io';
import 'package:flutter_tesseract_ocr/flutter_tesseract_ocr.dart';
import 'package:image/image.dart' as img;

abstract class OCRService {
  Future<Map<String,dynamic>> recognizeFromFile(File file);
}

class TesseractService implements OCRService {
  Future<String> preprocessImage(File file) async {
    // Basic preprocessing using `image` package (grayscale + resize + adaptive threshold)
    final bytes = await file.readAsBytes();
    img.Image? image = img.decodeImage(bytes);
    if (image == null) return file.path;

    // Convert to grayscale
    image = img.grayscale(image);

    // Optional: additional steps like denoise, morphological ops can be added here.
    final resized = img.copyResize(image, width: 1200);

    // Simple adaptive threshold (block-based)
    final out = img.Image(width: resized.width, height: resized.height);
    for (int y = 0; y < resized.height; y++) {
      for (int x = 0; x < resized.width; x++) {
        final p = resized.getPixelSafe(x, y);
        final l = img.getLuminance(p);
        final v = l > 150 ? 255 : 0;
        out.setPixelRgba(x, y, v, v, v, 255);
      }
    }

    final tmp = File('\${Directory.systemTemp.path}/\${DateTime.now().millisecondsSinceEpoch}_pre.png');
    await tmp.writeAsBytes(img.encodePng(out));
    return tmp.path;
  }

  /// Advanced preprocessing using OpenCV (example)
  /// Requires adding `flutter_opencv` or platform-channel native OpenCV integration.
  /// This method demonstrates how you'd call into OpenCV if you integrate it.
  Future<String> opencvPreprocess(File file) async {
    // Example (pseudocode):
    // final processedPath = await FlutterOpencv.somePreprocessMethod(file.path);
    // return processedPath;
    // Fallback to basic preprocess if OpenCV not available:
    return await preprocessImage(file);
  }

  @override
  Future<Map<String, dynamic>> recognizeFromFile(File file) async {
    final path = await opencvPreprocess(file);
    final text = await FlutterTesseractOcr.extractText(path, language: 'chi_sim+eng');
    final parsed = parseFieldsFromText(text);
    // If productionDate is null or ambiguous, generate candidates
    if(parsed['productionDate']==null){
      parsed['candidates'] = generateDateCandidates(text);
    }
    return parsed;
  }

  Map<String,dynamic> parseFieldsFromText(String raw){
    final s = raw.replaceAll(RegExp(r'[^\x00-\x7F\u4e00-\u9fa5\d\-\/:\s年月日天]'), ' ');
    DateTime? prod;
    final p = RegExp(r'(20\d{2}[\-/.]?\d{1,2}[\-/.]?\d{1,2})');
    final m = p.firstMatch(s);
    if(m!=null){
      final rawd = m.group(0)!.replaceAll(RegExp(r'[年月日\s]'), '-').replaceAll('/', '-').replaceAll('.', '-');
      try{
        final parts = rawd.split('-').where((e)=>e.isNotEmpty).toList();
        if(parts.length>=3) prod = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
      }catch(_){}
    }
    int? shelfDays;
    final sp = RegExp(r'(\d+)\s*天');
    final sm = RegExp(r'(\d+)\s*月');
    final m2 = sp.firstMatch(s);
    if(m2!=null) shelfDays = int.tryParse(m2.group(1)!);
    final m3 = sm.firstMatch(s);
    if(shelfDays==null && m3!=null) shelfDays = int.tryParse(m3.group(1)!)! * 30;
    String name = s.split('\n').map((e)=>e.trim()).firstWhere((e)=>e.isNotEmpty, orElse: ()=>'');

    return {'name': name, 'productionDate': prod?.toIso8601String(), 'shelfDays': shelfDays, 'raw': raw};
  }

  /// Generate candidate date strings by finding digit runs and trying plausible completions.
  List<String> generateDateCandidates(String raw){
    final candidates = <String>{};
    final digitRuns = RegExp(r'\d{5,8}').allMatches(raw);
    for(final m in digitRuns){
      final run = m.group(0)!;
      // try to interpret as YYYYMMDD or YYYYMDD, etc.
      if(run.length==8){
        final y = run.substring(0,4);
        final mo = run.substring(4,6);
        final d = run.substring(6,8);
        candidates.add('\$y-\$mo-\$d');
      } else if(run.length==7){
        // try insert a 0 before month/day possibilities
        final y = run.substring(0,4);
        final a = run.substring(4,6);
        final b = run.substring(6,7);
        candidates.add('\$y-\$a-0\$b');
        candidates.add('\$y-0\$a-\$b');
      } else if(run.length==6){
        final y = run.substring(0,4);
        final mo = run.substring(4,5);
        final d = run.substring(5,6);
        candidates.add('\$y-0\$mo-0\$d');
      }
    }
    // also try to find patterns like '2024/5/1' etc
    final iso = RegExp(r'(20\d{2})[\-/. ]?(\d{1,2})[\-/. ]?(\d{1,2})');
    for(final m in iso.allMatches(raw)){
      final y=m.group(1)!; final mo=m.group(2)!; final d=m.group(3)!;
      final mo2 = mo.padLeft(2,'0'); final d2 = d.padLeft(2,'0');
      candidates.add('\$y-\$mo2-\$d2');
    }
    return candidates.toList();
  }
}