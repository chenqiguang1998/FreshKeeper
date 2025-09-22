import 'dart:io';
import 'package:csv/csv.dart';
import '../lib/services/tesseract_service.dart';

Future<void> main() async {
  final svc = TesseractService();
  final csv = File('assets/test_dataset/ocr_labels.csv').readAsStringSync();
  final rows = const CsvToListConverter().convert(csv);
  final out = StringBuffer();
  out.writeln('file,expected_date,recognized_date,ok_date,raw');
  for (final r in rows.skip(1)) {
    final file = r[0] as String;
    final expectedDate = r[1] as String;
    final res = await svc.recognizeFromFile(File(file));
    final recDate = res['productionDate'] ?? '';
    final ok = (recDate.startsWith(expectedDate)) ? '1' : '0';
    out.writeln('\$file,\$expectedDate,\$recDate,\$ok,"${(res['raw'] ?? '').replaceAll('\n',' ')}"');
  }
  Directory('results').createSync(recursive: true);
  File('results/ocr_results.csv').writeAsStringSync(out.toString());
  print('OCR evaluation completed -> results/ocr_results.csv');
}
