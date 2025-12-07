import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mentalzen/models/mood_model.dart';

class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  MoodModel? mood;
  DateTime? selectedDay;
  String? note;
  String dateLabel = "";

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is Map && args['date'] is DateTime) {
      selectedDay = args['date'];
    } else if (args is DateTime) {
      selectedDay = args;
    }

    if (selectedDay != null) {
      dateLabel = DateFormat.yMMMEd().format(selectedDay!);
      _loadMood();
    }
  }

  Future<void> _loadMood() async {
    final data = await getMoodByDate(selectedDay!);

    setState(() {
      mood = data;
      note = data?.note;
    });
  }

  Future<MoodModel?> getMoodByDate(DateTime date) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return null;

      final db = FirebaseFirestore.instance;

      // Your doc ID pattern
      var docId = "${DateFormat('ddMMyyyy').format(date)}${user.uid}";

      final doc = await db.collection("mood").doc(docId).get();

      if (doc.exists) {
        return MoodModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      print("Error getting mood by date: $e");
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final moodAdvice = _getAdviceForMood(mood?.mood ?? "neutral");

    return Scaffold(
      appBar: AppBar(title: const Text('Insights & Analytics')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Insights for $dateLabel',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            if (mood != null)
              Text(
                'You logged your mood as: ${mood!.mood}',
                style: const TextStyle(fontSize: 16, color: Colors.white70),
              )
            else
              const Text(
                'No mood was logged on this day.',
                style: TextStyle(fontSize: 16, color: Colors.white70),
              ),

            // Note Section
            if (note != null && note!.trim().isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Your note for this day:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Color(0xFF161B2D),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(note!, style: const TextStyle(fontSize: 14)),
              ),
            ],

            const SizedBox(height: 24),

            // Summary Card
            _InsightCard(
              title: moodAdvice.summaryTitle,
              body: moodAdvice.summaryBody,
            ),

            const SizedBox(height: 16),

            const Text(
              'Suggestions for you',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            ...moodAdvice.suggestions.map(
              (s) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: _SuggestionRow(text: s),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Simple model for mood advice
class _MoodAdvice {
  final String summaryTitle;
  final String summaryBody;
  final List<String> suggestions;

  const _MoodAdvice({
    required this.summaryTitle,
    required this.summaryBody,
    required this.suggestions,
  });
}

/// Returns advice text depending on the mood string.
_MoodAdvice _getAdviceForMood(String? mood) {
  switch (mood) {
    case 'Happy':
      return const _MoodAdvice(
        summaryTitle: 'You’re feeling happy 🎉',
        summaryBody:
            'This is a great time to reinforce what’s working. Notice what contributed to this mood so you can repeat it.',
        suggestions: [
          'Write down 1–3 things you’re grateful for today.',
          'Share your good mood with someone: a message, call, or hug.',
          'Take a screenshot of this streak or log to remind yourself that good days happen.',
        ],
      );
    case 'Sad':
      return const _MoodAdvice(
        summaryTitle: 'You’re feeling sad 💙',
        summaryBody:
            'Sadness is a normal human emotion. Instead of fighting it, see if you can make space for how you feel.',
        suggestions: [
          'Give yourself permission to rest or do something low-energy.',
          'Journal for 5–10 minutes about what’s weighing on you.',
          'Reach out to a trusted friend or family member and let them know how you’re feeling.',
        ],
      );
    case 'Angry':
      return const _MoodAdvice(
        summaryTitle: 'You’re feeling angry 🔥',
        summaryBody:
            'Anger often shows up when a boundary feels crossed or something feels unfair. It can be useful information if you channel it safely.',
        suggestions: [
          'Try a quick physical release: walk, shake out your hands, or do a few stretches.',
          'Write down what triggered your anger and what boundary might need to be clearer.',
          'Wait before reacting: give yourself a “cool-down” window if you need to respond to someone.',
        ],
      );
    case 'Anxious':
      return const _MoodAdvice(
        summaryTitle: 'You’re feeling anxious 😟',
        summaryBody:
            'Anxiety likes to pull you into “what if” scenarios. Grounding and bringing attention back to the present can help.',
        suggestions: [
          'Try a 3–5 minute breathing exercise focusing on slower exhales.',
          'List 3 things you can control today, and 3 things you can let go of.',
          'Use a simple grounding exercise: name 5 things you can see, 4 you can feel, 3 you can hear, 2 you can smell, 1 you can taste.',
        ],
      );
    case 'Excited':
      return const _MoodAdvice(
        summaryTitle: 'You’re feeling excited ✨',
        summaryBody:
            'Excitement can be motivating energy. Directing it intentionally can help you move toward what matters.',
        suggestions: [
          'Write down what you’re excited about and one small next step you can take.',
          'Share your excitement with someone who supports you.',
          'Use this energy to plan or prepare for something meaningful to you.',
        ],
      );
    case 'Relaxed':
      return const _MoodAdvice(
        summaryTitle: 'You’re feeling relaxed 😌',
        summaryBody:
            'Relaxed moments are important for recovery. It’s okay to enjoy them without guilt.',
        suggestions: [
          'Notice where in your body you feel the relaxation (shoulders, jaw, chest).',
          'Save a short “relaxation routine” (music, breathing, stretching) you can repeat on stressful days.',
          'Protect this calm time by limiting new stressors, if possible.',
        ],
      );
    default:
      return const _MoodAdvice(
        summaryTitle: 'General emotional check-in',
        summaryBody:
            'You logged a mood for this day. Use this moment to notice how you feel without judging it.',
        suggestions: [
          'Name your current emotion in a sentence: “Right now I feel…”',
          'Ask yourself: “What do I need most today?” (rest, support, movement, fun, etc.)',
          'Do one small thing that supports your well-being in the next hour.',
        ],
      );
  }
}

/// Simple card widget for the summary section
class _InsightCard extends StatelessWidget {
  final String title;
  final String body;

  const _InsightCard({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF161B2D),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(body, style: const TextStyle(fontSize: 14, height: 1.4)),
        ],
      ),
    );
  }
}

/// Bullet-style row for suggestions
class _SuggestionRow extends StatelessWidget {
  final String text;

  const _SuggestionRow({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('• ', style: TextStyle(fontSize: 16)),
        Expanded(
          child: Text(text, style: const TextStyle(fontSize: 14, height: 1.4)),
        ),
      ],
    );
  }
}
