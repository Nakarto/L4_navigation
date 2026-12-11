import 'package:flutter/material.dart';

import '../models/task.dart';

/// S2: type a title, press Enter, pop a new Task back to Home.
/// It never touches Home's list: it only returns a result.
class AddScreen extends StatelessWidget {
  const AddScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        // The AppBar back arrow pops with no value (null).
        appBar: AppBar(title: const Text('Add · 67113514')),
        body: TextField(
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Task title'),
          onSubmitted: (text) {
            final t = text.trim();
            if (t.isEmpty) return; // stay here
            Navigator.pop(context, Task(t)); // arrow S2: pop(Task)
          },
        ),
      );
}
