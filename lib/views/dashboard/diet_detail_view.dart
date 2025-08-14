import 'package:fitness_nutrision_app/controllers/diet_controller.dart';
import 'package:fitness_nutrision_app/models/diet_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

class MealDetailView extends StatefulWidget {
  final String mealType;
  final String day;
  final String goal;

  const MealDetailView({
    super.key,
    required this.mealType,
    required this.day,
    required this.goal,
  });

  @override
  State<MealDetailView> createState() => _MealDetailViewState();
}

class _MealDetailViewState extends State<MealDetailView> {
  late Future<void> _loadDietFuture;
  late Future<String?> _loadSelectedMealFuture;

  @override
  void initState() {
    super.initState();
    final controller = Get.find<DietController>();
    _loadDietFuture = controller.loadDietPlan(widget.goal);
    _loadSelectedMealFuture =
        controller.getSelectedMealName(widget.day, widget.mealType);
  }

  @override
  Widget build(BuildContext context) {
    final DietController controller = Get.find<DietController>();

    return FutureBuilder<void>(
      future: _loadDietFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final List<MealOption> mealOptions = controller.getMealOptions(
          widget.day,
          widget.mealType,
        );
        print('Meal options loaded: ${mealOptions.length}');

        if (mealOptions.isEmpty) {
          return const Scaffold(
            body: Center(child: Text('No meals found.')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              '${widget.mealType} · ${widget.day}',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 28),
            ),
            centerTitle: true,
          ),
          body: FutureBuilder<String?>(
            future: _loadSelectedMealFuture,
            builder: (context, snapshot) {
              final selectedMeal = snapshot.data;
              final isLocked = selectedMeal != null;

              return Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    Text(
                      isLocked
                          ? 'You have selected a meal already.'
                          : 'Choose one option:',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    if (isLocked && selectedMeal != null)
                      ElevatedButton.icon(
                        onPressed: () async {
                          await controller.removeMealSelection(
                              day: widget.day, mealType: widget.mealType);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Meal selection removed.')),
                          );

                          // ✅ Refresh FutureBuilder
                          setState(() {
                            _loadSelectedMealFuture =
                                controller.getSelectedMealName(
                                    widget.day, widget.mealType);
                          });
                        },
                        icon: const Icon(
                          Icons.undo,
                          color: Colors.red,
                        ),
                        label: const Text(
                          'Undo Selection',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10))),
                      ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView.builder(
                          itemCount: mealOptions.length,
                          itemBuilder: (context, index) {
                            final meal = mealOptions[index];
                            return Card(
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        ClipRRect(
                                          borderRadius: const BorderRadius.only(
                                            topLeft: Radius.circular(12),
                                            bottomLeft: Radius.circular(12),
                                          ),
                                          child: Image.asset(
                                            'lib/assets/meals/${meal.image}',
                                            width: 170,
                                            height: 200,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error,
                                                    stackTrace) =>
                                                const Icon(Icons.broken_image),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            children: [
                                              Row(
                                                children: [
                                                  Container(
                                                    width: 150,
                                                    child: Text(
                                                      meal.name,
                                                      style: const TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                  ),
                                                  SizedBox(
                                                    width: 10,
                                                  ),
                                                  if (isLocked &&
                                                      meal.name == selectedMeal)
                                                    const Padding(
                                                      padding: EdgeInsets.only(
                                                          right: 12),
                                                      child: Icon(
                                                          Icons.check_circle,
                                                          color: Colors.green),
                                                    ),
                                                ],
                                              ),
                                              SizedBox(
                                                height: 30,
                                              ),
                                              ElevatedButton(
                                                onPressed: isLocked
                                                    ? null
                                                    : () async {
                                                        await controller
                                                            .saveMealSelection(
                                                          day: widget.day,
                                                          mealType:
                                                              widget.mealType,
                                                          selectedOption:
                                                              meal.name,
                                                        );
                                                        // ScaffoldMessenger.of(context)
                                                        //     .showSnackBar(SnackBar(
                                                        //         content: Text(
                                                        //             '${meal.name} selected')));

                                                        // ✅ Refresh FutureBuilder
                                                        setState(() {
                                                          _loadSelectedMealFuture =
                                                              controller
                                                                  .getSelectedMealName(
                                                                      widget
                                                                          .day,
                                                                      widget
                                                                          .mealType);
                                                        });
                                                      },
                                                style: ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        Colors.blue,
                                                    shape:
                                                        RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10))),
                                                child: Text(
                                                  'Take food',
                                                  style: TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.bold),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ));
                          }),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
