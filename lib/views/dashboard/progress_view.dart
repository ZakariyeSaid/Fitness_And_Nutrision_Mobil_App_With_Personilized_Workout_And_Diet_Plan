import 'dart:io';
import 'dart:typed_data';
import 'package:fitness_nutrision_app/controllers/progress_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:fl_chart/fl_chart.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

class WeeklyProgressView extends StatefulWidget {
  const WeeklyProgressView({Key? key}) : super(key: key);

  @override
  State<WeeklyProgressView> createState() => _WeeklyProgressViewState();
}

class _WeeklyProgressViewState extends State<WeeklyProgressView> {
  final ProgressController controller = Get.put(ProgressController());
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String currentUserFullName = 'User';

  @override
  void initState() {
    super.initState();
    _requestPermissions();
    _fetchUserFullName();
    controller.fetchWeeklyProgress();
  }

  Future<void> _requestPermissions() async {
    await Permission.storage.request();
  }

  Future<void> _fetchUserFullName() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        final doc = await _firestore.collection('users').doc(user.uid).get();
        if (doc.exists) {
          setState(() {
            currentUserFullName = doc.data()?['name'] ?? 'User';
          });
        }
      }
    } catch (e) {
      print('Failed to fetch user full name: $e');
    }
  }

  String getRecommendation(double percent) {
    if (percent >= 80) return 'Excellent job! Keep it up.';
    if (percent >= 50) return 'Good work! Try to be more consistent.';
    return "Let's push harder next week. You can do it!";
  }

  Color getRecommendationColor(double percent) {
    if (percent >= 80) return Colors.green;
    if (percent >= 50) return Colors.orange;
    return Colors.red;
  }

  Future<Uint8List> _generatePdfBytes() async {
    final pdf = pw.Document();

    final summary = controller.getReportSummary();
    final reportLines = controller.generateDetailedReport();
    final percent = double.parse(summary['percent']);
    final recommendationText = getRecommendation(percent);
    final recommendationColor = getRecommendationColor(percent);

    pdf.addPage(
      pw.Page(
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Weekly Progress Report',
                style:
                    pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Text('Report for: $currentUserFullName',
                style:
                    pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 20),
            pw.Text('Summary:',
                style:
                    pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Bullet(text: 'Total Days: ${summary['total']}'),
            pw.Bullet(text: 'Completion %: ${summary['percent']}%'),
            pw.Bullet(text: '✅ Both Diet & Workout: ${summary['both']}'),
            pw.Bullet(text: '🟡 Only Diet: ${summary['onlyDiet']}'),
            pw.Bullet(text: '🟠 Only Workout: ${summary['onlyWorkout']}'),
            pw.Bullet(text: '❌ No Activity: ${summary['none']}'),
            pw.SizedBox(height: 20),
            pw.Text('Detailed Report:',
                style:
                    pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
            ...reportLines.map((line) => pw.Text(line)),
            pw.SizedBox(height: 30),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                color: PdfColor.fromInt(recommendationColor.value),
                borderRadius: pw.BorderRadius.circular(10),
              ),
              child: pw.Center(
                child: pw.Text(
                  recommendationText,
                  style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.white),
                  textAlign: pw.TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return pdf.save();
  }

  void _onPdfButtonPressed() async {
    try {
      final pdfBytes = await _generatePdfBytes();
      final directory = await getExternalStorageDirectory();
      final filePath = '${directory!.path}/progress_report.pdf';
      final file = File(filePath);
      await file.writeAsBytes(pdfBytes);
      await OpenFile.open(filePath);
      Get.snackbar('PDF Saved', 'Saved to: $filePath');
    } catch (e) {
      print("❌ Failed to open or generate PDF: $e");
      Get.snackbar('Error', 'Failed to generate or open PDF: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Weekly Progress'),
            if (currentUserFullName.isNotEmpty)
              Text('User: $currentUserFullName',
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w400)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: _onPdfButtonPressed,
            tooltip: 'Show PDF Preview',
          ),
        ],
      ),
      body: Obx(() {
        final summary = controller.getReportSummary();
        final reportLines = controller.generateDetailedReport();
        final double percent = double.parse(summary['percent']);
        final double bothDone = summary['both']?.toDouble() ?? 0;
        final double dietOnly = summary['onlyDiet']?.toDouble() ?? 0;
        final double workoutOnly = summary['onlyWorkout']?.toDouble() ?? 0;
        final double noActivity = summary['none']?.toDouble() ?? 0;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Weekly Completion',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 120,
                        height: 120,
                        child: CircularProgressIndicator(
                          value: percent / 100,
                          strokeWidth: 10,
                          backgroundColor: Colors.grey[300],
                          valueColor:
                              const AlwaysStoppedAnimation<Color>(Colors.green),
                        ),
                      ),
                      Text('${percent.toStringAsFixed(0)}%',
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                      '${summary['both']} of ${summary['total']} days fully completed',
                      style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 200,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                        sections: [
                          PieChartSectionData(
                              color: Colors.green,
                              value: bothDone,
                              title: 'Both',
                              radius: 50),
                          PieChartSectionData(
                              color: Colors.orange,
                              value: dietOnly,
                              title: 'Diet',
                              radius: 45),
                          PieChartSectionData(
                              color: Colors.deepPurple,
                              value: workoutOnly,
                              title: 'Workout',
                              radius: 40),
                          PieChartSectionData(
                              color: Colors.red,
                              value: noActivity,
                              title: 'None',
                              radius: 35),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: getRecommendationColor(percent),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      getRecommendation(percent),
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  // Week Completion Section
                  FutureBuilder<bool>(
                    future: controller.checkIfWeekCompleted(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return SizedBox.shrink();
                      }

                      if (snapshot.data == true) {
                        return Column(
                          children: [
                            SizedBox(height: 20),
                            FutureBuilder<bool>(
                              future: controller.hasCompletedCurrentWeek(),
                              builder: (context, completedSnapshot) {
                                if (completedSnapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return CircularProgressIndicator();
                                }

                                if (completedSnapshot.data == false) {
                                  return SizedBox(
                                    width: 130,
                                    child: ElevatedButton(
                                      onPressed: () async {
                                        await controller.markWeekAsCompleted();
                                        setState(() {});
                                        Get.snackbar(
                                          'Week Completed!',
                                          'You have successfully completed this week!',
                                          backgroundColor: Colors.green,
                                        );
                                      },
                                      child: Text(
                                        'Complete This Week',
                                        style: TextStyle(
                                            color: Colors.white, fontSize: 14),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                          padding: EdgeInsets.symmetric(
                                              vertical: 16),
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10))),
                                    ),
                                  );
                                } else {
                                  return Column(
                                    children: [
                                      Text(
                                        'Week Completed!',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.green,
                                        ),
                                      ),
                                      SizedBox(height: 10),
                                      Text(
                                        'Your progress for this week has been saved.',
                                        textAlign: TextAlign.center,
                                      ),
                                      SizedBox(height: 10),
                                      SizedBox(
                                        width: 120,
                                        child: ElevatedButton(
                                          onPressed: () async {
                                            final confirm = await Get.dialog(
                                              AlertDialog(
                                                title: Text('Start New Week?'),
                                                content: Text(
                                                    'This will reset all progress for the new week. Continue?'),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () =>
                                                        Get.back(result: false),
                                                    child: Text('Cancel'),
                                                  ),
                                                  TextButton(
                                                    onPressed: () =>
                                                        Get.back(result: true),
                                                    child: Text('Confirm'),
                                                  ),
                                                ],
                                              ),
                                            );

                                            if (confirm == true) {
                                              await controller.startNewWeek();
                                              setState(() {});
                                            }
                                          },
                                          child: Text(
                                            'Start Next Week',
                                            style:
                                                TextStyle(color: Colors.white),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.blue,
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 16),
                                              shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10))),
                                        ),
                                      )
                                    ],
                                  );
                                }
                              },
                            ),
                          ],
                        );
                      }

                      return SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView.separated(
                itemCount: reportLines.length,
                separatorBuilder: (_, __) => const Divider(height: 0),
                itemBuilder: (context, index) {
                  final line = reportLines[index];
                  final icon = line.startsWith('✅')
                      ? Icons.check_circle
                      : line.startsWith('🟡')
                          ? Icons.lunch_dining
                          : line.startsWith('🟠')
                              ? Icons.fitness_center
                              : Icons.cancel;
                  final color = line.startsWith('✅')
                      ? Colors.green
                      : line.startsWith('🟡')
                          ? Colors.orange
                          : line.startsWith('🟠')
                              ? Colors.deepPurple
                              : Colors.red;
                  return ListTile(
                    leading: Icon(icon, color: color),
                    title: Text(line),
                  );
                },
              ),
            ),
          ],
        );
      }),
    );
  }
}
