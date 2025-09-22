import 'dart:io';
import 'package:tflite/tflite.dart';

abstract class ImageRecognitionService {
  Future<List<Map<String,dynamic>>> classify(File image, {int topK = 3});
}

class TfliteImageRecognitionService implements ImageRecognitionService {
  bool _inited = false;

  Future<void> _ensureInit() async {
    if(!_inited){
      try{
        await Tflite.loadModel(model: 'assets/models/mobilenet_v1_1.0_224.tflite', labels: 'assets/labels/labels.txt');
      }catch(e){}
      _inited = true;
    }
  }

  @override
  Future<List<Map<String, dynamic>>> classify(File image, {int topK = 3}) async {
    await _ensureInit();
    final res = await Tflite.runModelOnImage(path: image.path, numResults: topK, imageMean: 127.5, imageStd: 127.5);
    if(res==null) return [];
    return List<Map<String,dynamic>>.from(res.map((e)=>{'label': e['label'] ?? e['detectedClass'], 'score': e['confidence'] ?? e['probability'] ?? e['score']}));
  }
}
