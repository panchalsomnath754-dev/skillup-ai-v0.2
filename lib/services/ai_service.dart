import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config.dart';
import '../models.dart';
import 'local_fallback.dart';

/// Talks to any OpenAI-compatible chat-completions endpoint
/// (Sarvam, OpenAI, Groq, an on-prem gateway, ...).
/// Every call has a local fallback, so the app never blocks on the network.
class AiService {
  static const _timeout = Duration(seconds: 45);

  static Future<Roadmap> generateRoadmap(UserProfile p) async {
    if (!AppConfig.aiEnabled) return LocalRoadmap.build(p);

    final system =
        'You are a career coach for Indian students and beginners. You return ONLY valid JSON.';
    final user = '''
Build a 12-step learning roadmap for someone who wants to learn "${p.skill}".
Starting level: ${p.level.isEmpty ? 'absolute beginner' : p.level}.
Time available: ${p.hoursPerWeek} hours per week.
Goal: ${p.goal}.

Rules:
- Exactly 4 phases: Foundations (Week 1-2), Core skills (Week 3-5), Build real projects (Week 6-8), Get job-ready (Week 9-12).
- Exactly 3 steps per phase.
- Each step must be a concrete action a beginner can finish in a few hours.
- Steps in phase 3 and 4 must include 2 real portfolio projects.

Return JSON only, in this exact shape:
{"skill":"...","phases":[{"title":"...","weeks":"...","steps":[{"id":"p0s0","title":"...","summary":"one short line","task":"2-3 sentences of exactly what to do","isProject":false}]}]}
''';

    try {
      final raw = await _chat(system: system, user: user, jsonMode: true);
      final map = _extractJson(raw);
      final roadmap = Roadmap.fromJson(map);
      if (roadmap.phases.isEmpty) throw const FormatException('empty roadmap');
      return roadmap;
    } catch (e) {
      debugPrint('AI roadmap failed, using local roadmap: $e');
      return LocalRoadmap.build(p);
    }
  }

  static Future<String> mentorReply({
    required String question,
    required UserProfile profile,
    Roadmap? roadmap,
  }) async {
    if (!AppConfig.aiEnabled) {
      return LocalMentor.reply(question, profile.skill, 1);
    }
    final next = roadmap?.allSteps
        .where((s) => s.id.isNotEmpty)
        .map((s) => s.title)
        .take(3)
        .join(', ');
    final system =
        'You are a warm, practical career mentor for beginners in India. '
        'Answer in under 90 words. Be specific and encouraging. No emojis.';
    final user = 'Skill being learned: ${profile.skill}. '
        'Level: ${profile.level}. Goal: ${profile.goal}. '
        'Next steps in the roadmap: ${next ?? "not started"}. '
        'Question: $question';

    try {
      return await _chat(system: system, user: user, jsonMode: false);
    } catch (e) {
      debugPrint('AI mentor failed, using local reply: $e');
      return LocalMentor.reply(question, profile.skill, 1);
    }
  }

  static Future<String> _chat({
    required String system,
    required String user,
    required bool jsonMode,
  }) async {
    final body = <String, dynamic>{
      'model': AppConfig.aiModel,
      'temperature': 0.4,
      'messages': [
        {'role': 'system', 'content': system},
        {'role': 'user', 'content': user},
      ],
      if (jsonMode) 'response_format': {'type': 'json_object'},
    };

    final res = await http
        .post(
          Uri.parse(AppConfig.aiBaseUrl),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${AppConfig.aiApiKey}',
          },
          body: jsonEncode(body),
        )
        .timeout(_timeout);

    if (res.statusCode != 200) {
      throw Exception('AI ${res.statusCode}: ${res.body}');
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final choices = data['choices'];
    if (choices is! List || choices.isEmpty) {
      throw Exception('AI response had no choices');
    }
    final message = (choices.first as Map)['message'];
    final content = message is Map ? message['content'] : null;
    if (content is! String || content.trim().isEmpty) {
      throw Exception('AI response had no content');
    }
    return content;
  }

  /// The model sometimes wraps JSON in prose or code fences.
  static Map<String, dynamic> _extractJson(String raw) {
    final start = raw.indexOf('{');
    final end = raw.lastIndexOf('}');
    if (start < 0 || end <= start) throw const FormatException('no json');
    return jsonDecode(raw.substring(start, end + 1)) as Map<String, dynamic>;
  }
}
