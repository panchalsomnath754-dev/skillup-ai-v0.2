import '../models.dart';

/// Used when no AI key is configured, or when the AI call fails.
/// The app must always produce a usable roadmap.
class LocalRoadmap {
  static Roadmap build(UserProfile p) {
    final skill = p.skill.trim().isEmpty ? 'your skill' : p.skill.trim();
    final pack = _packFor(skill);
    final phases = <RoadmapPhase>[];
    for (var i = 0; i < pack.length; i++) {
      final ph = pack[i];
      final steps = <RoadmapStep>[];
      for (var j = 0; j < ph.steps.length; j++) {
        final s = ph.steps[j];
        steps.add(RoadmapStep(
          id: 'p${i}s$j',
          title: s.title,
          summary: s.summary,
          task: s.task,
          isProject: s.project,
        ));
      }
      phases.add(RoadmapPhase(title: ph.title, weeks: ph.weeks, steps: steps));
    }
    return Roadmap(skill: skill, phases: phases);
  }

  static List<_Phase> _packFor(String skill) {
    final s = skill.toLowerCase();
    if (s.contains('python')) return _python;
    if (s.contains('web') ||
        s.contains('front') ||
        s.contains('react') ||
        s.contains('html')) {
      return _web;
    }
    if (s.contains('flutter') || s.contains('mobile') || s.contains('android')) {
      return _flutter;
    }
    return _generic;
  }
}

class _Step {
  final String title;
  final String summary;
  final String task;
  final bool project;
  const _Step(this.title, this.summary, this.task, {this.project = false});
}

class _Phase {
  final String title;
  final String weeks;
  final List<_Step> steps;
  const _Phase(this.title, this.weeks, this.steps);
}

const _python = <_Phase>[
  _Phase('Foundations', 'Week 1-2', [
    _Step('Set up Python and run your first script', 'Install Python, VS Code and run hello world',
        'Install Python 3 and VS Code. Write a file that prints your name and run it in the terminal. Goal: you can create and run a .py file without help.'),
    _Step('Variables, types and strings', 'Numbers, text, lists and how to use them',
        'Learn int, float, str, list and dict. Write 10 tiny programs: age calculator, name formatter, shopping list. Type them yourself.'),
    _Step('If, loops and functions', 'Make your code decide and repeat',
        'Write a program that checks if a number is prime using a loop, then move that logic into a function with an argument and a return value.'),
  ]),
  _Phase('Core skills', 'Week 3-5', [
    _Step('Files, errors and modules', 'Read/write files, handle crashes',
        'Read a text file, count word frequency, write the result to a new file. Wrap the file open in try/except so a missing file does not crash.'),
    _Step('Lists, dicts and comprehensions', 'Work with real data shapes',
        'Take a list of dicts (students with marks), sort by marks, filter toppers, and build a summary dict.'),
    _Step('Classes and objects', 'Model things with classes',
        'Build a BankAccount class with deposit, withdraw and balance, raising an error on overdraw.'),
  ]),
  _Phase('Build real projects', 'Week 6-8', [
    _Step('Project 1 - Expense tracker (CLI)', 'Save data between runs',
        'Store expenses in a JSON file. Add, list and total them from a menu. This is your first complete, usable program.',
        project: true),
    _Step('Project 2 - API plus charts', 'Call the internet, draw a chart',
        'Use requests to fetch a public API, save the data, then plot it with matplotlib.',
        project: true),
    _Step('Clean code and Git', 'Make it readable and versioned',
        'Split your project into modules, add a README, and push it to GitHub with meaningful commits.'),
  ]),
  _Phase('Get job-ready', 'Week 9-12', [
    _Step('Data handling with pandas', 'The skill most jobs ask for',
        'Load a CSV with pandas, clean missing values, group and summarise, and export the result.'),
    _Step('Portfolio and README', 'Show, do not tell',
        'Publish 2 projects on GitHub with screenshots and a clear README: problem, how to run, what you learned.'),
    _Step('Apply and interview', 'Turn practice into offers',
        'Write a one-page resume around your projects, list 10 companies, apply to 5 this week.'),
  ]),
];

const _web = <_Phase>[
  _Phase('Foundations', 'Week 1-2', [
    _Step('HTML structure', 'Tags, forms, semantic layout',
        'Build a personal profile page with headings, an image, a form and a footer. No CSS yet.'),
    _Step('CSS layout', 'Flexbox, spacing, colours',
        'Style the profile page: a card layout, a two-column section with flexbox, and a colour system with 3 shades.'),
    _Step('Responsive design', 'Look right on a phone',
        'Add media queries so your page works at 360px and at 1200px.'),
  ]),
  _Phase('Core skills', 'Week 3-5', [
    _Step('JavaScript basics', 'Variables, functions, DOM',
        'Make a to-do list that adds and deletes items in the page. Use addEventListener and createElement.'),
    _Step('Fetch and APIs', 'Load real data',
        'Build a weather or movie search using fetch, async/await and error handling.'),
    _Step('Git and deployment', 'Put it online',
        'Push to GitHub and deploy on Netlify or Vercel. You now have a live link to share.'),
  ]),
  _Phase('Build real projects', 'Week 6-8', [
    _Step('Project 1 - Dashboard UI', 'A real-looking app screen',
        'Build a responsive dashboard with a sidebar, stat cards and a data table using CSS grid.',
        project: true),
    _Step('Project 2 - React app', 'Components and state',
        'Rebuild the to-do list in React with components and useState.',
        project: true),
    _Step('Polish and accessibility', 'Details that get you hired',
        'Add keyboard focus states, alt text, loading states and empty states.'),
  ]),
  _Phase('Get job-ready', 'Week 9-12', [
    _Step('Portfolio site', 'One link that sells you',
        'Build a portfolio page listing 3 projects with live links and screenshots.'),
    _Step('Interview questions', 'Explain your own code',
        'Prepare answers on flexbox vs grid, event handling, and how you debug a broken layout.'),
    _Step('Apply widely', 'Volume with quality',
        'Apply to 5 frontend roles a week, and ask for feedback on every rejection.'),
  ]),
];

