import 'package:flutter/foundation.dart';
import 'models.dart';

/// One small app-wide state object. No extra state-management package needed.
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  UserProfile profile = const UserProfile();
  Roadmap? roadmap;
  final Map<String, bool> done = {};
  final List<ChatMessage> chat = [];
  int streak = 0;
  String lastActive = '';
  bool busy = false;

  // ---------- derived ----------
  int get doneCount => done.values.where((v) => v).length;
  int get totalSteps => roadmap?.total ?? 0;
  double get progress => totalSteps == 0 ? 0 : doneCount / totalSteps;

  bool isDone(String id) => done[id] == true;

  RoadmapStep? get nextStep {
    final r = roadmap;
    if (r == null) return null;
    for (final s in r.allSteps) {
      if (!isDone(s.id)) return s;
    }
    return null;
  }

  bool phaseComplete(RoadmapPhase p) =>
      p.steps.every((s) => isDone(s.id));

  String get greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String get tip {
    const tips = [
      'Do not watch three tutorials in a row. Watch one, then build the thing yourself with it closed.',
      'Thirty focused minutes daily beats a five-hour Sunday. Your streak is the real skill.',
      'Stuck for more than 20 minutes? Write down the exact question and come back with fresh eyes.',
      'Finished beats perfect. A small finished project teaches more than a big unfinished one.',
      'Explain what you learned out loud. Whatever you cannot explain, you do not know yet.',
    ];
    return tips[doneCount % tips.length];
  }

  // ---------- mutation ----------
  void setBusy(bool v) {
    busy = v;
    notifyListeners();
  }

  void setProfile(UserProfile p) {
    profile = p;
    notifyListeners();
  }

  void setRoadmap(Roadmap r, {bool resetProgress = false}) {
    roadmap = r;
    if (resetProgress) done.clear();
    notifyListeners();
  }

  void toggleStep(String id) {
    if (done[id] == true) {
      done.remove(id);
    } else {
      done[id] = true;
    }
    touchStreak();
    notifyListeners();
  }

  void addChat(ChatMessage m) {
    chat.add(m);
    notifyListeners();
  }

  /// Call once when the app opens: keeps a simple daily streak.
  void touchStreak() {
    final now = DateTime.now();
    final today = _key(now);
    if (lastActive == today) return;
    final yesterday = _key(now.subtract(const Duration(days: 1)));
    streak = (lastActive == yesterday) ? streak + 1 : 1;
    lastActive = today;
  }

  String _key(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  // ---------- persistence ----------
  Map<String, dynamic> toMap() => {
        'profile': profile.toJson(),
        'roadmap': roadmap?.toJson(),
        'done': done,
        'chat': chat.map((e) => e.toJson()).toList(),
        'streak': streak,
        'lastActive': lastActive,
        'updatedAt': DateTime.now().toIso8601String(),
      };

  void hydrate(Map<String, dynamic> m) {
    if (m['profile'] is Map) {
      profile = UserProfile.fromJson(Map<String, dynamic>.from(m['profile'] as Map));
    }
    if (m['roadmap'] is Map) {
      roadmap = Roadmap.fromJson(Map<String, dynamic>.from(m['roadmap'] as Map));
    }
    done.clear();
    if (m['done'] is Map) {
      (m['done'] as Map).forEach((k, v) {
        if (v == true) done[k.toString()] = true;
      });
    }
    chat.clear();
    if (m['chat'] is List) {
      for (final e in (m['chat'] as List)) {
        chat.add(ChatMessage.fromJson(Map<String, dynamic>.from(e as Map)));
      }
    }
    streak = (m['streak'] is int) ? m['streak'] as int : 0;
    lastActive = (m['lastActive'] ?? '').toString();
    touchStreak();
    notifyListeners();
  }

  void resetLocal() {
    profile = const UserProfile();
    roadmap = null;
    done.clear();
    chat.clear();
    streak = 0;
    lastActive = '';
    notifyListeners();
  }
}
