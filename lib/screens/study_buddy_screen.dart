// Lab 7 Part 1 - the midterm (StudyBuddy) with every answer added
import 'dart:async';
import 'package:flutter/material.dart';
import 'animations_screen.dart';

class Session {
  final String subject;
  final int minutes;
  const Session(this.subject, this.minutes);

  // Q1 (f) part 1
  factory Session.fromJson(Map<String, dynamic> json) {
    return Session(
      json['subject'] as String,
      json['minutes'] as int,
    );
  }
}

class SessionsScreen extends StatefulWidget {
  const SessionsScreen({super.key});

  @override
  State<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends State<SessionsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectCtrl = TextEditingController();
  final _minutesCtrl = TextEditingController();
  final _minutesFocus = FocusNode();
  final _subjectFocus = FocusNode(); // Q2 (d)
  final List<Session> _sessions = [];
  Timer? _clock;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(minutes: 1), (_) {
      setState(() => _now = DateTime.now());
    });
  }

  // Q1 (e) - release what we created
  @override
  void dispose() {
    _clock?.cancel();
    _subjectCtrl.dispose();
    _minutesCtrl.dispose();
    _minutesFocus.dispose();
    _subjectFocus.dispose();
    super.dispose(); // last
  }

  int get _totalMinutes => _sessions.fold(0, (sum, s) => sum + s.minutes);

  void _addSession() {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _sessions.add(Session(
        _subjectCtrl.text.trim(),
        int.parse(_minutesCtrl.text),
      ));
    });
    // Q2 (d) - clear and go back to Subject
    _subjectCtrl.clear();
    _minutesCtrl.clear();
    _subjectFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('StudyBuddy'),
        actions: [
          // Lab 7 Part 2 - opens the animations
          IconButton(
            icon: const Icon(Icons.animation),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AnimationsScreen())),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text('${_now.hour}:${_now.minute.toString().padLeft(2, '0')}'),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(16),
            child: ListTile(
              leading: const Icon(Icons.timer),
              // Animation: the total counts up (TweenAnimationBuilder)
              title: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: _totalMinutes.toDouble()),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOut,
                builder: (context, value, child) =>
                    Text('Total: ${value.round()} min'),
              ),
              subtitle: Text('Sessions today: ${_sessions.length}'),
            ),
          ),
          Form(
            key: _formKey,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _subjectCtrl,
                      focusNode: _subjectFocus,
                      decoration: const InputDecoration(labelText: 'Subject'),
                      textInputAction: TextInputAction.next,
                      onFieldSubmitted: (_) => _minutesFocus.requestFocus(),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _minutesCtrl,
                      focusNode: _minutesFocus,
                      decoration: const InputDecoration(labelText: 'Minutes'),
                      keyboardType: TextInputType.number,
                      validator: (v) =>
                          int.tryParse(v ?? '') == null ? 'Number' : null,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle),
                    onPressed: _addSession,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: _sessions.length,
              itemBuilder: (context, index) {
                final s = _sessions[index];
                return ListTile(
                  leading: CircleAvatar(child: Text('${index + 1}')),
                  title: Text(s.subject),
                  // Q2 (c) - open details
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SessionDetailsScreen(session: s),
                      ),
                    );
                  },
                  // Q2 (e) - delete icon
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${s.minutes} min'),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () {
                          setState(() => _sessions.removeAt(index));
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class SessionDetailsScreen extends StatelessWidget {
  final Session session;
  const SessionDetailsScreen({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(session.subject)),
      body: Center(
        child: Text('${session.minutes} min',
            style: const TextStyle(fontSize: 32)),
      ),
    );
  }
}
