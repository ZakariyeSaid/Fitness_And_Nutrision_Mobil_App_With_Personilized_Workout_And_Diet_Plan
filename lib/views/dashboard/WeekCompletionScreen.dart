// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:fitness_nutrision_app/controllers/progress_controller.dart';

// class WeekCompletionScreen extends StatelessWidget {
//   final ProgressController controller = Get.find();

//   @override
//   Widget build(BuildContext context) {
//     final summary = controller.getReportSummary();
//     final percent = double.parse(summary['percent']);

//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Week Completed!'),
//         automaticallyImplyLeading: false,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.celebration, size: 80, color: Colors.amber),
//             SizedBox(height: 20),
//             Text(
//               'Congratulations!',
//               style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
//             ),
//             SizedBox(height: 10),
//             Text(
//               'You completed ${summary['both']} of ${summary['total']} days fully',
//               style: TextStyle(fontSize: 18),
//               textAlign: TextAlign.center,
//             ),
//             SizedBox(height: 30),
//             CircularProgressIndicator(
//               value: percent / 100,
//               strokeWidth: 10,
//               backgroundColor: Colors.grey[300],
//               valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
//             ),
//             SizedBox(height: 10),
//             Text(
//               '${percent.toStringAsFixed(0)}% Completion',
//               style: TextStyle(fontSize: 20),
//             ),
//             SizedBox(height: 40),
//             ElevatedButton(
//               onPressed: () {
//                 controller.startNewWeek();
//                 Get.offAllNamed('/home'); // Replace with your home route
//               },
//               child: Padding(
//                 padding:
//                     const EdgeInsets.symmetric(vertical: 15, horizontal: 30),
//                 child: Text(
//                   'Start Next Week',
//                   style: TextStyle(fontSize: 18),
//                 ),
//               ),
//               style: ElevatedButton.styleFrom(
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//               ),
//             ),
//             SizedBox(height: 20),
//             TextButton(
//               onPressed: () => Get.toNamed('/weekly-progress'),
//               child: Text(
//                 'View Detailed Report',
//                 style: TextStyle(fontSize: 16),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
