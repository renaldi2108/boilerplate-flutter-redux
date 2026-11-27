import 'package:boilerplate/shared/core/base/failure.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('exposes message, status code and uses message as toString', () {
    const failure = Failure('Unauthorized', statusCode: 401);

    expect(failure.message, 'Unauthorized');
    expect(failure.statusCode, 401);
    expect(failure.toString(), 'Unauthorized');
    expect(failure, isA<Exception>());
  });
}