const _flutter = <_Phase>[
  _Phase('Foundations', 'Week 1-2', [
    _Step('Install and run', 'Flutter SDK, emulator, first app',
        'Install Flutter, run the counter app on an emulator, and change the UI. Learn hot reload.'),
    _Step('Widgets and layout', 'Rows, columns, containers',
        'Rebuild a login screen using Column, Padding, Container and Expanded.'),
    _Step('State basics', 'setState and forms',
        'Build a form with validation that shows entered values after submit using setState.'),
  ]),
  _Phase('Core skills', 'Week 3-5', [
    _Step('Navigation and lists', 'Multiple screens',
        'Build a 3-screen app: list, detail, settings. Pass data between them.'),
    _Step('Async and APIs', 'Load data from the internet',
        'Fetch JSON with http, show a loading spinner, handle errors, render with ListView.builder.'),
    _Step('Firebase setup', 'Auth and Firestore',
        'Add firebase_core and firebase_auth, sign in with email, and store one document per user.'),
  ]),
  _Phase('Build real projects', 'Week 6-8', [
    _Step('Project 1 - Habit tracker', 'Local storage plus nice UI',
        'A habit app with a daily check-off, a streak counter and data saved locally.',
        project: true),
    _Step('Project 2 - Cloud app', 'Full backend',
        'A notes app with Firebase Auth, Firestore and offline support. Publish it as an APK.',
        project: true),
    _Step('Design polish', 'Make it feel native',
        'Add a proper theme, dark mode, safe areas and smooth page transitions.'),
  ]),
  _Phase('Get job-ready', 'Week 9-12', [
    _Step('Publish on Play Store', 'Ship something real',
        'Create a developer account, sign the APK, and publish one app with screenshots.'),
    _Step('Portfolio and code review', 'Show your structure',
        'Put both apps on GitHub with a README, folder structure explanation and a GIF demo.'),
    _Step('Interview prep', 'Flutter specifics',
        'Prepare answers on stateless vs stateful widgets, keys, and state management.'),
  ]),
];

const _generic = <_Phase>[
  _Phase('Foundations', 'Week 1-2', [
    _Step('Understand the landscape', 'What this skill is and where it is used',
        'Spend 2 hours mapping the field: what people actually do with this skill, which roles use it, and what tools are standard. Write half a page in your own words.'),
    _Step('Set up your tools', 'Get the basics working',
        'Install or sign up for the standard tool and complete one tiny task end to end.'),
    _Step('Learn the core vocabulary', 'Speak the language',
        'List 20 terms people in this field use daily and write a one-line definition for each.'),
  ]),
  _Phase('Core skills', 'Week 3-5', [
    _Step('Practise the fundamentals daily', '30 focused minutes',
        'Pick the 3 most used techniques and practise them daily for two weeks. Keep a short log.'),
    _Step('Follow one structured course', 'Depth over random videos',
        'Choose ONE course and finish it before starting another. Redo every exercise yourself.'),
    _Step('Copy a real example', 'Reverse-engineer quality work',
        'Find one strong example of work in this field and rebuild it yourself. Compare honestly.'),
  ]),
  _Phase('Build real projects', 'Week 6-8', [
    _Step('Project 1 - small and finished', 'Done beats perfect',
        'Build the smallest complete version of something real. Finish it, even if it is simple.',
        project: true),
    _Step('Project 2 - with a real user', 'Feedback changes everything',
        'Make something one other person actually uses or reviews. Write down their 3 main comments.',
        project: true),
    _Step('Document your work', 'Proof you can show',
        'Write up what you built, what you learned and what you would do differently.'),
  ]),
  _Phase('Get job-ready', 'Week 9-12', [
    _Step('Build your proof page', 'One link',
        'Collect your 2 projects with screenshots into one page you can send to anyone.'),
    _Step('Practise explaining it', 'Interviews are storytelling',
        'Prepare 5 answers: what you can do, a finished project, a problem you solved, why this field, what next.'),
    _Step('Apply and ask for feedback', 'Iterate like a product',
        'Apply to 5 relevant openings this week and ask every rejection for one line of feedback.'),
  ]),
];

class LocalMentor {
  static String reply(String question, String skill, int streak) {
    final q = question.toLowerCase();
    if (q.contains('project') || q.contains('portfolio')) {
      return 'Build small and finish it. Keep it to one clear feature, put it on GitHub, and write 5 lines on what it does and what you learned.';
    }
    if (q.contains('stuck') || q.contains('confus') || q.contains('hard') || q.contains('give up')) {
      return 'That usually means the jump was too big, not that you are bad at this. Go one step back, redo the last small exercise with the tutorial closed, and give it 30 minutes.';
    }
    if (q.contains('time') || q.contains('busy') || q.contains('consistent') || q.contains('habit')) {
      return 'Block 45 minutes on 5 days rather than one long session, at the same time daily. Streaks beat marathons - you are on day $streak.';
    }
    if (q.contains('job') || q.contains('interview') || q.contains('resume') || q.contains('salary')) {
      return 'For your first role: two finished projects, a one-page resume, and 5 applications a week. Volume plus a clear portfolio is what moves the needle.';
    }
    return 'Break it into the smallest next action you can finish today, do it, then tell me what happened. For $skill, the order that works is: fundamentals, one course, two projects, then apply.';
  }
}
