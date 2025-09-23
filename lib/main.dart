import 'package:flutter/material.dart';
import 'dart:async'; // Importing dart:async for Timer functionality

void main() {
  runApp(MaterialApp(
    home: DigitalPetApp(),
  ));
}

class DigitalPetApp extends StatefulWidget {
  @override
  _DigitalPetAppState createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  String petName = "Your Pet";
  int happinessLevel = 50;
  int hungerLevel = 50;
  double _energyLevel = 1.0;
  Timer? _hungerTimer; // Timer to increase hunger over time
  Timer? _winTimer; // Timer to check win condition
  int _winDuration = 0; // Duration the pet has been happy

  void _playWithPet() {
    setState(() {
      happinessLevel += 10;
      _updateHunger();
      _energyLevel -= 0.1;
      if (_energyLevel < 0) _energyLevel = 0;
    });
  }

  void _feedPet() {
    setState(() {
      hungerLevel -= 10;
      _updateHappiness();
      _energyLevel += 0.1;
      if (_energyLevel > 1.0) _energyLevel = 1.0;
    });
  }

  void _updateHappiness() {
    if (hungerLevel < 30) {
      happinessLevel -= 20;
    } else {
      happinessLevel += 10;
    }
  }

  void _updateHunger() {
    setState(() {
      hungerLevel += 5;
      if (hungerLevel > 100) {
        hungerLevel = 100;
        happinessLevel -= 20;
      }
    });
  }

  String _getMoodLevel() {
    if (happinessLevel > 70) {
      return "Happy:)";
    } else if (happinessLevel > 30) {
      return "Neutral . _ .";
    } else {
      return "Pissed >:(";
    }
  }

  //function that checks happiness level and returns mood color (red, yellow, green)
  //use set state to update the color of the pet dynamically in the UI, making the pet’s visual state clear to the user.
  Color _getMoodColor() {
    if (happinessLevel > 70) {
      return Colors.green;
    } else if (happinessLevel > 30) {
      return Colors.yellow;
    } else {
      return Colors.red;
    }
  }

  
// Add a timer to increase hunger level every 30 seconds
  @override
void initState() {
  super.initState();
  _startHungerTimer();
  _checkWinConditionPeriodically();
}
// Function to start the hunger timer
void _startHungerTimer() {
  _hungerTimer = Timer.periodic(Duration(seconds: 30), (timer) {
    setState(() {
      hungerLevel += 5;
      if (hungerLevel > 100) hungerLevel = 100;
      _checkLossCondition();
    });
  });
}

// Function to check win condition periodically
void _checkWinConditionPeriodically() { 
  _winTimer = Timer.periodic(Duration(seconds: 10), (timer) {
    if (happinessLevel > 80) {
      _winDuration += 10;
      if (_winDuration >= 180) {
        timer.cancel();
        _showDialog('You Win!', 'You kept your pet happy for 3 minutes!');
      }
    } else {
      _winDuration = 0;
    }
  });
}
// Function to check loss condition
void _checkLossCondition() {
  if (hungerLevel >= 100 && happinessLevel <= 10) {
    _hungerTimer?.cancel();
    _winTimer?.cancel();
    _showDialog('Game Over', 'Your pet became too hungry and sad.');
  }
}

// Function to show dialog
void _showDialog(String title, String message) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text('OK'),
          )
        ],
      );
    },
  );
}

// Cancel the timer when the widget is disposed
@override
void dispose() {
  _hungerTimer?.cancel();
  _winTimer?.cancel();
  super.dispose();
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Digital Pet'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            
            // Pet image from assets (rectangular) with mood background color
            Container(
              width: 400,
              height: 180,
              color: _getMoodColor(),
              child: Image.asset(
                'assets/mydigitalpet.png',
                fit: BoxFit.cover,
              ),
            ),
            Text(
              'Name: $petName',
              style: TextStyle(fontSize: 20.0),
            ),
            SizedBox(height: 10.0),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40.0),
              child: TextField(
                decoration: InputDecoration(
                  labelText: 'Enter Pet Name',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  setState(() {
                    petName = value;
                  });
                },
              ),
            ),
            SizedBox(height: 16.0),
            Text(
              'Happiness Level: $happinessLevel',
              style: TextStyle(fontSize: 20.0),
            ),
            SizedBox(height: 16.0),
            Text(
              'Hunger Level: $hungerLevel',
              style: TextStyle(fontSize: 20.0),
            ),
            SizedBox(height: 32.0),
            ElevatedButton(
              onPressed: _playWithPet,
              child: Text('Play with Your Pet'),
            ),
            SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: _feedPet,
              child: Text('Feed Your Pet'),
            ),
            
            // Add text box to display the pet's mood
            SizedBox(height: 16.0),
            Text(
              'Pet Mood: ${_getMoodLevel()}',
              style: TextStyle(fontSize: 20.0),
            ),
            // Add text box to display the pet's energy level
            SizedBox(height: 16.0),
            Text(
              'Energy Level:',
              style: TextStyle(fontSize: 20.0),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40.0),
              child: LinearProgressIndicator(
                value: _energyLevel,
                backgroundColor: Colors.grey[300],
                color: Colors.blueAccent,
                minHeight: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
