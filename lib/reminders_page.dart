import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import 'notifi_service.dart';

class RemindersPage extends StatefulWidget {
  const RemindersPage({super.key});

  @override
  State<RemindersPage> createState() => _RemindersPageState();
}

class _RemindersPageState extends State<RemindersPage> {
  User? get _user => FirebaseAuth.instance.currentUser;

  final NotificationService _notificationService = NotificationService();

  CollectionReference<Map<String, dynamic>> get _remindersCollection =>
      FirebaseFirestore.instance.collection('reminders');

  Future<void> _openAddReminderSheet() async {
    if (_user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to manage reminders.')),
      );
      return;
    }

    String selectedType = 'Journaling';
    final labelController = TextEditingController();
    TimeOfDay selectedTime = const TimeOfDay(hour: 20, minute: 0); 
    DateTime selectedDate = DateTime.now();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              Future<void> pickTime() async {
                final newTime = await showTimePicker(
                  context: sheetContext,
                  initialTime: selectedTime,
                );
                if (newTime != null) {
                  setModalState(() {
                    selectedTime = newTime;
                  });
                }
              }

              Future<void> pickDate() async {
                final DateTime? picked = await showDatePicker(
                  context: sheetContext,
                  initialDate: selectedDate,
                  firstDate: DateTime.now(), 
                  lastDate: DateTime(2100),
                );

                if (picked != null && picked != selectedDate) {
                  setModalState(() {
                    selectedDate = picked;
                  });
                }
              }

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'New Wellness Reminder',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // Reminder type dropdown
                  const Text(
                    'What is this reminder for?',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: selectedType,
                    items: const [
                      DropdownMenuItem(
                        value: 'Journaling',
                        child: Text('Journaling'),
                      ),
                      DropdownMenuItem(
                        value: 'Breathing exercise',
                        child: Text('Breathing exercise'),
                      ),
                      DropdownMenuItem(
                        value: 'Positive affirmations',
                        child: Text('Positive affirmations'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setModalState(() {
                        selectedType = value;
                      });
                    },
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 16),
                  const Text(
                    'Select date',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            DateFormat("dd MMM yyyy").format(selectedDate),
                            style: const TextStyle(fontSize: 16),
                          ),
                          const Icon(Icons.calendar_month),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),
                  const Text(
                    'Time of day',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: pickTime,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            selectedTime.format(context),
                            style: const TextStyle(fontSize: 16),
                          ),
                          const Icon(Icons.access_time),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Label of the goal
                  const Text(
                    'Personal message (optional)',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: labelController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText:
                          'Ex: “Evening gratitude journal” or “Midday breathing reset”',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.add_alarm),
                      label: const Text('Save Reminder'),
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final navigator = Navigator.of(sheetContext);

                        final label = labelController.text.trim();
                        final token = await FirebaseMessaging.instance
                            .getToken();

                        final scheduledAt = DateTime(
                          selectedDate.year,
                          selectedDate.month,
                          selectedDate.day,
                          selectedTime.hour,
                          selectedTime.minute,
                        );

                        if (scheduledAt.isBefore(DateTime.now())) {
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Please choose a time in the future for this reminder.',
                              ),
                            ),
                          );
                          return;
                        }

                        // Schedule local notification
                        await _notificationService.scheduleNotification(
                          id: scheduledAt.millisecondsSinceEpoch ~/ 1000,
                          title: selectedType,
                          body: label.isEmpty ? selectedType : label,
                          scheduledDate: scheduledAt,
                        );

                        // Save to Firestore 
                        await _remindersCollection.add({
                          'userId': _user!.uid,
                          'type': selectedType,
                          'label': label,
                          'hour': selectedTime.hour,
                          'minute': selectedTime.minute,
                          'scheduledAt': Timestamp.fromDate(scheduledAt),
                          'createdAt': FieldValue.serverTimestamp(),
                          'fcmToken': token,
                          'sent': false,
                        });

                        navigator.pop();
                        messenger.showSnackBar(
                          const SnackBar(content: Text('Reminder saved')),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _deleteReminder(String id) async {
    await _remindersCollection.doc(id).delete();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Reminder deleted')));
  }

  String _formatTime(int hour, int minute) {
    final time = TimeOfDay(hour: hour, minute: minute);
    return time.format(context);
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'Journaling':
        return Icons.menu_book_rounded;
      case 'Breathing exercise':
        return Icons.self_improvement;
      case 'Positive affirmations':
        return Icons.wb_sunny_outlined;
      default:
        return Icons.favorite_border;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_user == null) {
      return const Scaffold(
        body: Center(child: Text('Please log in to view your reminders.')),
      );
    }

    final query = _remindersCollection.where('userId', isEqualTo: _user!.uid);

    return Scaffold(
      appBar: AppBar(title: const Text('Reminders')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: query.snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Text('Error loading reminders: ${snapshot.error}'),
              );
            }

            final docs = snapshot.data?.docs ?? [];

            if (docs.isEmpty) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Customize your wellness reminders',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Set gentle nudges for journaling, breathing exercises, or positive affirmations at times that work for you.',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: OutlinedButton.icon(
                      onPressed: _openAddReminderSheet,
                      icon: const Icon(Icons.add_alarm),
                      label: const Text('Create your first reminder'),
                    ),
                  ),
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your wellness reminders',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'These gentle prompts can help you stay on track with your goals.',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.separated(
                    itemCount: docs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final data = doc.data();

                      final type = (data['type'] as String?) ?? 'Reminder';
                      final label = (data['label'] as String?) ?? '';
                      final hour = (data['hour'] as int?) ?? 0;
                      final minute = (data['minute'] as int?) ?? 0;

                      return Dismissible(
                        key: ValueKey(doc.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          color: Colors.redAccent,
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) => _deleteReminder(doc.id),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF161B2D),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(_iconForType(type), size: 28),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      type,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'At ${_formatTime(hour, minute)}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.white70,
                                      ),
                                    ),
                                    if (label.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        label,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddReminderSheet,
        icon: const Icon(Icons.add_alarm),
        label: const Text('Add Reminder'),
      ),
    );
  }
}
