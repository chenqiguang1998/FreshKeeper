import 'package:flutter/material.dart';
import 'home_page.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({Key? key}) : super(key: key);

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _ctrl = PageController();
  int _page = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(actions: [TextButton(onPressed: () => _goHome(), child: const Text('跳过', style: TextStyle(color: Colors.white)))]),
      body: Column(children: [
        Expanded(
          child: PageView(controller: _ctrl, onPageChanged: (i)=>setState(()=>_page=i), children: [
            _buildCard('拍照录保质期', '通过拍照识别包装信息，自动填充保质期'),
            _buildCard('智能提醒', '多级提醒避免食物过期浪费'),
            _buildCard('生鲜分类', '拍照识别生鲜并自动推荐保质期'),
            _buildCard('快速录入', '常用模板，一键添加'),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton(onPressed: (){ if(_page<3) _ctrl.nextPage(duration: Duration(milliseconds:300), curve: Curves.ease); else _goHome(); }, child: Text(_page<3? '下一页' : '开始')),
        )
      ],),
    );
  }

  Widget _buildCard(String title, String desc) => Center(child: Card(margin: EdgeInsets.all(24), child: Padding(padding: EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [Text(title, style: TextStyle(fontSize:20,fontWeight: FontWeight.bold)), SizedBox(height:8), Text(desc)]))));

  void _goHome(){ Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomePage())); }
}
