import 'package:alice/alice.dart';
import 'package:alice/model/alice_configuration.dart';
import 'package:alice_dio/alice_dio_adapter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class AppAlice {
  final Alice alice;
  final AliceDioAdapter dioAdapter = AliceDioAdapter();

  AppAlice(GlobalKey<NavigatorState> navigatorKey)
      : alice = Alice(
          configuration: AliceConfiguration(
            showNotification: false,
            showInspectorOnShake: kDebugMode,
            showShareButton: kDebugMode,
            navigatorKey: navigatorKey,
          ),
        ) {
    alice.addAdapter(dioAdapter);
  }

  void showInspector() => alice.showInspector();
}
