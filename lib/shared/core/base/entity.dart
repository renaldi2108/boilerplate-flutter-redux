class BaseEntity<T> {
  int? code;
  String? status;
  T? data;
  String? error;

  BaseEntity({this.code, this.status, this.data, this.error});

  factory BaseEntity.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic) fromJsonT,
  ) =>
      BaseEntity(
        code: json['code'],
        status: json['status'],
        data: json['data'] != null ? fromJsonT(json['data']) : null,
        error: json['error'],
      );
}
