import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../services/ai_service.dart';
import '../services/repository.dart';
import '../theme.dart';
import 'step_screen.dart';

class RoadmapScreen extends StatelessWidget {
  const RoadmapScreen({super.key});

  Future<void> _regenerate(BuildContext context) async {
    final state = AppState.instance;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rebuild roadmap?'),
        content: const Text(
            'A fresh roadmap will be generated. Your progress on the current one will be cleared.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Rebuild')),
        ],
      ),
    );
    if (ok != true) return;

    state.setBusy(true);
    final roadmap = await AiService.generateRoadmap(state.profile);
    state.setRoadmap(roadmap, resetProgress: true);
    state.setBusy(false);
    await Repository.save();
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Roadmap rebuilt')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final roadmap = state.roadmap;
        return Scaffold(
          backgroundColor: AppColors.bg,
          body: SafeArea(
            child: roadmap == null
                ? const Center(child: Text('No roadmap yet'))
                : ListView(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
                    children: [
                      const Text('Your roadmap',
                          style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.7)),
                      const SizedBox(height: 4),
                      Text(
                        '${roadmap.skill} · ${roadmap.total} steps · built for ${state.profile.hoursPerWeek} hours a week.',
                        style: const TextStyle(fontSize: 13.5, color: AppColors.muted),
                      ),
                      const SizedBox(height: 18),
                      CardBox(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${(state.progress * 100).round()}% complete',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800, fontSize: 14)),
                                  Text('${state.doneCount} of ${roadmap.total} steps',
                                      style: const TextStyle(
                                          fontSize: 12.5, color: AppColors.muted)),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: state.busy ? null : () => _regenerate(context),
                              child: const Text('Regenerate'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      for (var i = 0; i < roadmap.phases.length; i++)
                        _PhaseBlock(index: i, phase: roadmap.phases[i], state: state),
                      const SizedBox(height: 14),
                      const Center(
                        child: Text('v0.1.0',
                            style: TextStyle(fontSize: 11, color: Color(0xFFA2A8BA))),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _PhaseBlock extends StatelessWidget {
  final int index;
  final RoadmapPhase phase;
  final AppState state;

  const _PhaseBlock({required this.index, required this.phase, required this.state});

  @override
  Widget build(BuildContext context) {
    final complete = state.phaseComplete(phase);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: complete ? AppColors.okSoft : AppColors.soft,
                borderRadius: BorderRadius.circular(9),
              ),
              child: complete
                  ? const Icon(Icons.check, size: 15, color: AppColors.ok)
                  : Text('${index + 1}',
                      style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary)),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(phase.title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 14.5, letterSpacing: -0.2)),
                Text(phase.weeks,
                    style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.muted)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (final step in phase.steps)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _StepTile(step: step, done: state.isDone(step.id)),
          ),
        const SizedBox(height: 10),
      ],
    );
  }
}

class _StepTile extends StatelessWidget {
  final RoadmapStep step;
  final bool done;
  const _StepTile({required this.step, required this.done});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => StepScreen(step: step)),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: done ? const Color(0xFFFBFDFC) : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: done ? const Color(0xFFD6EFE1) : AppColors.line),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 23,
              height: 23,
              margin: const EdgeInsets.only(top: 1),
              decoration: BoxDecoration(
                color: done ? AppColors.ok : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: done ? AppColors.ok : const Color(0xFFCBD0E0), width: 2),
              ),
              child: done
                  ? const Icon(Icons.check, size: 13, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      decoration: done ? TextDecoration.lineThrough : null,
                      color: done ? AppColors.muted : AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(step.summary,
                      style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  if (step.isProject)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.warnSoft,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('PROJECT',
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: AppColors.warn,
                                letterSpacing: 0.4)),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
