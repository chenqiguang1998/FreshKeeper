import 'dart:io';
import '../lib/services/tflite_service.dart';

Future<void> main() async {
  final svc = TfliteService();
  await svc.init(modelAsset: 'assets/models/mobilenet_v1_1.0_224.tflite', labelAsset: 'assets/labels/labels.txt');
  final lines = File('assets/test_dataset/tflite_labels.csv').readAsLinesSync();
  final out = StringBuffer();
  out.writeln('file,expected,top1,top2,top3');
  for (final line in lines.skip(1)) {
    final parts = line.split(',');
    final file = parts[0];
    final expected = parts[1];
    final top = svc.run(File(file));
    out.writeln('\$file,\$expected,\${top.length>0?top[0]['label']:''},\${top.length>1?top[1]['label']:''},\${top.length>2?top[2]['label']:''}');
  }
  Directory('results').createSync(recursive: true);
  File('results/tflite_results.csv').writeAsStringSync(out.toString());
  print('TFLite evaluation completed -> results/tflite_results.csv');
}
