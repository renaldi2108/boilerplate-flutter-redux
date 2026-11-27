// Non-const on purpose so the constructor counts as executed in coverage.
// ignore_for_file: prefer_const_constructors

import 'package:boilerplate/shared/core/base/usecase.dart';
import 'package:flutter_test/flutter_test.dart';

class DoubleUseCase extends UseCase<int, int> {
  @override
  Future<int> call(int params) async => params * 2;
}

void main() {
  test('UseCase is callable and NoParams is a value-less marker', () async {
    expect(await DoubleUseCase()(21), 42);
    expect(NoParams(), isA<NoParams>());
  });
}
