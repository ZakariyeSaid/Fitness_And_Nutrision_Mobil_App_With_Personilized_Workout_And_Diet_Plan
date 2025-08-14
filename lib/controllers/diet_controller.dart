import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fitness_nutrision_app/models/diet_model.dart';
import 'package:get/get.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';

class DietController extends GetxController {
  final Rx<WeeklyDietPlan?> _currentPlan = Rx<WeeklyDietPlan?>(null);
  WeeklyDietPlan? get currentPlan => _currentPlan.value;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Load user's diet plan based on stored goal
  Future<void> loadUserDietPlan() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final userDoc = await _firestore.collection('users').doc(user.uid).get();
    final goal = userDoc.data()?['goal'] ?? 'weightloss';
    await loadDietPlan(goal);
  }

  /// Final rewritten loadDietPlan: Builds the WeeklyDietPlan with days
  Future<void> loadDietPlan(String goal) async {
    final formattedGoal = goal.toLowerCase().replaceAll(' ', '');
    print('Loading diet plan for: $formattedGoal');

    // Choose the correct meals data
    final mealsData =
        formattedGoal == 'weightloss' ? _weightLossMeals() : _muscleGainMeals();

    // Build the days list
    final List<DailyDietPlan> days = mealsData.entries.map((dayEntry) {
      final String dayName = dayEntry.key;
      final Map<String, List<MealOption>> mealTypes = dayEntry.value;

      final List<Meal> meals = mealTypes.entries.map((mealEntry) {
        final String mealType = mealEntry.key;
        final List<MealOption> options = mealEntry.value;

        return Meal(mealType: mealType, options: options);
      }).toList();

      return DailyDietPlan(day: dayName, meals: meals);
    }).toList();

    // Assign the fully built WeeklyDietPlan
    _currentPlan.value = WeeklyDietPlan(goal: formattedGoal, days: days);
  }

  DailyDietPlan? getDailyPlan(String day) {
    return _currentPlan.value?.days.firstWhereOrNull((d) => d.day == day);
  }

  List<MealOption> getMealOptions(String day, String mealType) {
    final dayPlan = getDailyPlan(day);
    final meal = dayPlan?.meals.firstWhereOrNull((m) => m.mealType == mealType);
    return meal?.options ?? [];
  }

  /// Save selected meal in Firestore
  Future<void> saveMealSelection({
    required String day,
    required String mealType,
    required String selectedOption,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final goal = await _getCurrentGoal();
    final weekId = getWeekId();
    final docRef = _firestore
        .collection('diet_progress')
        .doc(user.uid)
        .collection('goals')
        .doc(goal)
        .collection('weeks')
        .doc(weekId)
        .collection('days')
        .doc(day);

    final existing = await docRef.get();
    if (existing.exists && existing.data()?[mealType] != null) {
      return;
    }

    await docRef.set({
      mealType: {
        'selectedOption': selectedOption,
        'timestamp': DateTime.now().toIso8601String(),
      },
    }, SetOptions(merge: true));
  }

  Future<bool> isMealAlreadySelected({
    required String day,
    required String mealType,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return false;

    final goal = await _getCurrentGoal();
    final weekId = getWeekId();
    final docRef = _firestore
        .collection('diet_progress')
        .doc(user.uid)
        .collection('goals')
        .doc(goal)
        .collection('weeks')
        .doc(weekId)
        .collection('days')
        .doc(day);

    final doc = await docRef.get();
    return doc.exists && doc.data()?[mealType] != null;
  }

  Future<String?> getMealSelection({
    required String day,
    required String mealType,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final goal = await _getCurrentGoal();
    final weekId = getWeekId();
    final docRef = _firestore
        .collection('diet_progress')
        .doc(user.uid)
        .collection('goals')
        .doc(goal)
        .collection('weeks')
        .doc(weekId)
        .collection('days')
        .doc(day);

    final doc = await docRef.get();
    if (doc.exists && doc.data()?[mealType] != null) {
      return doc.data()![mealType]['selectedOption'];
    }
    return null;
  }

  Future<String?> getSelectedMealName(String day, String mealType) async {
    return await getMealSelection(day: day, mealType: mealType);
  }

  Future<void> removeMealSelection({
    required String day,
    required String mealType,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final goal = await _getCurrentGoal();
    final weekId = getWeekId();
    final docRef = _firestore
        .collection('diet_progress')
        .doc(user.uid)
        .collection('goals')
        .doc(goal)
        .collection('weeks')
        .doc(weekId)
        .collection('days')
        .doc(day);

    await docRef.set({
      mealType: FieldValue.delete(),
    }, SetOptions(merge: true));
  }

  Future<String> _getCurrentGoal() async {
    final user = _auth.currentUser;
    final userDoc = await _firestore.collection('users').doc(user!.uid).get();
    return userDoc.data()?['goal'] ?? 'weightloss';
  }

// In DietController class:
  String getWeekId() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday % 7));
    return 'week_${startOfWeek.year}_${startOfWeek.month}_${startOfWeek.day}';
  }
  // Your weightLoss and muscleGain meal data

  Map<String, Map<String, List<MealOption>>> _weightLossMeals() {
    return {
      'Saturday': {
        'Breakfast': [
          MealOption(
              name: 'Oatmeal with berries', image: 'Oatmeal_with_berries.jpeg'),
          MealOption(
              name: 'Greek yogurt with almonds',
              image: 'Greek_yogurt_with_almonds.jpg'),
          MealOption(
              name: 'Boiled eggs with avocado toast',
              image: 'Boiled_eggs_with_avocado_toast.jpeg'),
        ],
        'Lunch': [
          MealOption(
              name: 'Grilled shrimp salad', image: 'Grilled_shrimp_salad.jpg'),
          MealOption(name: 'Quinoa beef bowl', image: 'Quinoa_beef_bowl.jpeg'),
          MealOption(
              name: 'Turkey lettuce wraps', image: 'Turkey_lettuce_wrap.jpeg'),
        ],
        'Dinner': [
          MealOption(
              name: 'Baked chicken with broccoli',
              image: 'Baked_chicken_with_broccoli_rice.jpg'),
          MealOption(
              name: 'Stuffed bell peppers', image: 'Stuffed_bell_peppers.jpeg'),
          MealOption(
              name: 'Chicken with roasted corn',
              image: 'Chicken_with_roasted_corn.jpeg'),
        ],
      },
      'Sunday': {
        'Breakfast': [
          MealOption(
              name: 'Oatmeal with berries', image: 'Oatmeal_with_berries.jpeg'),
          MealOption(
              name: 'Greek yogurt with almonds',
              image: 'Greek_yogurt_with_almonds.jpg'),
          MealOption(
              name: 'Smoothie (spinach + banana)',
              image: 'Smoothie_spinach_banana.jpeg'),
        ],
        'Lunch': [
          MealOption(
              name: 'Lentil soup with whole grain',
              image: 'Lentil_soup_with_whole_grain.jpg'),
          MealOption(name: 'Chickpea salad', image: 'Chickpea_salad.jpg'),
          MealOption(
              name: 'Zucchini noodles with tomato',
              image: 'Zucchini_noodles_with_tomato.jpeg'),
        ],
        'Dinner': [
          MealOption(
              name: 'Steamed tilapia with asparagus',
              image: 'Steamed_tilapia_with_asparagus.jpeg'),
          MealOption(
              name: 'Grilled tofu with kale',
              image: 'Grilled_tofu_with_kale.jpg'),
          MealOption(
              name: 'Cauliflower rice stir fry',
              image: 'Cauliflower_rice_stir_fry.jpeg'),
        ],
      },
      'Monday': {
        'Breakfast': [
          MealOption(
              name: 'Avocado toast with egg',
              image: 'Avocado_toast_with_egg.jpg'),
          MealOption(
              name: 'Chia pudding with fruit',
              image: 'Chia_pudding_with_fruit.jpeg'),
          MealOption(
              name: 'Cottage cheese with pineapple',
              image: 'Cottage_cheese_with_pineapple.jpeg'),
        ],
        'Lunch': [
          MealOption(
              name: 'Turkey lettuce wrap', image: 'Turkey_lettuce_wrap.jpeg'),
          MealOption(
              name: 'Quinoa bowl with black beans',
              image: 'Quinoa_bowl_with_black_beans.jpg'),
          MealOption(name: 'Broccoli soup', image: 'Broccoli_soup.jpg'),
        ],
        'Dinner': [
          MealOption(
              name: 'Baked cod with green beans',
              image: 'Baked_cod_with_green_beans.jpg'),
          MealOption(
              name: 'Tofu and mushroom stir fry',
              image: 'Tofu_and_mushroom_stir_fry.jpeg'),
          MealOption(
              name: 'Chicken and roasted vegetables',
              image: 'Chicken_and_roasted_vegetables.jpeg'),
        ],
      },
      'Tuesday': {
        'Breakfast': [
          MealOption(name: 'Green smoothie', image: 'Green_smoothie.jpg'),
          MealOption(
              name: 'Scrambled eggs with spinach',
              image: 'Scrambled_eggs_with_spinach.jpeg'),
          MealOption(
              name: 'Whole grain cereal with almond milk',
              image: 'Whole_grain_cereal_with_almond_milk.jpg'),
        ],
        'Lunch': [
          MealOption(
              name: 'Grilled shrimp salad', image: 'Grilled_shrimp_salad.jpg'),
          MealOption(
              name: 'Lentil and tomato soup',
              image: 'Lentil_and_tomato_soup.jpeg'),
          MealOption(
              name: 'Hummus and veggie wrap',
              image: 'Hummus_and_veggie_wrap.jpg'),
        ],
        'Dinner': [
          MealOption(
              name: 'Chicken zucchini pasta',
              image: 'Chicken_zucchini_pasta.jpg'),
          MealOption(name: 'Eggplant bake', image: 'Eggplant_bake.jpeg'),
          MealOption(
              name: 'Grilled turkey patties',
              image: 'Grilled_turkey_patties.jpg'),
        ],
      },
      'Wednesday': {
        'Breakfast': [
          MealOption(
              name: 'Banana oat pancakes', image: 'Banana_oat_pancakes.jpg'),
          MealOption(
              name: 'Apple slices with peanut butter',
              image: 'Apple_slices_with_peanut_butter.jpg'),
          MealOption(
              name: 'Low-fat yogurt with granola',
              image: 'Low_fat_yogurt_with_granola.jpeg'),
        ],
        'Lunch': [
          MealOption(
              name: 'Salmon salad bowl', image: 'Salmon_salad_bowl.jpeg'),
          MealOption(
              name: 'Stuffed bell peppers', image: 'Stuffed_bell_peppers.jpeg'),
          MealOption(
              name: 'Brown rice and beans', image: 'Brown_rice_and_beans.webp'),
        ],
        'Dinner': [
          MealOption(
              name: 'Tofu curry with veggies',
              image: 'Tofu_curry_with_veggies.jpg'),
          MealOption(
              name: 'Grilled chicken with carrots',
              image: 'Grilled_chicken_with_carrots.jpeg'),
          MealOption(
              name: 'Sautéed greens with chickpeas',
              image: 'Sautéed_greens_with_chickpeas.jpeg'),
        ],
      },
      'Thursday': {
        'Breakfast': [
          MealOption(name: 'Smoothie with oats', image: 'm2.webp'),
          MealOption(
              name: 'Avocado toast with poached eggs',
              image: 'Avocado_toast_with_egg.jpg'),
          MealOption(
              name: 'Cottage cheese with berries',
              image: 'Cottage_cheese_with_banana.jpeg'),
        ],
        'Lunch': [
          MealOption(name: 'Quinoa salad with chickpeas', image: '13.avif'),
          MealOption(name: 'Vegetable stir fry', image: '15.webp'),
          MealOption(
              name: 'Grilled chicken salad',
              image: 'Grilled_chicken_burrito.webp'),
        ],
        'Dinner': [
          MealOption(name: 'Steamed vegetables with tofu', image: '6.webp'),
          MealOption(
              name: 'Grilled fish with avocado',
              image: 'Grilled_chicken_burrito.webp'),
          MealOption(name: 'Tomato soup with spinach', image: '9.avif'),
        ],
      },
      'Friday': {
        'Breakfast': [
          MealOption(name: 'Fruit salad with yogurt', image: '15.webp'),
          MealOption(
              name: 'Oatmeal with nuts', image: 'Oatmeal_with_berries.jpeg'),
          MealOption(name: 'Banana smoothie', image: '12.webp'),
        ],
        'Lunch': [
          MealOption(name: 'Chicken quinoa bowl', image: '16.webp'),
          MealOption(name: 'Vegan wrap', image: '17.webp'),
          MealOption(name: 'Tomato cucumber salad', image: '9.avif'),
        ],
        'Dinner': [
          MealOption(name: 'Grilled chicken with rice', image: '16.webp'),
          MealOption(name: 'Eggplant stir fry', image: 'm4.webp'),
          MealOption(name: 'Cauliflower rice stir fry', image: 'm6.webp'),
        ],
      },
    };
  }

  Map<String, Map<String, List<MealOption>>> _muscleGainMeals() {
    return {
      'Saturday': {
        'Breakfast': [
          MealOption(
              name: 'Peanut butter banana toast',
              image: 'Peanut_butter_banana_toast.jpeg'),
          MealOption(
              name: '4-egg omelet with veggies',
              image: '4_egg_omelet_with_veggies.jpeg'),
          MealOption(
              name: 'Protein shake with oats',
              image: 'Protein_shake_with_oats.png'),
        ],
        'Lunch': [
          MealOption(
              name: 'Beef steak with rice', image: 'Beef_steak_with_rice.jpeg'),
          MealOption(
              name: 'Chicken pasta with olive oil',
              image: 'Chicken_pasta_with_olive_oil.webp'),
          MealOption(
              name: 'Turkey sandwich with avocado',
              image: 'Turkey_sandwich_with_avocado.jpeg'),
        ],
        'Dinner': [
          MealOption(
              name: 'Grilled fish with quinoa',
              image: 'Grilled_fish_with_quinoa.jpeg'),
          MealOption(
              name: 'Chicken curry with rice',
              image: 'Chicken_curry_with_rice.jpeg'),
          MealOption(
              name: 'Egg fried rice with vegetables',
              image: 'Egg_fried_rice_with_vegetables.jpeg'),
        ],
      },
      'Sunday': {
        'Breakfast': [
          MealOption(
              name: 'Greek yogurt with almonds',
              image: 'Greek_yogurt_with_almonds.jpg'),
          MealOption(
              name: 'Egg sandwich with avocado',
              image: 'Egg_sandwich_with_avocado.jpg'),
          MealOption(
              name: 'Smoothie spinach banana',
              image: 'Smoothie_spinach_banana.jpeg'),
        ],
        'Lunch': [
          MealOption(
              name: 'Chicken and avocado wrap',
              image: 'Chicken_and_avocado_wrap.jpeg'),
          MealOption(
              name: 'Salmon patties with spinach',
              image: 'Salmon_patties_with_spinach.jpeg'),
          MealOption(
              name: 'Turkey sandwich with avocado',
              image: 'Turkey_sandwich_with_avocado.jpeg'),
        ],
        'Dinner': [
          MealOption(
              name: 'Grilled chicken with carrots jpeg',
              image: 'Grilled_chicken_with_carrots.jpeg'),
          MealOption(
              name: 'Beef and green bea stir fry',
              image: 'Beef_and_green_bean_stir_fry.webp'),
          MealOption(
              name: 'Tofu curry with veggies ',
              image: 'Tofu_curry_with_veggies.jpg'),
        ],
      },
      'Monday': {
        'Breakfast': [
          MealOption(
              name: 'Oatmeal with berries', image: 'Oatmeal_with_berries.jpeg'),
          MealOption(
              name: 'Cottage cheese with banana ',
              image: 'Cottage_cheese_with_banana.jpeg'),
          MealOption(
              name: 'Protein_shake_with_oats.png',
              image: 'Protein_shake_with_oats.png'),
        ],
        'Lunch': [
          MealOption(
              name: 'Chicken curry with rice ',
              image: 'Chicken_curry_with_rice.jpeg'),
          MealOption(
              name: 'Grilled chicken burrito webp',
              image: 'Grilled_chicken_burrito.webp'),
          MealOption(
              name: 'Grilled shrimp salad', image: 'Grilled_shrimp_salad.jpg'),
        ],
        'Dinner': [
          MealOption(
              name: 'Beef_steak_with_rice.jpeg',
              image: 'Beef_steak_with_rice.jpeg'),
          MealOption(
              name: 'Chicken pasta with olive oil',
              image: 'Chicken_pasta_with_olive_oil.webp'),
          MealOption(
              name: 'Salmon_patties_with_spinach.jpeg',
              image: 'Salmon_patties_with_spinach.jpeg'),
        ],
      },
      'Tuesday': {
        'Breakfast': [
          MealOption(
              name: 'Egg_sandwich_with_avocado.jpg',
              image: 'Egg_sandwich_with_avocado.jpg'),
          MealOption(
              name: 'Greek yogurt with almonds',
              image: 'Greek_yogurt_with_almonds.jpg'),
          MealOption(
              name: 'Protein_shake_with_oats.png',
              image: 'Protein_shake_with_oats.png'),
        ],
        'Lunch': [
          MealOption(
              name: 'Chicken_with_roasted_corn.jpeg',
              image: 'Chicken_with_roasted_corn.jpeg'),
          MealOption(name: 'Tuna pasta salad', image: 'Tuna_pasta_salad.jpeg'),
          MealOption(
              name: 'Grilled_fish_with_quinoa.jpeg',
              image: 'Grilled_fish_with_quinoa.jpeg'),
        ],
        'Dinner': [
          MealOption(
              name: 'Boiled_eggs_with_avocado_toast.jpeg',
              image: 'Boiled_eggs_with_avocado_toast.jpeg'),
          MealOption(
              name: 'Chicken_teriyaki_and_rice.jpeg',
              image: 'Chicken_teriyaki_and_rice.jpeg'),
          MealOption(
              name: 'Turkey_sandwich_with_avocado.jpeg',
              image: 'Turkey_sandwich_with_avocado.jpeg'),
        ],
      },
      'Wednesday': {
        'Breakfast': [
          MealOption(
              name: 'Banana_oat_pancakes.jpg',
              image: 'Banana_oat_pancakes.jpg'),
          MealOption(
              name: 'Scrambled_eggs_with_spinach.jpeg',
              image: 'Scrambled_eggs_with_spinach.jpeg'),
          MealOption(
              name: 'Cottage_cheese_with_honey.webp',
              image: 'Cottage_cheese_with_honey.webp'),
        ],
        'Lunch': [
          MealOption(
              name: 'Salmon_patties_with_spinach.jpeg',
              image: 'Salmon_patties_with_spinach.jpeg'),
          MealOption(
              name: 'Chicken_and_avocado_wrap.jpeg',
              image: 'Chicken_and_avocado_wrap.jpeg'),
          MealOption(
              name: 'Quinoa_bowl_with_black_beans.jpg',
              image: 'Quinoa_bowl_with_black_beans.jpg'),
        ],
        'Dinner': [
          MealOption(
              name: 'Grilled chicken with carrots',
              image: 'Grilled_chicken_with_carrots.jpeg'),
          MealOption(
              name: 'Chicken_pasta_with_olive_oil.webp',
              image: 'Chicken_pasta_with_olive_oil.webp'),
          MealOption(
              name: 'Grilled_chicken_burrito.webp',
              image: 'Grilled_chicken_burrito.webp'),
        ],
      },
      'Thursday': {
        'Breakfast': [
          MealOption(name: 'Smoothie with oats', image: '10.webp'),
          MealOption(name: 'Avocado toast with poached eggs', image: 'm5.webp'),
          MealOption(
              name: 'Cottage cheese with berries',
              image: 'Cottage_cheese_with_honey.webp'),
        ],
        'Lunch': [
          MealOption(
              name: 'Quinoa salad with chickpeas',
              image: 'Salmon_salad_bowl.jpeg'),
          MealOption(
              name: 'protein shake', image: 'Protein_shake_with_oats.png'),
          MealOption(
              name: 'Grilled chicken salad',
              image: 'Grilled_chicken_with_carrots.jpeg'),
        ],
        'Dinner': [
          MealOption(name: 'Steamed vegetables with tofu', image: '14.webp'),
          MealOption(
              name: 'Grilled fish with avocado',
              image: 'Grilled_fish_with_quinoa.jpeg'),
          MealOption(name: 'Protein pancakes', image: 'Protein_pancakes.jpg'),
        ],
      },
      'Friday': {
        'Breakfast': [
          MealOption(
              name: 'Apple slices with peanut butter',
              image: 'Apple_slices_with_peanut_butter.jpg'),
          MealOption(
              name: 'Oatmeal with berries ',
              image: 'Oatmeal_with_berries.jpeg'),
          MealOption(
              name: 'Banana oat pancakes', image: 'Banana_oat_pancakes.jpg'),
        ],
        'Lunch': [
          MealOption(
              name: 'Chicken and avocado wrap',
              image: 'Chicken_and_avocado_wrap.jpeg'),
          MealOption(
              name: 'Peanut butter oats', image: 'Peanut_butter_oats.jpeg'),
          MealOption(
              name: 'Grilled fish with quinoa',
              image: 'Grilled_fish_with_quinoa.jpeg'),
        ],
        'Dinner': [
          MealOption(
              name: 'Grilled chicken burrito',
              image: 'Grilled_chicken_burrito.webp'),
          MealOption(name: 'Eggplant bake', image: 'Eggplant_bake.jpeg'),
          MealOption(
              name: 'Oatmeal with berries', image: 'Oatmeal_with_berries.jpeg'),
        ],
      },
    };
  }
}
