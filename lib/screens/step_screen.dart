import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../services/repository.dart';
import '../theme.dart';

class StepScreen extends StatelessWidget {
  final RoadmapStep step;
  const StepScreen({super.key, required this.step});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final done = state.isDone(step.id);
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: const Text('Step'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
            children: [
              if (step.isProject)
                Container(
                  alignment: Alignment.centerLeft,
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.warnSoft,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('PROJECT STEP',
                        style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.warn,
                            letterSpacing: 0.5)),
                  ),
                ),
              Text(step.title,
                  style: const TextStyle(
                      fontSize: 23, fontWeight: FontWeight.w800, letterSpacing: -0.6)),
              const SizedBox(height: 6),
              Text(step.summary,
                  style: const TextStyle(fontSize: 13.5, color: AppColors.muted)),
              const SizedBox(height: 18),
              CardBox(
                color: const Color(0xFFFAFAFF),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('DO THIS',
                        style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                            color: AppColors.muted)),
                    const SizedBox(height: 7),
                    Text(step.task,
                        style: const TextStyle(fontSize: 14, height: 1.55)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () async {
                  state.toggleStep(step.id);
                  await Repository.save();
                  if (context.mounted) Navigator.of(context).pop();
                },
                style: FilledButton.styleFrom(
                  backgroundColor: done ? Colors.white : AppColors.teal,
                  foregroundColor: done ? AppColors.ink : Colors.white,
                  side: done ? const BorderSide(color: AppColors.line) : null,
                ),
                child: Text(done ? 'Mark as not done' : 'Mark complete'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  side: const BorderSide(color: AppColors.line),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Back to roadmap',
                    style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
              ),
            ],
          ),
        );
      },
    );
  }
}
