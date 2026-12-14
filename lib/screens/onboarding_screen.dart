import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../services/ai_service.dart';
import '../services/repository.dart';
import '../theme.dart';
import 'main_shell.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _page = PageController();
  final _name = TextEditingController();
  final _custom = TextEditingController();

  int _index = 0;
  String _skill = '';
  String _level = '';
  String _hours = '5';
  String _goal = 'Get a job';
  bool _working = false;
  String _workingMsg = 'Building your roadmap';

  static const _skills = <List<String>>[
    ['Python', 'Coding, beginner friendly'],
    ['Web Development', 'HTML, CSS, JavaScript'],
    ['Flutter', 'Build mobile apps'],
    ['Data Analytics', 'Excel, SQL, dashboards'],
    ['UI/UX Design', 'Figma, research, prototyping'],
    ['Digital Marketing', 'SEO, ads, content'],
  ];

  static const _levels = <List<String>>[
    ['Absolute beginner', 'Never tried it'],
    ['Know the basics', 'Done a tutorial or two'],
    ['Some experience', 'Built a small project'],
    ['Intermediate', 'Comfortable, want depth'],
  ];

  static const _goals = <List<String>>[
    ['Get a job', 'Job-ready in 3 months'],
    ['Build projects', 'Portfolio over certificates'],
    ['Just curious', 'Learn at my own pace'],
  ];

  @override
  void dispose() {
    _page.dispose();
    _name.dispose();
    _custom.dispose();
    super.dispose();
  }

  void _next() {
    if (_index == 0 && _custom.text.trim().isNotEmpty) {
      _skill = _custom.text.trim();
    }
    if (_index == 0 && _skill.isEmpty) {
      _snack('Pick a skill first');
      return;
    }
    if (_index == 1 && _level.isEmpty) {
      _snack('Pick your current level');
      return;
    }
    if (_index < 2) {
      setState(() => _index++);
      _page.animateToPage(_index,
          duration: const Duration(milliseconds: 260), curve: Curves.easeOut);
    }
  }

  void _back() {
    if (_index == 0) return;
    setState(() => _index--);
    _page.animateToPage(_index,
        duration: const Duration(milliseconds: 260), curve: Curves.easeOut);
  }

  void _snack(String m) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _finish() async {
    final state = AppState.instance;
    state.setProfile(UserProfile(
      name: _name.text.trim(),
      skill: _skill,
      level: _level,
      hoursPerWeek: _hours,
      goal: _goal,
    ));
    setState(() {
      _working = true;
      _workingMsg = 'Analysing your starting point';
    });

    final messages = [
      'Analysing your starting point',
      'Choosing the right order of topics',
      'Adding projects you can show',
      'Planning around $_hours hours a week',
    ];
    var i = 0;
    final timer = Stream<int>.periodic(const Duration(milliseconds: 700), (v) => v).listen((_) {
      i++;
      if (i < messages.length && mounted) {
        setState(() => _workingMsg = messages[i]);
      }
    });

    try {
      final roadmap = await AiService.generateRoadmap(state.profile);
      state.setRoadmap(roadmap, resetProgress: true);
      await Repository.save();
    } catch (e) {
      state.setRoadmap(
        Roadmap(
          skill: _skill,
          phases: const [],
        ),
        resetProgress: true,
      );
      if (mounted) _snack('Could not build the roadmap: $e');
    } finally {
      await timer.cancel();
    }

    if (!mounted) return;
    setState(() => _working = false);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainShell()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_working) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 22),
                const Text(
                  'Building your roadmap',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.4),
                ),
                const SizedBox(height: 6),
                Text(
                  '$_workingMsg...',
                  style: const TextStyle(color: AppColors.muted, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (_index + 1) / 3,
                      minHeight: 5,
                      backgroundColor: AppColors.line,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'STEP ${_index + 1} OF 3',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _page,
                physics: const NeverScrollableScrollPhysics(),
                children: [_page1(), _page2(), _page3()],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                children: [
                  if (_index == 2)
                    FilledButton(
                      onPressed: _finish,
                      child: const Text('Build my roadmap'),
                    )
                  else
                    FilledButton(onPressed: _next, child: const Text('Continue')),
                  if (_index > 0)
                    TextButton(onPressed: _back, child: const Text('Back')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _page1() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
      children: [
        const Text(
          'What do you want to learn?',
          style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800, letterSpacing: -0.8, height: 1.2),
        ),
        const SizedBox(height: 8),
        const Text(
          'Pick one skill. SkillUp AI will build a week-by-week roadmap from zero to job-ready.',
          style: TextStyle(color: AppColors.muted, fontSize: 14, height: 1.45),
        ),
        const SizedBox(height: 18),
        ..._skills.map((s) => _Option(
              title: s[0],
              subtitle: s[1],
              selected: _skill == s[0],
              onTap: () => setState(() => _skill = s[0]),
            )),
        const SizedBox(height: 14),
        TextField(
          controller: _custom,
          decoration: const InputDecoration(hintText: 'Or type any other skill'),
          onChanged: (v) {
            if (v.trim().isNotEmpty) setState(() => _skill = v.trim());
          },
        ),
      ],
    );
  }

  Widget _page2() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
      children: [
        const Text(
          'Where are you right now?',
          style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800, letterSpacing: -0.8, height: 1.2),
        ),
        const SizedBox(height: 8),
        const Text(
          'Be honest - the roadmap adjusts to your starting point.',
          style: TextStyle(color: AppColors.muted, fontSize: 14),
        ),
        const SizedBox(height: 18),
        ..._levels.map((s) => _Option(
              title: s[0],
              subtitle: s[1],
              selected: _level == s[0],
              onTap: () => setState(() => _level = s[0]),
            )),
      ],
    );
  }

  Widget _page3() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
      children: [
        const Text(
          'Time and goal',
          style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800, letterSpacing: -0.8, height: 1.2),
        ),
        const SizedBox(height: 8),
        const Text(
          'How much can you give it each week, and what are you aiming for?',
          style: TextStyle(color: AppColors.muted, fontSize: 14),
        ),
        const SizedBox(height: 18),
        const Text('Hours per week',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.muted)),
        const SizedBox(height: 8),
        Row(
          children: ['3', '5', '10', '15+']
              .map((h) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _hours = h),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _hours == h ? AppColors.primary : Colors.white,
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(
                                color: _hours == h ? AppColors.primary : AppColors.line),
                          ),
                          child: Text(
                            h,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: _hours == h ? Colors.white : AppColors.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 20),
        ..._goals.map((g) => _Option(
              title: g[0],
              subtitle: g[1],
              selected: _goal == g[0],
              onTap: () => setState(() => _goal = g[0]),
            )),
        const SizedBox(height: 14),
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Your name'),
        ),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _Option({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: selected ? AppColors.soft : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.line,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : const Color(0xFFF1F2F8),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Text(
                title.substring(0, 1),
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                  Text(subtitle,
                      style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                ],
              ),
            ),
            if (selected) const Icon(Icons.check_circle, color: AppColors.primary, size: 20),
          ],
        ),
      ),
    );
  }
}
