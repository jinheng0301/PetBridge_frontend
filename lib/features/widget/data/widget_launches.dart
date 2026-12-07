import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

/// Taps on the home screen widget (it opens the app with a
/// `petbridge://widget?room=…` URI). Tests use a fake.
abstract interface class WidgetLaunches {
  /// The widget tap that started the app, if any.
  Future<Uri?> initial();

  /// Widget taps while the app is running.
  Stream<Uri> get clicks;
}

class HomeWidgetLaunches implements WidgetLaunches {
  const new();

  @override
  Future<Uri?> initial() async {
    try {
      return await HomeWidget.initiallyLaunchedFromHomeWidget();
    } on Object {
      return null;
    }
  }

  @override
  Stream<Uri> get clicks =>
      HomeWidget.widgetClicked.where((u) => u != null).cast<Uri>();
}

final widgetLaunchesProvider = Provider<WidgetLaunches>(
  (ref) => const HomeWidgetLaunches(),
);
