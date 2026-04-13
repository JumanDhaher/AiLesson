import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:pdfx/pdfx.dart';

class PdfPickResult {
  final String name;
  final Uint8List bytes;
  PdfPickResult({required this.name, required this.bytes});
}

class PdfService {
  /// Pick a PDF file and return its bytes + name
  Future<PdfPickResult?> pickPdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;
    final file = result.files.first;
    if (file.bytes == null) return null;
    return PdfPickResult(name: file.name, bytes: file.bytes!);
  }

  /// Convert PDF bytes → list of JPEG images (one per page, max 6 pages)
  /// Returns List<Uint8List> where each item is a JPEG image
  Future<List<Uint8List>> pdfToImages(Uint8List pdfBytes) async {
    final images = <Uint8List>[];

    final document = await PdfDocument.openData(pdfBytes);
    final pageCount = document.pagesCount;
    final maxPages = pageCount < 6 ? pageCount : 6;

    for (var i = 1; i <= maxPages; i++) {
      try {
        final page = await document.getPage(i);
        final pageImage = await page.render(
          width: page.width * 1.5,
          height: page.height * 1.5,
          format: PdfPageImageFormat.jpeg,
          backgroundColor: '#FFFFFF',
        );
        await page.close();

        if (pageImage != null && pageImage.bytes != null) {
          images.add(pageImage.bytes!);
        }
      } catch (e) {
        // skip failed page
        continue;
      }
    }

    await document.close();
    return images;
  }
}
