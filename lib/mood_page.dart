import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mentalzen/models/mood_model.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class MoodPage extends StatefulWidget {
  const MoodPage({super.key});

  @override
  State<MoodPage> createState() => _MoodPageState();
}

class _MoodPageState extends State<MoodPage> {
  // Calendar state
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  // Dropdown emotions
  final List<String> emotions = [
    'Happy',
    'Sad',
    'Angry',
    'Anxious',
    'Excited',
    'Relaxed',
  ];

  String _selectedEmotion = 'Happy'; // default emotion
  final TextEditingController _noteCtrl = TextEditingController();

  void _saveMood() async {
    var auth = FirebaseAuth.instance;

    var db = FirebaseFirestore.instance;

    var data = MoodModel(
      date: _selectedDay,
      mood: _selectedEmotion,
      userId: auth.currentUser?.uid ?? '',
      note: _noteCtrl.text.trim(),
    );

    var docId =
        "${DateFormat("ddMMyyyy").format(_selectedDay)}${auth.currentUser?.uid}"; //1999-12-09Bxgfhgasdfghasfdhgas

    await db.collection("mood").doc("$docId").set(data.toMap());
    // final dateString =
    //     "${_selectedDay.year}-${_selectedDay.month.toString().padLeft(2, '0')}-${_selectedDay.day.toString().padLeft(2, '0')}";

    // final note = _noteCtrl.text.trim();

    // ScaffoldMessenger.of(context).showSnackBar(
    //   SnackBar(
    //     content: Text(
    //       "Saved mood: $_selectedEmotion for $dateString"
    //       "${note.isNotEmpty ? ", note: $note" : ""}",
    //     ),
    //   ),
    // );

    Navigator.pop(context); // return to Home Page
  }

  void _openInsights() {
    final note = _noteCtrl.text.trim();

    Navigator.pushNamed(
      context,
      '/insights',
      arguments: {'date': _selectedDay},
    );
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Log Your Mood")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // -----------------------------------------
            // CALENDAR
            // -----------------------------------------
            const Text(
              "Select a day",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            TableCalendar(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2035, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },
              headerStyle: const HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
              ),
              calendarStyle: const CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: Colors.deepPurple,
                  shape: BoxShape.circle,
                ),
                selectedDecoration: BoxDecoration(
                  color: Colors.amber,
                  shape: BoxShape.circle,
                ),
              ),
            ),

            const SizedBox(height: 24),

            // -----------------------------------------
            // MOOD DROPDOWN
            // -----------------------------------------
            const Text(
              "How are you feeling?",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white38),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedEmotion,
                  dropdownColor: const Color(0xFF1A1F2D),
                  iconEnabledColor: Colors.white,
                  items: emotions.map((emotion) {
                    return DropdownMenuItem(
                      value: emotion,
                      child: Text(emotion),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedEmotion = value!;
                    });
                  },
                ),
              ),
            ),

            const SizedBox(height: 24),

            // -----------------------------------------
            // NOTE FIELD
            // -----------------------------------------
            const Text(
              "Add a note (optional)",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            TextField(
              controller: _noteCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText:
                    "Write about your day or what influenced your mood...",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 24),

            // -----------------------------------------
            // SAVE BUTTON
            // -----------------------------------------
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveMood,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14.0),
                  child: Text("Save Mood"),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // -----------------------------------------
            // INSIGHTS BUTTON
            // -----------------------------------------
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _openInsights,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14.0),
                  child: Text("Insights & Analytics"),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
