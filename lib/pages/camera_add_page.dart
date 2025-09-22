import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/ocr_service.dart';
import '../services/service_factory.dart';

class CameraAddPage extends StatefulWidget {
  const CameraAddPage({Key? key}) : super(key: key);

  @override
  State<CameraAddPage> createState() => _CameraAddPageState();
}

class _CameraAddPageState extends State<CameraAddPage> {
  File? _image;
  bool _loading = false;
  String _recognizedText = '';

  Future<void> _takePhoto() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 90,
    );

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _loading = true;
      });

      // 调用OCR服务识别文字
      try {
        final ocrService = ServiceFactory.ocrService;
        final result = await ocrService.recognizeFromFile(_image!);
        setState(() {
          _recognizedText = result['text'] ?? '';
          _loading = false;
        });
      } catch (e) {
        setState(() {
          _recognizedText = '识别失败: $e';
          _loading = false;
        });
      }
    }
  }

  Future<void> _scanBarcode() async {
    // TODO: 实现二维码/条形码扫描功能
    // 可以使用camera包和barcode_scan包来实现
    print('扫描功能待实现');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('拍照添加物品'),
        actions: [
          IconButton(
            icon: Icon(Icons.qr_code_scanner),
            onPressed: _scanBarcode,
            tooltip: '扫描二维码',
          ),
        ],
      ),
      body: Column(
        children: [
          if (_image != null)
            Expanded(
              child: Image.file(_image!, fit: BoxFit.contain),
            ),
          if (_loading) CircularProgressIndicator(),
          if (_recognizedText.isNotEmpty)
            Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                '识别结果: $_recognizedText',
                style: TextStyle(fontSize: 16),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _takePhoto,
        child: Icon(Icons.camera),
        backgroundColor: Colors.green,
      ),
    );
  }
}