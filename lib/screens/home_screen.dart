import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import 'step_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final next = state.nextStep;
        final name = state.profile.name.trim().isEmpty
            ? 'there'
            : state.profile.name.trim().split(' ').first;

        return Scaffold(
          backgroundColor: AppColors.bg,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
              children: [
                Row(
                  children: [
                    const Text('SkillUp AI',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.soft,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${state.streak} day streak',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _Hero(state: state, name: name),
                const SizedBox(height: 22),
                const _SectionTitle('Your next step'),
                if (next != null)
                  _NextCard(step: next)
                else
                  const CardBox(
                    child: Column(
                      children: [
                        Text('Roadmap complete',
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                        SizedBox(height: 4),
                        Text('Every step is done. Time to apply and keep building.',
                            style: TextStyle(fontSize: 12.5, color: AppColors.muted)),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _Stat(value: '${state.streak}', label: 'Day streak'),
                    const SizedBox(width: 10),
                    _Stat(
                      value: '${state.roadmap?.allSteps.where((s) => s.isProject && state.isDone(s.id)).length ?? 0}',
                      label: 'Projects',
                    ),
                    const SizedBox(width: 10),
                    _Stat(value: '${state.doneCount}', label: 'Steps done'),
                  ],
                ),
                const SizedBox(height: 22),
                const _SectionTitle('This week'),
                CardBox(child: _WeekPlan(state: state)),
                const SizedBox(height: 22),
                const _SectionTitle('Tip from your mentor'),
                CardBox(
                  borderColor: AppColors.primary,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(state.tip,
                          style: const TextStyle(fontSize: 13, height: 1.5)),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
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

class _Hero extends StatelessWidget {
  final AppState state;
  final String name;
  const _Hero({required this.state, required this.name});

  @override
  Widget build(BuildContext context) {
    final pct = (state.progress * 100).round();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, Color(0xFF6D4DF0), AppColors.primary2],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(color: Color(0x4D5B4BFF), blurRadius: 30, offset: Offset(0, 12)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(state.greeting.toUpperCase(),
              style: const TextStyle(
                color: Color(0xD9FFFFFF),
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
              )),
          const SizedBox(height: 6),
          Text('$name, keep going',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              )),
          const SizedBox(height: 3),
          Text(
            '${state.roadmap?.skill ?? ""} · ${state.profile.goal} · ${state.profile.hoursPerWeek} h/week',
            style: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 13),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${state.doneCount} of ${state.totalSteps} steps done',
                  style: const TextStyle(
                      color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
              Text('$pct%',
                  style: const TextStyle(
                      color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: state.progress,
              minHeight: 8,
              backgroundColor: const Color(0x40FFFFFF),
              valueColor: const AlwaysStoppedAnimation(Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _NextCard extends StatelessWidget {
  final RoadmapStep step;
  const _NextCard({required this.step});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: const Border(left: BorderSide(color: AppColors.teal, width: 4)),
        boxShadow: const [
          BoxShadow(color: Color(0x0A101223), blurRadius: 18, offset: Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(step.isProject ? 'PROJECT STEP' : 'UP NEXT',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.9,
                      color: AppColors.teal,
                    )),
                const SizedBox(height: 3),
                Text(step.title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15, letterSpacing: -0.2)),
                const SizedBox(height: 2),
                Text(step.summary,
                    style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => StepScreen(step: step)),
            ),
            style: FilledButton.styleFrom(
              minimumSize: const Size(74, 42),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            child: const Text('Start', style: TextStyle(fontSize: 13.5)),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  const _Stat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.6)),
            Text(label.toUpperCase(),
                style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.muted,
                    letterSpacing: 0.4)),
          ],
        ),
      ),
    );
  }
}

class _WeekPlan extends StatelessWidget {
  final AppState state;
  const _WeekPlan({required this.state});

  @override
  Widget build(BuildContext context) {
    final pending = state.roadmap == null
        ? <RoadmapStep>[]
        : state.roadmap!.allSteps.where((s) => !state.isDone(s.id)).take(3).toList();
    if (pending.isEmpty) {
      return const Text('Nothing left in the roadmap. Add a new skill from the You tab.',
          style: TextStyle(fontSize: 12.5, color: AppColors.muted));
    }
    return Column(
      children: [
        for (var i = 0; i < pending.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i == pending.length - 1 ? 0 : 10),
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                      color: AppColors.primary, shape: BoxShape.circle),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(pending[i].title,
                      style: const TextStyle(
                          fontSize: 13.5, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(text,
          style: const TextStyle(
              fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: -0.2)),
    );
  }
}
