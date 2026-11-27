// Filters generated code out of coverage/lcov.info and enforces a minimum.
//
//   flutter test --coverage
//   dart run tool/coverage.dart            # requires 100%
//   dart run tool/coverage.dart --min=90
//
// Writes coverage/lcov.filtered.info (usable with genhtml / IDE plugins).
import 'dart:io';

const _excluded = ['/generated/', '.g.dart', '.freezed.dart', '.config.dart'];

void main(List<String> args) {
  final min = double.parse(
    args.firstWhere((a) => a.startsWith('--min='), orElse: () => '--min=100').substring(6),
  );

  final input = File('coverage/lcov.info');
  if (!input.existsSync()) {
    stderr.writeln('coverage/lcov.info not found. Run `flutter test --coverage` first.');
    exit(2);
  }

  final kept = StringBuffer();
  final missed = <String, List<int>>{};
  final perFile = <String, (int hit, int total)>{};
  var record = <String>[];

  for (final line in input.readAsLinesSync()) {
    record.add(line);
    if (line != 'end_of_record') continue;

    final file = record.first.substring(3);
    if (!_excluded.any(file.contains)) {
      kept.writeln(record.join('\n'));
      var hit = 0, total = 0;
      for (final da in record.where((l) => l.startsWith('DA:'))) {
        final parts = da.substring(3).split(',');
        total++;
        if (int.parse(parts[1]) > 0) {
          hit++;
        } else {
          missed.putIfAbsent(file, () => []).add(int.parse(parts[0]));
        }
      }
      perFile[file] = (hit, total);
    }
    record = [];
  }

  File('coverage/lcov.filtered.info').writeAsStringSync(kept.toString());

  // A file no test ever imports doesn't appear in lcov.info at all, so it
  // would silently be left out of the percentage. Count those as fully missed
  // unless they contain only directives (e.g. a library made of `part`s).
  final untested = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .map((f) => f.path)
      .where((path) => path.endsWith('.dart') && !_excluded.any(path.contains))
      .where((path) => !perFile.containsKey(path) && _hasCode(path))
      .toList();
  for (final path in untested) {
    perFile[path] = (0, 1);
    missed[path] = [];
  }

  final hit = perFile.values.fold(0, (sum, f) => sum + f.$1);
  final total = perFile.values.fold(0, (sum, f) => sum + f.$2);
  final percent = total == 0 ? 100.0 : hit * 100 / total;

  final files = perFile.keys.toList()..sort();
  for (final file in files) {
    final (h, t) = perFile[file]!;
    final mark = h == t ? '✓' : '✗';
    stdout.writeln('$mark ${(h * 100 / t).toStringAsFixed(1).padLeft(5)}%  $file'
        '${untested.contains(file) ? '  (not imported by any test)' : missed.containsKey(file) ? '  (missed: ${missed[file]!.join(', ')})' : ''}');
  }
  stdout.writeln('\nTotal: $hit/$total lines = ${percent.toStringAsFixed(2)}% (min $min%)');

  if (percent < min) exit(1);
}

bool _hasCode(String path) => File(path)
    .readAsLinesSync()
    .map((l) => l.trim())
    .any((l) => l.isNotEmpty && !RegExp(r'^(//|import |export |part |library)').hasMatch(l));
