import '../services/hive_service.dart';
import '../models/workout.dart';
import '../models/exercise_definition.dart';
import '../models/personal_record.dart';

class WorkoutRepository {
  final HiveService _hiveService = HiveService();

  List<Workout> getAllWorkouts() {
    final Map<dynamic, dynamic> rawMap = _hiveService.workoutsBox.toMap();
    final List<Workout> list = [];
    rawMap.forEach((key, val) {
      if (val is Map) {
        list.add(Workout.fromMap(val));
      }
    });
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<void> saveWorkout(Workout workout) async {
    await _hiveService.workoutsBox.put(workout.id, workout.toMap());
    await _checkAndUpdatePRs(workout);
  }

  Future<void> deleteWorkout(String workoutId) async {
    await _hiveService.workoutsBox.delete(workoutId);
  }

  // Exercise definitions library
  List<ExerciseDefinition> getAllExerciseDefinitions() {
    try {
      final Map<dynamic, dynamic> rawMap = _hiveService.exercisesBox.toMap();
      final List<ExerciseDefinition> list = [];
      rawMap.forEach((key, val) {
        if (val is Map) {
          list.add(ExerciseDefinition.fromMap(val));
        }
      });

      final defaultList = _getDefaultExercises();
      if (list.isEmpty) {
        for (final ex in defaultList) {
          _hiveService.exercisesBox.put(ex.id, ex.toMap());
        }
        return defaultList;
      }

      final existingIds = list.map((e) => e.id).toSet();
      for (final def in defaultList) {
        if (!existingIds.contains(def.id)) {
          list.add(def);
          _hiveService.exercisesBox.put(def.id, def.toMap());
        }
      }
      return list;
    } catch (_) {
      // In unit test or before Hive initialization, return complete default library
      return _getDefaultExercises();
    }
  }

  Future<void> saveExerciseDefinition(ExerciseDefinition ex) async {
    await _hiveService.exercisesBox.put(ex.id, ex.toMap());
  }

  // PRs logic
  List<PersonalRecord> getAllPRs() {
    final Map<dynamic, dynamic> rawMap = _hiveService.prsBox.toMap();
    final List<PersonalRecord> list = [];
    rawMap.forEach((key, val) {
      if (val is Map) {
        list.add(PersonalRecord.fromMap(val));
      }
    });
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<void> _checkAndUpdatePRs(Workout workout) async {
    final currentPRs = getAllPRs();
    for (final ex in workout.exercises) {
      for (final set in ex.sets) {
        if (set.weight > 0) {
          final existingPR = currentPRs.firstWhere(
            (pr) => pr.exerciseName.toLowerCase() == ex.name.toLowerCase() && pr.recordType == 'heaviest_weight',
            orElse: () => PersonalRecord(
              id: '',
              exerciseName: ex.name,
              recordType: 'heaviest_weight',
              value: 0.0,
              date: DateTime.now(),
            ),
          );

          if (set.weight > existingPR.value) {
            final newPR = PersonalRecord(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              exerciseName: ex.name,
              recordType: 'heaviest_weight',
              value: set.weight,
              secondaryValue: set.reps.toDouble(),
              date: workout.date,
              previousValue: existingPR.value,
              notes: '${set.reps} reps',
            );
            await _hiveService.prsBox.put(newPR.id, newPR.toMap());
          }
        }
      }
    }
  }

  List<ExerciseDefinition> _getDefaultExercises() {
    return [
      // CHEST
      ExerciseDefinition(id: 'bench_press', name: 'Barbell Bench Press', muscleGroup: 'Chest', equipment: 'Barbell', instructions: 'Lie on flat bench, grip barbell slightly wider than shoulder-width, lower bar to mid-chest, and press up to lockout.'),
      ExerciseDefinition(id: 'incline_dumbbell_press', name: 'Incline Dumbbell Press', muscleGroup: 'Chest', equipment: 'Dumbbell', instructions: 'Set bench to 30-45 degrees, press dumbbells upward over upper chest until arms extended.'),
      ExerciseDefinition(id: 'decline_bench_press', name: 'Decline Bench Press', muscleGroup: 'Chest', equipment: 'Barbell', instructions: 'Lie on decline bench, lower barbell smoothly to lower pectorals and drive upwards.'),
      ExerciseDefinition(id: 'dumbbell_chest_fly', name: 'Dumbbell Chest Fly', muscleGroup: 'Chest', equipment: 'Dumbbell', instructions: 'Lie on flat bench with slight elbow bend, open arms wide to stretch pecs, then squeeze together.'),
      ExerciseDefinition(id: 'cable_crossover', name: 'Cable Crossover', muscleGroup: 'Chest', equipment: 'Cable', instructions: 'Set pulleys high, bring cables forward and downwards until hands meet at chest level.'),
      ExerciseDefinition(id: 'chest_dips', name: 'Chest Dips', muscleGroup: 'Chest', equipment: 'Bodyweight', instructions: 'Lean slightly forward on parallel bars, dip down until elbows at 90 degrees, and push back up.'),
      ExerciseDefinition(id: 'push_ups', name: 'Push-ups', muscleGroup: 'Chest', equipment: 'Bodyweight', instructions: 'Keep rigid plank, lower body until chest nears floor, then push back to start.'),
      ExerciseDefinition(id: 'machine_chest_press', name: 'Machine Chest Press', muscleGroup: 'Chest', equipment: 'Machine', instructions: 'Adjust seat height to chest line, push handles forward extending elbows.'),

      // BACK
      ExerciseDefinition(id: 'deadlift', name: 'Barbell Deadlift', muscleGroup: 'Back', equipment: 'Barbell', instructions: 'Hinge at hips, keep flat back, pull barbell up close to shins and stand tall.'),
      ExerciseDefinition(id: 'pull_ups', name: 'Pull-ups', muscleGroup: 'Back', equipment: 'Bodyweight', instructions: 'Grip pull-up bar overhand, pull body up until chin clears the bar, lower with control.'),
      ExerciseDefinition(id: 'lat_pulldown', name: 'Lat Pulldown', muscleGroup: 'Back', equipment: 'Cable', instructions: 'Grip wide bar, pull down towards upper chest while retracting shoulder blades.'),
      ExerciseDefinition(id: 'bent_over_row', name: 'Barbell Bent-Over Row', muscleGroup: 'Back', equipment: 'Barbell', instructions: 'Hinge forward at 45 degrees, row barbell toward lower ribcage, squeezing back.'),
      ExerciseDefinition(id: 'seated_cable_row', name: 'Seated Cable Row', muscleGroup: 'Back', equipment: 'Cable', instructions: 'Sit upright on bench, pull handle toward abdomen while keeping torso steady.'),
      ExerciseDefinition(id: 'one_arm_db_row', name: 'One-Arm Dumbbell Row', muscleGroup: 'Back', equipment: 'Dumbbell', instructions: 'Support one knee and hand on flat bench, row dumbbell vertically to hip.'),
      ExerciseDefinition(id: 't_bar_row', name: 'T-Bar Row', muscleGroup: 'Back', equipment: 'Machine', instructions: 'Straddle bar, keep chest braced, pull weight toward upper abdomen.'),

      // SHOULDERS
      ExerciseDefinition(id: 'overhead_press', name: 'Overhead Barbell Press', muscleGroup: 'Shoulders', equipment: 'Barbell', instructions: 'From collarbone height, press bar directly overhead to lockout with core tight.'),
      ExerciseDefinition(id: 'dumbbell_shoulder_press', name: 'Dumbbell Shoulder Press', muscleGroup: 'Shoulders', equipment: 'Dumbbell', instructions: 'Sit on upright bench, press dumbbells overhead until fully extended.'),
      ExerciseDefinition(id: 'lateral_raise', name: 'Dumbbell Lateral Raise', muscleGroup: 'Shoulders', equipment: 'Dumbbell', instructions: 'Raise dumbbells laterally to shoulder height with slight elbow bend.'),
      ExerciseDefinition(id: 'cable_lateral_raise', name: 'Cable Lateral Raise', muscleGroup: 'Shoulders', equipment: 'Cable', instructions: 'Grip low cable handle across body, raise arm sideways to parallel with floor.'),
      ExerciseDefinition(id: 'front_raise', name: 'Front Dumbbell Raise', muscleGroup: 'Shoulders', equipment: 'Dumbbell', instructions: 'Raise dumbbells in front of body up to shoulder height, lower slowly.'),
      ExerciseDefinition(id: 'face_pull', name: 'Face Pull', muscleGroup: 'Shoulders', equipment: 'Cable', instructions: 'Attach rope at eye level, pull handles toward face while externally rotating shoulders.'),
      ExerciseDefinition(id: 'arnold_press', name: 'Arnold Press', muscleGroup: 'Shoulders', equipment: 'Dumbbell', instructions: 'Start palms facing in, rotate outward as you press overhead.'),

      // BICEPS
      ExerciseDefinition(id: 'bicep_curl', name: 'Dumbbell Bicep Curl', muscleGroup: 'Biceps', equipment: 'Dumbbell', instructions: 'Hold dumbbells at sides, curl weights toward shoulders while supinating wrists.'),
      ExerciseDefinition(id: 'barbell_curl', name: 'Barbell Curl', muscleGroup: 'Biceps', equipment: 'Barbell', instructions: 'Shoulder-width underhand grip on barbell, curl bar up keeping elbows stationary.'),
      ExerciseDefinition(id: 'hammer_curl', name: 'Dumbbell Hammer Curl', muscleGroup: 'Biceps', equipment: 'Dumbbell', instructions: 'Neutral grip (palms facing each other), curl dumbbells up to contract brachialis.'),
      ExerciseDefinition(id: 'preacher_curl', name: 'Preacher Curl', muscleGroup: 'Biceps', equipment: 'Barbell', instructions: 'Rest arms on preacher pad, curl EZ-bar up from full stretch to peak contraction.'),
      ExerciseDefinition(id: 'incline_db_curl', name: 'Incline Dumbbell Curl', muscleGroup: 'Biceps', equipment: 'Dumbbell', instructions: 'Lie back on 45-degree incline bench, curl dumbbells from deep stretch.'),

      // TRICEPS
      ExerciseDefinition(id: 'tricep_rope_pushdown', name: 'Tricep Rope Pushdown', muscleGroup: 'Triceps', equipment: 'Cable', instructions: 'Extend rope attachment down, flare rope outward at bottom contraction.'),
      ExerciseDefinition(id: 'skull_crushers', name: 'Lying Triceps Extension (Skull Crushers)', muscleGroup: 'Triceps', equipment: 'Barbell', instructions: 'Lie on flat bench, bend elbows lowering EZ-bar toward forehead, press back up.'),
      ExerciseDefinition(id: 'close_grip_bench', name: 'Close-Grip Bench Press', muscleGroup: 'Triceps', equipment: 'Barbell', instructions: 'Grip barbell with hands 8-10 inches apart, lower bar to sternum and press.'),
      ExerciseDefinition(id: 'overhead_tricep_ext', name: 'Overhead Dumbbell Extension', muscleGroup: 'Triceps', equipment: 'Dumbbell', instructions: 'Hold dumbbell overhead with both hands, lower behind head, press upward.'),
      ExerciseDefinition(id: 'tricep_dips', name: 'Triceps Dips', muscleGroup: 'Triceps', equipment: 'Bodyweight', instructions: 'Keep body upright on dip bars, lower down using triceps and press back up.'),

      // FOREARMS
      ExerciseDefinition(id: 'barbell_wrist_curl', name: 'Barbell Wrist Curl', muscleGroup: 'Forearms', equipment: 'Barbell', instructions: 'Rest forearms on bench or knees with palms up, curl wrists upward.'),
      ExerciseDefinition(id: 'reverse_wrist_curl', name: 'Reverse Wrist Curl', muscleGroup: 'Forearms', equipment: 'Barbell', instructions: 'Rest forearms on bench with palms down, extend wrists upward against weight.'),
      ExerciseDefinition(id: 'farmers_walk', name: 'Farmer\'s Walk', muscleGroup: 'Forearms', equipment: 'Dumbbell', instructions: 'Hold heavy dumbbells at your sides, walk with upright posture and strong grip.'),
      ExerciseDefinition(id: 'dead_hang', name: 'Dead Hang', muscleGroup: 'Forearms', equipment: 'Bodyweight', instructions: 'Hang from pull-up bar with overhand grip for target duration.'),

      // ABS & CORE
      ExerciseDefinition(id: 'hanging_leg_raise', name: 'Hanging Leg Raise', muscleGroup: 'Abs', equipment: 'Bodyweight', instructions: 'Hang from bar, raise legs up until parallel with floor or touch bar.'),
      ExerciseDefinition(id: 'planks', name: 'Plank Hold', muscleGroup: 'Abs', equipment: 'Bodyweight', instructions: 'Hold prone bodyweight position on forearms and toes with core engaged.'),
      ExerciseDefinition(id: 'cable_woodchopper', name: 'Cable Woodchopper', muscleGroup: 'Abs', equipment: 'Cable', instructions: 'Rotate torso diagonally downwards across body against cable resistance.'),
      ExerciseDefinition(id: 'ab_wheel_rollout', name: 'Ab Wheel Rollout', muscleGroup: 'Abs', equipment: 'Other', instructions: 'Kneel and roll ab wheel forward until torso extended, contract abs to return.'),
      ExerciseDefinition(id: 'crunches', name: 'Floor Crunches', muscleGroup: 'Abs', equipment: 'Bodyweight', instructions: 'Lie on back with knees bent, flex spine raising shoulders off ground.'),
      ExerciseDefinition(id: 'russian_twists', name: 'Russian Twists', muscleGroup: 'Abs', equipment: 'Bodyweight', instructions: 'Sit on floor with legs elevated, twist torso from side to side.'),

      // QUADS
      ExerciseDefinition(id: 'barbell_squat', name: 'Barbell Back Squat', muscleGroup: 'Quads', equipment: 'Barbell', instructions: 'Bar on upper traps, squat down until thighs reach parallel, push through heels.'),
      ExerciseDefinition(id: 'front_squat', name: 'Front Squat', muscleGroup: 'Quads', equipment: 'Barbell', instructions: 'Rack bar across front shoulders, squat deep keeping upright torso.'),
      ExerciseDefinition(id: 'leg_press', name: 'Leg Press', muscleGroup: 'Quads', equipment: 'Machine', instructions: 'Feet shoulder-width on platform, lower sled toward chest, press back up.'),
      ExerciseDefinition(id: 'leg_extensions', name: 'Leg Extensions', muscleGroup: 'Quads', equipment: 'Machine', instructions: 'Sit in machine, extend legs forward until knees straight, pause at top.'),
      ExerciseDefinition(id: 'bulgarian_split_squat', name: 'Bulgarian Split Squat', muscleGroup: 'Quads', equipment: 'Dumbbell', instructions: 'Elevate rear foot on bench, lunge down deeply on front leg.'),
      ExerciseDefinition(id: 'walking_lunges', name: 'Walking Lunges', muscleGroup: 'Quads', equipment: 'Dumbbell', instructions: 'Step forward into lunge, lowering back knee near floor, alternate legs.'),

      // HAMSTRINGS
      ExerciseDefinition(id: 'romanian_deadlift', name: 'Romanian Deadlift (RDL)', muscleGroup: 'Hamstrings', equipment: 'Barbell', instructions: 'Keep slight knee bend, push hips backward lowering barbell past knees to stretch hamstrings.'),
      ExerciseDefinition(id: 'lying_leg_curl', name: 'Lying Leg Curl', muscleGroup: 'Hamstrings', equipment: 'Machine', instructions: 'Lie face down, curl roller pad toward glutes, squeeze hamstrings.'),
      ExerciseDefinition(id: 'seated_leg_curl', name: 'Seated Leg Curl', muscleGroup: 'Hamstrings', equipment: 'Machine', instructions: 'Sit with thighs secured, bend knees curling pad underneath.'),
      ExerciseDefinition(id: 'nordic_curl', name: 'Nordic Hamstring Curl', muscleGroup: 'Hamstrings', equipment: 'Bodyweight', instructions: 'Anchor ankles, lower torso forward slowly resisting gravity with hamstrings.'),

      // GLUTES
      ExerciseDefinition(id: 'hip_thrust', name: 'Barbell Hip Thrust', muscleGroup: 'Glutes', equipment: 'Barbell', instructions: 'Upper back against bench, barbell across hips, drive hips up to full lockout.'),
      ExerciseDefinition(id: 'cable_glute_kickback', name: 'Cable Glute Kickback', muscleGroup: 'Glutes', equipment: 'Cable', instructions: 'Ankle strap attached to low cable, kick leg backward squeezing glute.'),
      ExerciseDefinition(id: 'hip_abduction', name: 'Hip Abduction Machine', muscleGroup: 'Glutes', equipment: 'Machine', instructions: 'Sit upright, press pads outward spreading knees against resistance.'),
      ExerciseDefinition(id: 'glute_bridge', name: 'Dumbbell Glute Bridge', muscleGroup: 'Glutes', equipment: 'Dumbbell', instructions: 'Lie on floor with knees bent, weight on hips, drive hips ceiling-ward.'),

      // CALVES
      ExerciseDefinition(id: 'standing_calf_raise', name: 'Standing Calf Raise', muscleGroup: 'Calves', equipment: 'Machine', instructions: 'Balls of feet on block, lower heels into deep stretch, push up onto toes.'),
      ExerciseDefinition(id: 'seated_calf_raise', name: 'Seated Calf Raise', muscleGroup: 'Calves', equipment: 'Machine', instructions: 'Knee pads secured over lower thighs, elevate heels fully contract soleus.'),
      ExerciseDefinition(id: 'leg_press_calf_raise', name: 'Leg Press Calf Raise', muscleGroup: 'Calves', equipment: 'Machine', instructions: 'Balls of feet on edge of leg press platform, flex and extend ankles.'),

      // CARDIO
      ExerciseDefinition(id: 'treadmill_running', name: 'Treadmill Running', muscleGroup: 'Cardio', equipment: 'Machine', instructions: 'Set speed and incline, maintain steady aerobic or threshold running cadence.'),
      ExerciseDefinition(id: 'rowing_machine', name: 'Rowing Machine', muscleGroup: 'Cardio', equipment: 'Machine', instructions: 'Drive with legs, lean back slightly, pull handle to lower ribcage.'),
      ExerciseDefinition(id: 'stationary_bike', name: 'Stationary Cycling', muscleGroup: 'Cardio', equipment: 'Machine', instructions: 'Maintain consistent RPM cadence at target wattage or resistance level.'),
      ExerciseDefinition(id: 'jump_rope', name: 'Jump Rope', muscleGroup: 'Cardio', equipment: 'Bodyweight', instructions: 'Jump with light bounces on balls of feet, turning rope smoothly.'),
      ExerciseDefinition(id: 'stairmaster', name: 'Stairmaster Climbing', muscleGroup: 'Cardio', equipment: 'Machine', instructions: 'Continuous step cadence without resting body weight on handrails.'),
      ExerciseDefinition(id: 'sprint_hiit', name: 'Sprint Intervals - HIIT', muscleGroup: 'Cardio', equipment: 'Bodyweight', instructions: 'Alternate 30-second all-out sprint bursts with active recovery periods.'),

      // MOBILITY
      ExerciseDefinition(id: 'cat_cow_stretch', name: 'Cat-Cow Spinal Stretch', muscleGroup: 'Mobility', equipment: 'Bodyweight', instructions: 'On hands and knees, alternate between arching and rounding spine with deep breath.'),
      ExerciseDefinition(id: 'foam_rolling', name: 'Full-Body Foam Rolling', muscleGroup: 'Mobility', equipment: 'Other', instructions: 'Slowly roll major muscle groups to release fascial tension and knots.'),
      ExerciseDefinition(id: 'hip_flexor_stretch', name: 'Kneeling Hip Flexor Stretch', muscleGroup: 'Mobility', equipment: 'Bodyweight', instructions: 'Lunge kneeling on rear knee, squeeze glute pushing pelvis gently forward.'),
      ExerciseDefinition(id: 'worlds_greatest_stretch', name: 'World\'s Greatest Stretch', muscleGroup: 'Mobility', equipment: 'Bodyweight', instructions: 'Deep lunge with elbow to instep followed by thoracic torso rotation upward.'),
      ExerciseDefinition(id: 'shoulder_dislocates', name: 'Shoulder Dislocates', muscleGroup: 'Mobility', equipment: 'Bands', instructions: 'Hold band or broomstick with wide grip, move smoothly over head to back and return.'),
    ];
  }
}
