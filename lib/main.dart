import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: DigitalPetApp(),
  ));
}

class DigitalPetApp extends StatefulWidget {
  const DigitalPetApp({super.key});

  @override
  State<DigitalPetApp> createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  String petName = "Your Pet";

  int happinessLevel = 50;
  int hungerLevel = 50;
  int energyLevel = 80;

  final TextEditingController _nameController = TextEditingController();

  // THREE TIMERS SET UP 
  Timer? _hungerTimer;
  Timer? _winTimer;
  DateTime? _happinessStartTime;

  String selectedActivity = "Run";


  //SET UP FOR THE INIT STATE AND DISPOSE METHODS TO MANAGE THE TIMERS AND CONTROLLER
  @override
  void initState() {
    super.initState();

    _hungerTimer =
        Timer.periodic(const Duration(seconds: 30), (_) {
      _autoIncreaseHunger();
    });
  }

  @override
  void dispose() {
    _hungerTimer?.cancel();
    _winTimer?.cancel();
    _nameController.dispose();
    super.dispose();
  }


  //HEPER METHODS (VIEWS)
  int _clamp(int value) => value.clamp(0, 100);
//COLOR MOOD FILTER FOR THE PET IMAGE AND LOG
  Color _moodColor() {
    if (happinessLevel > 70) return Colors.green;
    if (happinessLevel >= 30) return Colors.yellow;
    return Colors.red;
  }
  String _moodText() {
    if (happinessLevel > 70) return "Happy 😄";
    if (happinessLevel >= 30) return "Neutral 😐";
    return "Unhappy 😢";
  }

  // UI BUTTON 
  ButtonStyle _buttonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: Colors.black,
      elevation: 4,
      shadowColor: const Color(0x3300C2A8),
      padding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Colors.black12),
      ),
    );
  }

  // DIALOG BOX ELEMENT
  void _showDialogBox(String title, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(title,
            style: const TextStyle(color: Colors.black)),
        content: Text(message,
            style: const TextStyle(color: Colors.black)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK",
                style: TextStyle(color: Colors.black)),
          )
        ],
      ),
    );
  }

  // LOGIC CONTROLLERS FOR THE PROGRAM
  void _autoIncreaseHunger() {
    setState(() {
      hungerLevel = _clamp(hungerLevel + 5);

      if (hungerLevel >= 100) {
        happinessLevel = _clamp(happinessLevel - 20);
      }

      _checkLoss();
      _checkWin();
    });
  }

  void _playWithPet() {
    setState(() {
      happinessLevel = _clamp(happinessLevel + 10);
      hungerLevel = _clamp(hungerLevel + 5);
      energyLevel = _clamp(energyLevel - 10);

      _checkLoss();
      _checkWin();
    });
  }

  void _feedPet() {
    setState(() {
      hungerLevel = _clamp(hungerLevel - 10);

      if (hungerLevel < 30) {
        happinessLevel = _clamp(happinessLevel - 10);
      } else {
        happinessLevel = _clamp(happinessLevel + 10);
      }

      _checkLoss();
      _checkWin();
    });
  }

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

      _checkLoss();
      _checkWin();
    });
  }

  void _checkLoss() {
    if (hungerLevel >= 100 && happinessLevel <= 10) {
      _showDialogBox(
          "Game Over",
          "You make your pet sad and hungry booooooo.");
    }
  }

  void _checkWin() {
    if (happinessLevel > 80) {
      _happinessStartTime ??= DateTime.now();

      _winTimer ??=
          Timer.periodic(const Duration(seconds: 1), (_) {
        if (_happinessStartTime == null) return;

        final duration =
            DateTime.now().difference(_happinessStartTime!);

        if (duration.inMinutes >= 3) {
          _showDialogBox(
              "You Win 🎉",
              "Your pet stayed happy for 3 minutes!");
          _winTimer?.cancel();
          _winTimer = null;
        }
      });
    } else {
      _happinessStartTime = null;
      _winTimer?.cancel();
      _winTimer = null;
    }
  }

  void _setPetName() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    setState(() {
      petName = name;
    });

    _nameController.clear();
  }

  
