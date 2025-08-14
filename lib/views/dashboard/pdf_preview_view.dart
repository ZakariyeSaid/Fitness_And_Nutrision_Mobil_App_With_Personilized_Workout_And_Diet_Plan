// import 'dart:typed_data';

// import 'package:flutter/widgets.dart';

// class PdfPreviewScreen extends StatefulWidget {
//   final Uint8List pdfBytes;
//   final String currentUserFullName;

//   const PdfPreviewScreen({
//     Key? key,
//     required this.pdfBytes,
//     required this.currentUserFullName,
//   }) : super(key: key);

//   @override
//   State<PdfPreviewScreen> createState() => _PdfPreviewScreenState();
// }

// class _PdfPreviewScreenState extends State<PdfPreviewScreen> {
//   String? _savedFilePath;
//   bool _saving = false;

//   Future<void> _saveToDownloads() async {
//     if (_saving) return;
//     setState(() => _saving = true);

//     try {
//       final status = await Permission.manageExternalStorage.request();
//       if (!status.isGranted) {
//         Get.snackbar('Permission Denied', 'Storage permission is required.');
//         setState(() => _saving = false);
//         return;
//       }

//       final downloadsDir = Directory('/storage/emulated/0/Download');
//       if (!await downloadsDir.exists()) {
//         throw 'Downloads directory not accessible';
//       }

//       final safeName = widget.currentUserFullName.replaceAll(' ', '_');
//       final fileName =
//           'WeeklyProgress_${safeName}_${DateTime.now().millisecondsSinceEpoch}.pdf';
//       final filePath = '${downloadsDir.path}/$fileName';
//       final file = File(filePath);
//       await file.writeAsBytes(widget.pdfBytes);
//       _savedFilePath = file.path;

//       Get.snackbar('✅ PDF Saved', 'Saved to: $filePath');
//       final result = await OpenFile.open(filePath);
//       print('📂 Open result: ${result.message}');
//     } catch (e) {
//       Get.snackbar('❌ Save Failed', 'Could not save file: $e');
//     } finally {
//       setState(() => _saving = false);
//     }
//   }

//   void _openFile() {
//     if (_savedFilePath != null) {
//       OpenFile.open(_savedFilePath!);
//     } else {
//       Get.snackbar('Info', 'Please save the file first.');
//     }
//   }

//   void _shareFile() {
//     if (_savedFilePath != null) {
//       Share.shareFiles([_savedFilePath!],
//           text: 'Weekly Progress Report - ${widget.currentUserFullName}');
//     } else {
//       Get.snackbar('Info', 'Please save the file first.');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Weekly Progress PDF')),
//       body: Column(
//         children: [
//           Expanded(
//             child: PdfPreview(
//               build: (format) => widget.pdfBytes,
//               allowPrinting: false,
//               allowSharing: false,
//             ),
//           ),
//           if (_saving)
//             const Padding(
//               padding: EdgeInsets.all(8.0),
//               child: CircularProgressIndicator(),
//             ),
//           Padding(
//             padding: const EdgeInsets.symmetric(vertical: 8.0),
//             child: Wrap(
//               spacing: 10,
//               children: [
//                 ElevatedButton.icon(
//                   onPressed: _saving || _savedFilePath != null
//                       ? null
//                       : _saveToDownloads,
//                   icon: const Icon(Icons.download),
//                   label: const Text("Save"),
//                 ),
//                 ElevatedButton.icon(
//                   onPressed: _savedFilePath == null ? null : _openFile,
//                   icon: const Icon(Icons.open_in_new),
//                   label: const Text("Open"),
//                 ),
//                 ElevatedButton.icon(
//                   onPressed: _savedFilePath == null ? null : _shareFile,
//                   icon: const Icon(Icons.share),
//                   label: const Text("Share"),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
