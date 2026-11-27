import 'package:boilerplate/shared/core/base/state.dart';
import 'package:flutter_test/flutter_test.dart';

String describe(BaseState<int> state) => switch (state) {
      InitialState() => 'initial',
      LoadingState() => 'loading',
      SuccessState(:final data) => 'success $data',
      ErrorState(:final message) => 'error $message',
    };

void main() {
  // Non-const on purpose: const instances are canonicalised at compile time,
  // which would hide a missing ==, and would not count as executed lines.
  // ignore_for_file: prefer_const_constructors

  test('every variant is exhaustively matchable', () {
    expect(describe(InitialState<int>()), 'initial');
    expect(describe(LoadingState<int>()), 'loading');
    expect(describe(SuccessState<int>(7)), 'success 7');
    expect(describe(ErrorState<int>('boom')), 'error boom');
  });

  test('variants compare by value, so distinct view models skip rebuilds', () {
    expect(InitialState<int>(), InitialState<int>());
    expect(LoadingState<int>(), LoadingState<int>());
    expect(SuccessState<int>(1), SuccessState<int>(1));
    expect(ErrorState<int>('x'), ErrorState<int>('x'));

    expect(SuccessState<int>(1), isNot(SuccessState<int>(2)));
    expect(ErrorState<int>('x'), isNot(ErrorState<int>('y')));
    expect(InitialState<int>(), isNot(LoadingState<int>()));
  });

  test('equal values have equal hash codes', () {
    final pairs = [
      (InitialState<int>(), InitialState<int>()),
      (LoadingState<int>(), LoadingState<int>()),
      (SuccessState<int>(1), SuccessState<int>(1)),
      (ErrorState<int>('x'), ErrorState<int>('x')),
    ];
    for (final (a, b) in pairs) {
      expect(a.hashCode, b.hashCode, reason: '$a');
    }
  });
}
