// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:intl/intl.dart';
// import 'package:fitness_nutrision_app/controllers/progress_controller.dart';

// class WeeklyHistoryView extends StatelessWidget {
//   final ProgressController controller = Get.find();

//   String _formatWeekId(String weekId) {
//     try {
//       final parts = weekId.split('_');
//       final year = int.parse(parts[1]);
//       final month = int.parse(parts[2]);
//       final day = int.parse(parts[3]);
//       final date = DateTime(year, month, day);
//       return DateFormat('MMM d, yyyy').format(date);
//     } catch (e) {
//       return weekId;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Weekly History'),
//       ),
//       body: FutureBuilder<List<Map<String, dynamic>>>(
//         future: controller.getCompletedWeeks(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           if (!snapshot.hasData || snapshot.data!.isEmpty) {
//             return const Center(child: Text('No completed weeks yet'));
//           }

//           final completedWeeks = snapshot.data!;

//           return ListView.builder(
//             itemCount: completedWeeks.length,
//             itemBuilder: (context, index) {
//               final week = completedWeeks[index];
//               return FutureBuilder<Map<String, dynamic>>(
//                 future: controller.getWeekSummary(week['weekId']),
//                 builder: (context, weekSnapshot) {
//                   if (!weekSnapshot.hasData) {
//                     return const ListTile(title: Text('Loading...'));
//                   }

//                   final summary = weekSnapshot.data!;
//                   final percent = double.parse(summary['percent']);

//                   return Card(
//                     margin:
//                         const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                     child: ListTile(
//                       title: Text(_formatWeekId(week['weekId'])),
//                       subtitle: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                               'Completed: ${DateFormat('MMM d, yyyy').format(week['completedAt'])}'),
//                           Text('Progress: ${percent.toStringAsFixed(0)}%'),
//                         ],
//                       ),
//                       trailing: const Icon(Icons.chevron_right),
//                       onTap: () {
//                         controller.selectedWeekId.value = week['weekId'];
//                         controller.fetchWeeklyProgress();
//                         Get.back(); // Return to weekly progress view
//                       },
//                     ),
//                   );
//                 },
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }
