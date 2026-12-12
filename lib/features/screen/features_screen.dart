import 'package:flutter/material.dart';
import 'rowing/presentation/screen/rowing_machine_screen.dart';
import 'smith/presentation/screen/smith_screen.dart';
import 'treadmill/presentation/screen/treadmill_screen.dart';
import 'yoga/presentation/screen/yoga_screen.dart';
import 'cable/presentation/screen/cable_screen.dart';
import 'dumbbell/presentation/screen/dumbbells_screen.dart';
import 'kettlebells/presentation/screen/kettlebells_screen.dart';

class Equipment {
  final String name;
  final String category;
  final String description;
  final String imageUrl;

  Equipment({
    required this.name,
    required this.category,
    required this.description,
    required this.imageUrl,
  });
}

class FeaturesScreen extends StatefulWidget {
  const FeaturesScreen({super.key});

  @override
  State<FeaturesScreen> createState() => _FeaturesScreenState();
}

class _FeaturesScreenState extends State<FeaturesScreen> {

  final Color bgColor = const Color(0xFF121215);
  final Color cardColor = const Color(0xFF1E1E24);
  final Color primaryGreen = const Color(0xFF86CC55);

  late final List<Equipment> instruments = [
    Equipment(
      name: "Treadmill",
      category: "Cardio",
      description: "A motorized running belt used for walking, jogging, or high-intensity sprints. It builds incredible cardiovascular endurance, burns calories extremely fast, and is perfect for pre-workout warm-ups.",
      imageUrl: "assets/treadmil.jpg",
    ),
    Equipment(
      name: "Dumbbells",
      category: "Free Weights",
      description: "Handheld weights used for isolation and compound exercises. Grab a pair to perform bicep curls, shoulder presses, and lunges to build functional upper and lower body muscle mass.",
      imageUrl: "assets/dumbble.jpeg",
    ),
    Equipment(
      name: "Smith Machine",
      category: "Powerlifting",
      description: "A guided barbell fixed within steel rails. Excellent for safely performing heavy barbell squats, bench presses, and lunges without needing a spotter. Highly effective for isolating the glutes and quads.",
      imageUrl: "assets/smith.webp",
    ),
    Equipment(
      name: "Yoga Mat",
      category: "Flexibility",
      description: "A dedicated cushioned space for bodyweight and stretching exercises. Essential for practicing Yoga poses, doing Pilates routines, improving joint mobility, and enhancing mental mindfulness.",
      imageUrl: "assets/yoga.webp",
    ),
    Equipment(
      name: "Cable Station",
      category: "Isolation",
      description: "An adjustable dual-pulley system providing constant weight tension from all angles. Perfect for chest flies, lat pulldowns, and tricep pushdowns to sculpt and tone specific upper-body muscle groups.",
      imageUrl: "assets/cable.jpeg",
    ),
    Equipment(
      name: "Kettlebells",
      category: "Dynamic Strength",
      description: "Cast-iron weights with a handle used for explosive, full-body movements. Perfect for performing kettlebell swings and goblet squats to build immense core stability and hip power.",
      imageUrl: "assets/kettl.jpeg",
    ),
    Equipment(
      name: "Rowing Machine",
      category: "Full Body Cardio",
      description: "A machine simulating water rowing for an incredible full-body workout. It maximizes calorie burn by pulling with your back and pushing with your legs, with zero impact on your knees.",
      imageUrl: "assets/rowing.jpeg",
    ),
  ];

  void _navigateToDetail(Equipment item) {
    Widget screen;
    switch (item.name) {
      case "Treadmill":
        screen = TreadmillScreen(item: item);
        break;
      case "Dumbbells":
        screen = DumbbellsScreen(item: item);
        break;
      case "Smith Machine":
        screen = SmithScreen(item: item);
        break;
      case "Yoga Mat":
        screen = YogaMatScreen(item: item);
        break;
      case "Cable Station":
        screen = CableScreen(item: item);
        break;
      case "Kettlebells":
        screen = KettlebellsScreen(item: item);
        break;
      case "Rowing Machine":
        screen = RowingMachineScreen(item: item);
        break;
      default:
        return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 30),
              _buildEquipmentList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Gym Instruments",
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Explore the equipment waiting for you",
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildEquipmentList() {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: instruments.length,
      itemBuilder: (context, index) {
        return _buildEquipmentCard(instruments[index]);
      },
    );
  }

  Widget _buildEquipmentCard(Equipment item) {
    return GestureDetector(
        onTap: () => _navigateToDetail(item),
        child:Container(
      margin: const EdgeInsets.only(bottom: 20),
      height: 260,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
        image: DecorationImage(
          image: AssetImage(item.imageUrl),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: [
              Colors.black.withValues(alpha: 0.95),
              Colors.black.withValues(alpha: 0.5),
              Colors.transparent,
            ],
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: primaryGreen.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: primaryGreen.withValues(alpha: 0.5)),
              ),
              child: Text(
                item.category,
                style: TextStyle(
                  color: primaryGreen, 
                  fontSize: 12, 
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              item.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              item.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
        )
    );
  }
}

