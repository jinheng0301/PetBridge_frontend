import 'dart:convert';

import 'package:home_widget/home_widget.dart';
import 'package:petbridge/features/widget/domain/widget_view.dart';

/// Where the widget's data goes. Tests use a fake.
abstract interface class WidgetSink {
  /// Stores [view] for the Android widget and asks it to redraw.
  Future<void> write(WidgetView view);

  /// Whether a PetBridge widget is on the home screen.
  Future<bool> anyInstalled();
}

/// The Android receiver, `widget/PetWidgetReceiver.kt`.
const petWidgetReceiver =
    'io.github.jinheng0301.petbridge.widget.PetWidgetReceiver';

/// The `home_widget` key the native widget reads.
const widgetViewKey = 'widget_view';

class HomeWidgetSink implements WidgetSink {
  const new();

  @override
  Future<void> write(WidgetView view) async {
    await HomeWidget.saveWidgetData<String>(
      widgetViewKey,
      jsonEncode(view.toJson()),
    );
    await HomeWidget.updateWidget(qualifiedAndroidName: petWidgetReceiver);
  }

  @override
  Future<bool> anyInstalled() async =>
      (await HomeWidget.getInstalledWidgets()).isNotEmpty;
}
