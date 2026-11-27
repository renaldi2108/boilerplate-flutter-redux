/// State of one request, held in the Redux store.
///
/// Value equality matters: `StoreConnector(distinct: true)` compares view
/// models with `==`, and a widget only rebuilds when its slice really changed.
sealed class BaseState<T> {
  const BaseState();
}

final class InitialState<T> extends BaseState<T> {
  const InitialState();

  @override
  bool operator ==(Object other) => other is InitialState<T>;

  @override
  int get hashCode => (InitialState).hashCode;
}

final class LoadingState<T> extends BaseState<T> {
  const LoadingState();

  @override
  bool operator ==(Object other) => other is LoadingState<T>;

  @override
  int get hashCode => (LoadingState).hashCode;
}

final class SuccessState<T> extends BaseState<T> {
  final T data;

  const SuccessState(this.data);

  @override
  bool operator ==(Object other) => other is SuccessState<T> && other.data == data;

  @override
  int get hashCode => Object.hash(SuccessState, data);
}

final class ErrorState<T> extends BaseState<T> {
  final String message;

  const ErrorState(this.message);

  @override
  bool operator ==(Object other) => other is ErrorState<T> && other.message == message;

  @override
  int get hashCode => Object.hash(ErrorState, message);
}
