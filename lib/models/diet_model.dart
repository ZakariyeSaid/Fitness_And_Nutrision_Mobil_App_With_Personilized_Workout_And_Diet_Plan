class MealOption {
  final String name;
  final String image;

  MealOption({required this.name, required this.image});
}

class Meal {
  final String mealType; // Breakfast, Lunch, Dinner
  final List<MealOption> options;

  Meal({required this.mealType, required this.options});
}

class DailyDietPlan {
  final String day;
  final List<Meal> meals;

  DailyDietPlan({required this.day, required this.meals});
}

class WeeklyDietPlan {
  final String goal; // "Weight Loss" or "Muscle Gain"
  final List<DailyDietPlan> days;

  WeeklyDietPlan({required this.goal, required this.days});
}
