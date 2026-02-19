import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(home: DigitalPetApp()));
}

class DigitalPetApp extends StatefulWidget {
  const DigitalPetApp({super.key});

  @override
  State<DigitalPetApp> createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  String petName = "Your Pet";

  int happinessLevel = 50; // 0..100
  int hungerLevel = 50;    // 0..100
  int energyLevel = 80;    // 0..100  (Part 2)

  final TextEditingController _nameCtrl = TextEditingController();

  Timer? _hungerTimer;
  Timer? _winTimer;

  DateTime? _happinessOver80Start;

  String selectedActivity = "Run"; // Part 2 activity dropdown

  @override
  void initState() {
    super.initState();

    // Auto-increasing hunger every 30 seconds (Part 1)
    _hungerTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _autoIncreaseHunger();
    });
  }

  @override
  void dispose() {
    _hungerTimer?.cancel();
    _winTimer?.cancel();
    _nameCtrl.dispose();
    super.dispose();
  }

  // ---------- Helper methods ----------
  int _clamp(int v) => v.clamp(0, 100);

  Color _moodColor(int happiness) {
    if (happiness > 70) return Colors.green;
    if (happiness >= 30) return Colors.yellow;
    return Colors.red;
  }

  String _moodText(int happiness) {
    if (happiness > 70) return "Happy 😄";
    if (happiness >= 30) return "Neutral 😐";
    return "Unhappy 😢";
  }

  void _showPopup(String title, String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  // ---------- Game logic ----------
  void _checkLoss() {
    if (hungerLevel >= 100 && happinessLevel <= 10) {
      _showPopup("Game Over", "Hunger hit 100 and happiness dropped to 10.");
    }
  }

  void _startOrStopWinCheck() {
    // Win: Happiness > 80 for 3 minutes
    if (happinessLevel > 80) {
      _happinessOver80Start ??= DateTime.now();

      _winTimer ??= Timer.periodic(const Duration(seconds: 1), (_) {
        final start = _happinessOver80Start;
        if (start == null) return;

        final elapsed = DateTime.now().difference(start);
        if (elapsed.inMinutes >= 3) {
          _showPopup("You Win! 🎉", "Your pet stayed very happy for 3 minutes!");
          _winTimer?.cancel();
          _winTimer = null;
        }
      });
    } else {
      _happinessOver80Start = null;
      _winTimer?.cancel();
      _winTimer = null;
    }
  }

  void _autoIncreaseHunger() {
    setState(() {
      hungerLevel = _clamp(hungerLevel + 5);

      if (hungerLevel >= 100) {
        happinessLevel = _clamp(happinessLevel - 20);
      }

      _checkLoss();
      _startOrStopWinCheck();
    });
  }

  void _playWithPet() {
    setState(() {
      // Playing increases happiness but costs energy and raises hunger
      happinessLevel = _clamp(happinessLevel + 10);
      hungerLevel = _clamp(hungerLevel + 5);
      energyLevel = _clamp(energyLevel - 10);

      // If hunger is too low, happiness drops (from the starter logic idea)
      if (hungerLevel < 30) happinessLevel = _clamp(happinessLevel - 20);

      _checkLoss();
      _startOrStopWinCheck();
    });
  }

  void _feedPet() {
    setState(() {
      hungerLevel = _clamp(hungerLevel - 10);

      // If hunger low, happiness drops; else increases
      if (hungerLevel < 30) {
        happinessLevel = _clamp(happinessLevel - 20);
      } else {
        happinessLevel = _clamp(happinessLevel + 10);
      }

      _checkLoss();
      _startOrStopWinCheck();
    });
  }

  // Part 2: Activity selection affects happiness/energy/hunger
  void _doActivity() {
    setState(() {
      switch (selectedActivity) {
        case "Run":
          happinessLevel = _clamp(happinessLevel + 8);
          energyLevel = _clamp(energyLevel - 15);
          hungerLevel = _clamp(hungerLevel + 10);
          break;
        case "Sleep":
          energyLevel = _clamp(energyLevel + 20);
          hungerLevel = _clamp(hungerLevel + 5);
          break;
        case "Train":
          happinessLevel = _clamp(happinessLevel + 5);
          energyLevel = _clamp(energyLevel - 10);
          hungerLevel = _clamp(hungerLevel + 8);
          break;
      }

      if (hungerLevel >= 100) happinessLevel = _clamp(happinessLevel - 20);

      _checkLoss();
      _startOrStopWinCheck();
    });
  }

  void _setName() {
    final newName = _nameCtrl.text.trim();
    if (newName.isEmpty) return;
    setState(() => petName = newName);
    _nameCtrl.clear();
  }

  void _resetGame() {
    setState(() {
      petName = "Your Pet";
      happinessLevel = 50;
      hungerLevel = 50;
      energyLevel = 80;
      selectedActivity = "Run";
      _happinessOver80Start = null;
    });
    _winTimer?.cancel();
    _winTimer = null;
  }

  @override
  Widget build(BuildContext context) {
    final mood = _moodText(happinessLevel);
    final moodColor = _moodColor(happinessLevel);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Digital Pet"),
        actions: [
          IconButton(
            onPressed: _resetGame,
            icon: const Icon(Icons.refresh),
            tooltip: "Reset",
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Column(
            children: [
              // Name customization (Part 1)
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: "Enter pet name",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _setName,
                child: const Text("Set Name"),
              ),

              const SizedBox(height: 18),
              Text("Name: $petName", style: const TextStyle(fontSize: 20)),
              const SizedBox(height: 8),

              // Mood indicator (Part 1)
              Text("Mood: $mood", style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 12),

              // Pet image with ColorFiltered (Part 1)
              ColorFiltered(
                colorFilter: ColorFilter.mode(moodColor, BlendMode.modulate),
                child: Image.asset(
                  "assets/pet_image.png",
                  height: 180,
                ),
              ),

              const SizedBox(height: 18),
              Text("Happiness: $happinessLevel", style: const TextStyle(fontSize: 18)),
              Text("Hunger: $hungerLevel", style: const TextStyle(fontSize: 18)),

              const SizedBox(height: 12),

              // Energy bar (Part 2)
              Row(
                children: [
                  const Text("Energy:", style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: LinearProgressIndicator(value: energyLevel / 100),
                  ),
                  const SizedBox(width: 10),
                  Text("$energyLevel"),
                ],
              ),

              const SizedBox(height: 18),

              // Buttons
              ElevatedButton(
                onPressed: _playWithPet,
                child: const Text("Play with Your Pet"),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _feedPet,
                child: const Text("Feed Your Pet"),
              ),

              const SizedBox(height: 20),

              // Activity selection (Part 2)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Activity: "),
                  const SizedBox(width: 10),
                  DropdownButton<String>(
                    value: selectedActivity,
                    items: const [
                      DropdownMenuItem(value: "Run", child: Text("Run")),
                      DropdownMenuItem(value: "Sleep", child: Text("Sleep")),
                      DropdownMenuItem(value: "Train", child: Text("Train")),
                    ],
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() => selectedActivity = v);
                    },
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: _doActivity,
                child: const Text("Do Activity"),
              ),

              const SizedBox(height: 10),
              Text(
                "Win: Happiness > 80 for 3 minutes\nLoss: Hunger = 100 AND Happiness <= 10",
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
