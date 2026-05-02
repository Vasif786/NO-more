import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: PdfImageViewer(),
    );
  }
}

class PdfImageViewer extends StatefulWidget {
  const PdfImageViewer({super.key});

  @override
  State<PdfImageViewer> createState() => _PdfImageViewerState();
}

class _PdfImageViewerState extends State<PdfImageViewer> {
  PdfController? _controller;
  Uint8List? pdfBytes;

  bool isRTL = true;
  PageController pageController = PageController();

  // 📂 Pick + Store PDF
  Future<void> pickPdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );

    if (result != null) {
      pdfBytes = result.files.single.bytes;

      // 🔥 Save inside app (mobile only)
      if (!kIsWeb) {
        final dir = await getApplicationDocumentsDirectory();
        final file = File("${dir.path}/saved.pdf");
        await file.writeAsBytes(pdfBytes!);
      }

      _controller = PdfController(
        document: PdfDocument.openData(pdfBytes!),
      );

      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Stretch PDF Viewer"),
          actions: [
            IconButton(
              icon: const Icon(Icons.swap_horiz),
              onPressed: () {
                setState(() {
                  isRTL = !isRTL;
                });
              },
            ),
            IconButton(
              icon: const Icon(Icons.upload_file),
              onPressed: pickPdf,
            ),
          ],
        ),
        body: pdfBytes == null
            ? const Center(child: Text("Upload PDF"))
            : PdfView.builder(
                controller: _controller!,
                scrollDirection: Axis.horizontal,

                // 🔥 Slide effect
                pageSnapping: true,

                itemBuilder: (context, pageImage, index) {
                  return SizedBox(
                    width: double.infinity,
                    height: double.infinity,
                    child: Image(
                      image: MemoryImage(pageImage.bytes),
                      fit: BoxFit.fill, // 🔥 EXACT STRETCH
                    ),
                  );
                },
              ),
      ),
    );
  }
}
