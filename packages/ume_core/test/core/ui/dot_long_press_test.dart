import 'package:flutter/material.dart' hide FlutterLogo;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ume_core/core/plugin_manager.dart';
import 'package:ume_core/core/ui/root_widget.dart';
import 'package:ume_core/core/ui/toolbar_widget.dart';
import 'package:ume_core/util/flutter_logo.dart' as flutterLogo;

import '../../utils/mock_classes.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PluginManager.instance.registerAll([MockPluggable()]);
  });

  Widget app({VoidCallback? onLongPress}) => UMEWidget(
        enable: true,
        onLongPress: onLongPress,
        child: const MaterialApp(home: Scaffold(body: SizedBox.expand())),
      );

  testWidgets('long press on floating dot calls onLongPress',
      (tester) async {
    int calls = 0;
    await tester.pumpWidget(app(onLongPress: () => calls++));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    final dot = find.byType(flutterLogo.FlutterLogo).first;
    await tester.longPress(dot);
    await tester.pumpAndSettle();
    expect(calls, 1);
  });

  testWidgets('long press does not open the panel', (tester) async {
    await tester.pumpWidget(app(onLongPress: () {}));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    final dot = find.byType(flutterLogo.FlutterLogo).first;
    final gesture = await tester.startGesture(tester.getCenter(dot));
    await tester.pump(const Duration(milliseconds: 700));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.byType(ToolBarWidget), findsNothing);
  });

  testWidgets('tap still opens the panel when onLongPress is set',
      (tester) async {
    int calls = 0;
    await tester.pumpWidget(app(onLongPress: () => calls++));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    final dot = find.byType(flutterLogo.FlutterLogo).first;
    await tester.tap(dot);
    await tester.pumpAndSettle();
    expect(calls, 0);
    expect(find.byType(ToolBarWidget), findsOneWidget);
  });

  testWidgets('drag still moves dot when onLongPress is set',
      (tester) async {
    await tester.pumpWidget(app(onLongPress: () {}));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    final dot = find.byType(flutterLogo.FlutterLogo).first;
    final before = tester.getTopLeft(dot);
    await tester.drag(dot, const Offset(-200, -200));
    await tester.pumpAndSettle();
    final after = tester.getTopLeft(dot);
    expect(after, isNot(before));
  });
}
