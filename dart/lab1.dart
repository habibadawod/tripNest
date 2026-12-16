// Lab 1 - Dart basics
// Run it with:  dart run lab1.dart

// Lab 1 Task 2.2 - enum
enum Environment { development, staging, production }

// Lab 1 Task 2.4 - compile-time constant
const double MAX_RATIO = 0.85;

// Lab 1 Task 3.1
bool isEven(int n) {
  return n % 2 == 0;
}

// Lab 1 Task 3.2 - named params + arrow syntax
String greetUser({required String name, String title = "User"}) =>
    "Hello, $title $name!";

// Lab 1 Task 3.3 - if / else
void grading(int score) {
  if (score >= 50) {
    print('Passed');
  } else {
    print('Failed');
  }
}

void main() {
  // Lab 1 Task 2.1 - four variables
  String name = 'Wanderly';
  int year = 2026;
  double version = 1.0;
  bool isStable = true;

  // Lab 1 Task 2.3 - emoji from Runes
  Runes architecturalRune = Runes('\u{1F3D7}');
  String badgeString = String.fromCharCodes(architecturalRune);

  // Lab 1 Task 2.4 - runtime multi-line String
  final String SYSTEM_CODE = '''
Line 1: build system
Line 2: running on Dart
Line 3: version 1.0''';

  // Lab 1 Task 2.5 - Set removes duplicates
  Set<int> weights = {10, 20, 20, 30, 30};

  // Lab 1 Task 2.6 - Map
  Map<String, dynamic> pipelineConfig = {
    "env": Environment.production,
    "ratio": MAX_RATIO,
    "badge": badgeString,
    "node_weights": weights.toList(),
  };

  // Lab 1 Task 2.7 - print everything
  print('name: $name');
  print('year: $year');
  print('version: $version');
  print('isStable: $isStable');
  print('badge: $badgeString');
  print('MAX_RATIO: $MAX_RATIO');
  print('SYSTEM_CODE:\n$SYSTEM_CODE');
  print('weights: $weights');
  print('pipelineConfig: $pipelineConfig');
  for (int w in pipelineConfig['node_weights']) {
    print(w);
  }

  // Lab 1 Task 3 - test the functions
  print(isEven(4)); // true
  print(isEven(7)); // false
  print(greetUser(name: 'Mona'));
  print(greetUser(name: 'Mona', title: 'Eng.'));
  grading(75);
  grading(30);
}
