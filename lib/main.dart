import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart'; // for kIsWeb

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const PdfScreen(),
    );
  }
}

class PdfScreen extends StatefulWidget {
  const PdfScreen({super.key});

  @override
  State<PdfScreen> createState() => _PdfScreenState();
}

class _PdfScreenState extends State<PdfScreen> {
  final PdfViewerController _controller = PdfViewerController();

  Uint8List? _pdfBytes;
  bool isRTL = true;

  // 📂 Pick PDF (Mobile + Web)
  Future<void> pickPdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true, // 🔥 important for web
    );

    if (result != null && result.files.single.bytes != null) {
      setState(() {
        _pdfBytes = result.files.single.bytes;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("PDF Slide Viewer"),
          actions: [
            // 🔁 RTL / LTR toggle
            IconButton(
              icon: const Icon(Icons.swap_horiz),
              onPressed: () {
                setState(() {
                  isRTL = !isRTL;
                });
              },
            ),

            // 📂 Pick PDF
            IconButton(
              icon: const Icon(Icons.upload_file),
              onPressed: pickPdf,
            ),
          ],
        ),

        body: _pdfBytes == null
            ? const Center(child: Text("Upload PDF"))
            : SfPdfViewer.memory(
                _pdfBytes!,
                controller: _controller,

                // 🔥 SLIDE EFFECT
                pageLayoutMode: PdfPageLayoutMode.single,

                // 🔥 HORIZONTAL SWIPE
                scrollDirection: PdfScrollDirection.horizontal,

                // 🔥 AUTO FIT
                onDocumentLoaded: (details) {
                  _controller.zoomLevel = 1.0;
                },

                // Optional UI
                canShowScrollHead: true,
                canShowScrollStatus: true,
              ),
      ),
    );
  }
}
