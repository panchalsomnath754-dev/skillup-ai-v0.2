class UserProfile {
  final String name;
  final String skill;
  final String level;
  final String hoursPerWeek;
  final String goal;

  const UserProfile({
    this.name = '',
    this.skill = '',
    this.level = '',
    this.hoursPerWeek = '5',
    this.goal = 'Get a job',
  });

  bool get isComplete => name.trim().isNotEmpty && skill.trim().isNotEmpty;

  UserProfile copyWith({
    String? name,
    String? skill,
    String? level,
    String? hoursPerWeek,
    String? goal,
  }) {
    return UserProfile(
      name: name ?? this.name,
      skill: skill ?? this.skill,
      level: level ?? this.level,
      hoursPerWeek: hoursPerWeek ?? this.hoursPerWeek,
      goal: goal ?? this.goal,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'skill': skill,
        'level': level,
        'hoursPerWeek': hoursPerWeek,
        'goal': goal,
      };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        name: (j['name'] ?? '').toString(),
        skill: (j['skill'] ?? '').toString(),
        level: (j['level'] ?? '').toString(),
        hoursPerWeek: (j['hoursPerWeek'] ?? '5').toString(),
        goal: (j['goal'] ?? 'Get a job').toString(),
      );
}

class RoadmapStep {
  final String id;
  final String title;
  final String summary;
  final String task;
  final bool isProject;

  const RoadmapStep({
    required this.id,
    required this.title,
    required this.summary,
    required this.task,
    this.isProject = false,
  });

  factory RoadmapStep.fromJson(Map<String, dynamic> j) => RoadmapStep(
        id: (j['id'] ?? '').toString(),
        title: (j['title'] ?? '').toString(),
        summary: (j['summary'] ?? '').toString(),
        task: (j['task'] ?? '').toString(),
        isProject: j['isProject'] == true,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'summary': summary,
        'task': task,
        'isProject': isProject,
      };
}

class RoadmapPhase {
  final String title;
  final String weeks;
  final List<RoadmapStep> steps;

  const RoadmapPhase({
    required this.title,
    required this.weeks,
    required this.steps,
  });

  factory RoadmapPhase.fromJson(Map<String, dynamic> j) => RoadmapPhase(
        title: (j['title'] ?? '').toString(),
        weeks: (j['weeks'] ?? '').toString(),
        steps: ((j['steps'] ?? []) as List)
            .map((e) => RoadmapStep.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'weeks': weeks,
        'steps': steps.map((e) => e.toJson()).toList(),
      };
}

class Roadmap {
  final String skill;
  final List<RoadmapPhase> phases;

  const Roadmap({required this.skill, required this.phases});

  List<RoadmapStep> get allSteps =>
      phases.expand((p) => p.steps).toList(growable: false);

  int get total => allSteps.length;

  factory Roadmap.fromJson(Map<String, dynamic> j) => Roadmap(
        skill: (j['skill'] ?? '').toString(),
        phases: ((j['phases'] ?? []) as List)
            .map((e) => RoadmapPhase.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'skill': skill,
        'phases': phases.map((e) => e.toJson()).toList(),
      };
}

class ChatMessage {
  final String role; // 'me' or 'ai'
  final String text;
  const ChatMessage({required this.role, required this.text});

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        role: (j['role'] ?? 'ai').toString(),
        text: (j['text'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {'role': role, 'text': text};
}
