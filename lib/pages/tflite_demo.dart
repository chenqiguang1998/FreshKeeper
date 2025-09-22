import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/image_recognition_service.dart';
import '../services/service_factory.dart';

class TFLiteDemoPage extends StatefulWidget {
  const TFLiteDemoPage({Key? key}) : super(key: key);

  @override
  State<TFLiteDemoPage> createState() => _TFLiteDemoPageState();
}

class _TFLiteDemoPageState extends State<TFLiteDemoPage> {
  File? _image;
  bool _loading = false;
  List<Map<String,dynamic>> _results = [];

  Future<void> _pick(ImageSource src) async {
    final p = await ImagePicker().pickImage(source: src);
    if(p==null) return;
    setState(()=>_loading=true);
    _image = File(p.path);
    final res = await ServiceFactory.imageRecog.classify(_image!);
    setState(() {
      _results = res;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('生鲜识别 Demo')),
      body: Column(children: [
        if(_image!=null) Image.file(_image!, height:200),
        if(_loading) CircularProgressIndicator(),
        Expanded(child: ListView.builder(itemCount:_results.length,itemBuilder:(c,i){
          final r=_results[i];
          return ListTile(title: Text(r['label']??''), trailing: Text(((r['score']??0.0)*100).toStringAsFixed(1)+'%'));
        })),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          ElevatedButton.icon(onPressed: ()=>_pick(ImageSource.camera), icon: Icon(Icons.camera), label: Text('拍照')),
          SizedBox(width:12),
          ElevatedButton.icon(onPressed: ()=>_pick(ImageSource.gallery), icon: Icon(Icons.photo), label: Text('相册')),
        ],)
      ],),
    );
  }
}