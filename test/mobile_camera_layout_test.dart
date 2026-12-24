import 'package:finance_frontend/layouts/app_shell.dart';
import 'package:finance_frontend/providers/socket_provider.dart';
import 'package:finance_frontend/routes/route_names.dart';
import 'package:finance_frontend/screens/scanner/barcode_scanner_screen.dart';
import 'package:finance_frontend/screens/scanner/receipt_camera_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (width, inset) in [(320.0, 0.0), (360.0, 24.0), (430.0, 54.0)]) {
    testWidgets('Toolbar at width $width with top inset $inset', (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 800);
      tester.view.padding = FakeViewPadding(top: inset);
      addTearDown(tester.view.reset);
      for (final route in [RouteNames.dashboard, RouteNames.barcodeScanner]) {
        await tester.pumpWidget(ProviderScope(
          overrides: [socketProvider.overrideWith((ref) => SocketNotifier(ref))],
          child: MaterialApp(
            home: AppShell(
              currentRoute: route,
              child: const SizedBox.expand(key: Key('body')),
            ),
          ),
        ));
        await tester.pumpAndSettle();
        final icon = route == RouteNames.dashboard
            ? Icons.menu_rounded : Icons.arrow_back_ios_new_rounded;
        expect(tester.getCenter(find.byIcon(icon)).dy, closeTo(inset + 30, 1));
        expect(tester.getTopLeft(find.byKey(const Key('body'))).dy, inset + 60);
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('Denied camera can retry, open settings or use manual entry', (tester) async {
    const channel = MethodChannel('flutter.baseflow.com/permissions/methods');
    final messenger = tester.binding.defaultBinaryMessenger;
    var requests = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'requestPermissions') {
        requests++;
        return <int, int>{1: requests == 1 ? 0 : 4};
      }
      return 0;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(home: Scaffold(body: BarcodeScannerScreen())),
    ));
    await tester.pumpAndSettle();
    expect(requests, 1);
    await tester.tap(find.text('Retry Camera'));
    await tester.pumpAndSettle();
    expect(find.text('Open Settings'), findsOneWidget);
    final manual = find.text('Enter Barcode Manually');
    await tester.ensureVisible(manual);
    await tester.tap(manual);
    await tester.pumpAndSettle();
    expect(find.text('Manual Barcode Entry'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets('Scanner retries failed startup and releases on pause', (tester) async {
    const permission = MethodChannel('flutter.baseflow.com/permissions/methods');
    const scanner = MethodChannel('dev.steenbakker.mobile_scanner/scanner/method');
    const orientation = MethodChannel('dev.steenbakker.mobile_scanner/scanner/deviceOrientation');
    const diagnostics = MethodChannel('finance_tracker/camera');
    const events = MethodChannel('dev.steenbakker.mobile_scanner/scanner/event');
    final messenger = tester.binding.defaultBinaryMessenger;
    var starts = 0;
    var stops = 0;
    messenger.setMockMethodCallHandler(permission, (_) async => 1);
    messenger.setMockMethodCallHandler(orientation, (_) async => null);
    messenger.setMockMethodCallHandler(diagnostics, (_) async => null);
    messenger.setMockMethodCallHandler(events, (_) async => null);
    messenger.setMockMethodCallHandler(scanner, (call) async {
      if (call.method == 'state') return 1;
      if (call.method == 'request') return true;
      // The plugin issues an extra forced stop before every debug-mode mount.
      if (call.method == 'stop' && call.arguments['force'] != true) stops++;
      if (call.method == 'start') {
        starts++;
        if (starts == 1) throw PlatformException(code: 'camera_busy');
        return {
          'textureId': 1,
          'cameraDirection': 1,
          'handlesCropAndRotation': true,
          'naturalDeviceOrientation': 'PORTRAIT_UP',
          'sensorOrientation': 90,
          'numberOfCameras': 2,
          'size': {'width': 1280.0, 'height': 720.0},
        };
      }
      return null;
    });
    addTearDown(() {
      for (final channel in [permission, scanner, events, orientation, diagnostics]) {
        messenger.setMockMethodCallHandler(channel, null);
      }
    });
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(home: Scaffold(body: BarcodeScannerScreen())),
    ));
    await tester.pumpAndSettle();
    expect(starts, 1);
    await tester.tap(find.text('Retry Camera'));
    await tester.pumpAndSettle();
    expect(starts, 2);
    expect(find.byType(Texture), findsOneWidget);
    final beforePause = stops;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(stops, beforePause + 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(starts, 3);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(stops, beforePause + 2);
    for (var cycle = 0; cycle < 3; cycle++) {
      final previousStarts = starts;
      final previousStops = stops;
      await tester.pumpWidget(const ProviderScope(
        child: MaterialApp(home: Scaffold(body: BarcodeScannerScreen())),
      ));
      await tester.pumpAndSettle();
      expect(starts, previousStarts + 1);
      await tester.pumpWidget(const ProviderScope(
        child: MaterialApp(home: Scaffold(body: ReceiptCameraScreen())),
      ));
      await tester.pumpAndSettle();
      expect(stops, previousStops + 1);
      expect(find.text('Capture with Camera'), findsOneWidget);
    }
  });

  testWidgets('Receipt permission denial leaves gallery available', (tester) async {
    const channel = MethodChannel('flutter.baseflow.com/permissions/methods');
    final messenger = tester.binding.defaultBinaryMessenger;
    var requests = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'requestPermissions') {
        requests++;
        return <int, int>{1: 4};
      }
      return 0;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(home: Scaffold(body: ReceiptCameraScreen())),
    ));
    await tester.tap(find.text('Capture with Camera'));
    await tester.pumpAndSettle();
    expect(requests, 1);
    expect(find.text('Open Settings'), findsOneWidget);
    final gallery = find.widgetWithText(OutlinedButton, 'Choose from Gallery');
    expect(tester.widget<OutlinedButton>(gallery).onPressed, isNotNull);
  });
}