// UL BUILD METHOD (VIEWS)
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Digital Pet",
          style: TextStyle(color: Colors.black),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            // SET PET NAME (FEATURE 1)
            TextField(
              controller: _nameController,
              style:
                  const TextStyle(color: Colors.black),
              decoration: const InputDecoration(
                labelText: "Enter Pet Name",
                labelStyle:
                    TextStyle(color: Colors.black),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),

            ElevatedButton(
              style: _buttonStyle(),
              onPressed: _setPetName,
              child: const Text("Set Name"),
            ),

            const SizedBox(height: 25),

            Text(
              "Name: $petName",
              style: const TextStyle(
                  fontSize: 20,
                  color: Colors.black),
            ),

            const SizedBox(height: 15),

            // COLOR FILTERED MOOD LOG (FEATURE 2)
            Container(
              padding:
                  const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: _moodColor().withOpacity(0.2),
                borderRadius:
                    BorderRadius.circular(25),
              ),
              child: Text(
                _moodText(),
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 15),
            ColorFiltered(
              colorFilter: ColorFilter.mode(
                  _moodColor(),
                  BlendMode.modulate),
              child: Image.asset(
                "assets/pet_image.png",
                height: 200,
              ),
            ),

            // PROCCESS LOGIC FOR THE HAPPINESS, HUNGER, AND ENERGY LEVELS (FEATURE 2)
            const SizedBox(height: 20),
            Text("Happiness: $happinessLevel",
                style: const TextStyle(
                    color: Colors.black)),
            Text("Hunger: $hungerLevel",
                style: const TextStyle(
                    color: Colors.black)),


            // BUTTONS AND DROPDOWN BUTTON FOR THE ACTIVITIES (FEATURE 3)
            const SizedBox(height: 20),
            DropdownButton<String>(
              value: selectedActivity,
              dropdownColor: Colors.white,
              style:
                  const TextStyle(color: Colors.black),
              items: const [
                DropdownMenuItem(
                    value: "Run",
                    child: Text("Run")),
                DropdownMenuItem(
                    value: "Sleep",
                    child: Text("Sleep")),
                DropdownMenuItem(
                    value: "Train",
                    child: Text("Train")),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() =>
                    selectedActivity = value);
              },
            ),

            const SizedBox(height: 20),

            // ROW ALIGNED BUTTONS FOR THE INTERACTIONS (FEATURE 3)
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  style: _buttonStyle(),
                  onPressed: _playWithPet,
                  child: const Text("Play"),
                ),
                ElevatedButton(
                  style: _buttonStyle(),
                  onPressed: _doActivity,
                  child:
                      const Text("Do Activity"),
                ),
                ElevatedButton(
                  style: _buttonStyle(),
                  onPressed: _feedPet,
                  child: const Text("Feed"),
                ),
              ],
            ),

            // ENERGY LEVEL PROGRESS BAR (FEATURE 5)
            const SizedBox(height: 40),
            const Text("Energy Level",
                style: TextStyle(
                    fontSize: 16,
                    fontWeight:
                        FontWeight.bold,
                    color: Colors.black)),

            const SizedBox(height: 10),

            // A BIT CUSTOMIZE COLOR FOR THE BAR WITH NEON AESTHETIC (FEATURE 5)
            Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: const Color(
                            0x6600C2A8)
                        .withOpacity(0.6),
                    blurRadius: 15,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius:
                    BorderRadius.circular(20),
                child:
                    LinearProgressIndicator(
                  value: energyLevel / 100,
                  minHeight: 16,
                  backgroundColor:
                      Colors.grey.shade200,
                  valueColor:
                      const AlwaysStoppedAnimation<
                          Color>(
                    Color(0xFF00C2A8),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 5),
            Text("$energyLevel / 100",
                style: const TextStyle(
                    color: Colors.black)),

          ],
        ),
      ),
    );
  }
}
