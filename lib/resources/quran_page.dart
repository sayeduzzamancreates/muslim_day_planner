import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class QuranPage extends StatelessWidget {
  const QuranPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Qur’an"), centerTitle: true),
      body: kIsWeb
          ? SfPdfViewer.network('assets/assets/pdf/quran.pdf')
          : SfPdfViewer.asset('assets/pdf/quran.pdf'),
    );
  }
}
