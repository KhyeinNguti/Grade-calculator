// student_grade_calculator.dart
// ─────────────────────────────────────────────────────────────
// A simple Student Grade Calculator in Dart
// Run with:  dart run student_grade_calculator.dart
// ─────────────────────────────────────────────────────────────

import 'dart:io';

// ─────────────────────────────────────────────────────────────
// 1. ENUM — letter grades
// ─────────────────────────────────────────────────────────────
enum LetterGrade {
  a('A', 90),
  b('B', 75),
  c('C', 60),
  d('D', 50),
  f('F',  0);

  const LetterGrade(this.label, this.minScore);
  final String label;
  final int    minScore;

  static LetterGrade fromScore(double score) {
    return LetterGrade.values.firstWhere(
      (g) => score >= g.minScore,
      orElse: () => LetterGrade.f,
    );
  }

  bool get isPassing => this != LetterGrade.f;
}

// ─────────────────────────────────────────────────────────────
// 2. CLASS — one subject grade
// ─────────────────────────────────────────────────────────────
class Grade {
  final String subject;
  final double score;

  Grade(this.subject, this.score);

  LetterGrade get letter => LetterGrade.fromScore(score);

  @override
  String toString() =>
      '  ${subject.padRight(15)} ${score.toStringAsFixed(1).padLeft(5)}%  ->  ${letter.label}';
}

// ─────────────────────────────────────────────────────────────
// 3. CLASS — a student with a list of grades
// ─────────────────────────────────────────────────────────────
class Student {
  final String name;
  final List<Grade> grades = [];

  Student(this.name);

  void addGrade(Grade g) => grades.add(g);

  double get average {
    if (grades.isEmpty) return 0;
    return grades.fold(0.0, (sum, g) => sum + g.score) / grades.length;
  }

  LetterGrade get overallGrade => LetterGrade.fromScore(average);

  Grade? get best =>
      grades.isEmpty ? null : grades.reduce((a, b) => a.score >= b.score ? a : b);

  Grade? get worst =>
      grades.isEmpty ? null : grades.reduce((a, b) => a.score <= b.score ? a : b);

  List<Grade> get passingGrades => grades.where((g) => g.letter.isPassing).toList();
  List<Grade> get failingGrades => grades.where((g) => !g.letter.isPassing).toList();

  void printReport() {
    print('');
    print('===========================================');
    print('  REPORT CARD: $name');
    print('===========================================');
    if (grades.isEmpty) {
      print('  No grades recorded yet.');
    } else {
      print('  Subject           Score    Grade');
      print('  -----------------------------------');
      for (final g in grades) print(g);
      print('  -----------------------------------');
      print('  Average : ${average.toStringAsFixed(2)}%   Overall: ${overallGrade.label}');
      print('  Best    : ${best?.subject} (${best?.score.toStringAsFixed(1)}%)');
      print('  Worst   : ${worst?.subject} (${worst?.score.toStringAsFixed(1)}%)');
      print('  Status  : ${overallGrade.isPassing ? "PASSING" : "FAILING"}');
    }
    print('===========================================');
    print('');
  }
}

// ─────────────────────────────────────────────────────────────
// 4. INPUT HELPERS
// ─────────────────────────────────────────────────────────────
double askScore(String prompt) {
  while (true) {
    stdout.write(prompt);
    final input = stdin.readLineSync()?.trim() ?? '';
    final value = double.tryParse(input);
    if (value == null) {
      print('  Please enter a number.');
    } else if (value < 0 || value > 100) {
      print('  Score must be between 0 and 100.');
    } else {
      return value;
    }
  }
}

String askText(String prompt) {
  while (true) {
    stdout.write(prompt);
    final input = stdin.readLineSync()?.trim() ?? '';
    if (input.isEmpty) {
      print('  Cannot be empty.');
    } else {
      return input;
    }
  }
}

// ─────────────────────────────────────────────────────────────
// 5. MAIN
// ─────────────────────────────────────────────────────────────
void main() {
  print('');
  print('  Welcome to the Student Grade Calculator!');
  print('');

  final name    = askText('  Enter student name: ');
  final student = Student(name);

  print('  Hello, $name! Lets record your grades.\n');

  bool running = true;
  while (running) {
    print('----------------------------------');
    print(' MENU');
    print('----------------------------------');
    print(' 1. Add a subject grade');
    print(' 2. View report card');
    print(' 3. List all grades');
    print(' 0. Exit');
    print('----------------------------------');
    stdout.write(' Choice: ');

    final choice = stdin.readLineSync()?.trim() ?? '';
    print('');

    switch (choice) {
      case '1':
        final subject = askText('  Subject name : ');
        final score   = askScore('  Score (0-100): ');
        student.addGrade(Grade(subject, score));
        print('  Added: $subject - ${score.toStringAsFixed(1)}% (${LetterGrade.fromScore(score).label})\n');
      case '2':
        student.printReport();
      case '3':
        if (student.grades.isEmpty) {
          print('  No grades yet.\n');
        } else {
          for (final g in student.grades) print(g);
          print('');
        }
      case '0':
        student.printReport();
        print('  Goodbye, $name!\n');
        running = false;
      default:
        print('  Invalid option. Try again.\n');
    }
  }
}