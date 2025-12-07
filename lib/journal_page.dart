import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class JournalPage extends StatefulWidget {
  const JournalPage({super.key});

  @override
  State<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage> {
  User? get _user => FirebaseAuth.instance.currentUser;

  CollectionReference<Map<String, dynamic>> get _journalCollection =>
      FirebaseFirestore.instance.collection('journalEntries');

  Future<void> _createEntry() async {
    if (_user == null) return;

    final titleController = TextEditingController();
    final bodyController = TextEditingController();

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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'New Journal Entry',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Title (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: bodyController,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'What’s on your mind?',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final navigator = Navigator.of(sheetContext);
                    final messenger = ScaffoldMessenger.of(context);

                    final title = titleController.text.trim();
                    final body = bodyController.text.trim();

                    if (body.isEmpty) {
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('Please write something first.'),
                        ),
                      );
                      return;
                    }

                    await _journalCollection.add({
                      'userId': _user!.uid,
                      'title': title,
                      'body': body,
                      'createdAt': FieldValue.serverTimestamp(),
                    });

                    if (!mounted) return;

                    navigator.pop(); // close sheet
                    messenger.showSnackBar(
                      const SnackBar(content: Text('Journal entry saved')),
                    );
                  },
                  child: const Text('Save Entry'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showEntryDetail(Map<String, dynamic> data) {
    final title = (data['title'] as String?)?.trim();
    final body = (data['body'] as String?)?.trim() ?? '';
    final createdAt = (data['createdAt'] as Timestamp?)?.toDate();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            title != null && title.isNotEmpty ? title : 'Journal Entry',
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (createdAt != null)
                  Text(
                    '${createdAt.toLocal()}',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Colors.grey),
                  ),
                const SizedBox(height: 8),
                Text(body),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please log in to view your journal.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Journal'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          // ✅ Simple query: no orderBy (no index needed)
          stream: _journalCollection
              .where('userId', isEqualTo: _user!.uid)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Text('Error loading entries: ${snapshot.error}'),
              );
            }

            final docs = snapshot.data?.docs ?? [];

            if (docs.isEmpty) {
              return const Center(
                child: Text(
                  'No journal entries yet.\nTap "New Entry" to start writing.',
                  textAlign: TextAlign.center,
                ),
              );
            }

            // ✅ Sort newest → oldest in Dart
            docs.sort((a, b) {
              final aTime =
                  (a.data()['createdAt'] as Timestamp?)?.toDate() ??
                      DateTime.fromMillisecondsSinceEpoch(0);
              final bTime =
                  (b.data()['createdAt'] as Timestamp?)?.toDate() ??
                      DateTime.fromMillisecondsSinceEpoch(0);
              return bTime.compareTo(aTime);
            });

            return ListView.separated(
              itemCount: docs.length,
              separatorBuilder: (_, __) => const Divider(height: 24),
              itemBuilder: (context, index) {
                final data = docs[index].data();

                final title = (data['title'] as String?)?.trim();
                final body = (data['body'] as String?)?.trim() ?? '';
                final createdAt =
                    (data['createdAt'] as Timestamp?)?.toDate();

                final preview = body.length > 80
                    ? '${body.substring(0, 80)}...'
                    : body;

                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    title != null && title.isNotEmpty
                        ? title
                        : 'Untitled entry',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (createdAt != null)
                        Text(
                          '${createdAt.toLocal()}',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: Colors.grey),
                        ),
                      const SizedBox(height: 4),
                      Text(preview),
                    ],
                  ),
                  onTap: () => _showEntryDetail(data),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createEntry,
        icon: const Icon(Icons.add),
        label: const Text('New Entry'),
      ),
    );
  }
}
