import 'package:flutter/gestures.dart';
import 'package:floscilloscope/floscilloscope.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('SimpleOscilloscope Widget Tests', () {
    late OscilloscopeAxisChartData testData;

    setUp(() {
      testData = OscilloscopeAxisChartData(
        dataPoints: [
          [
            const OscilloscopePoint(0, 0),
            const OscilloscopePoint(1, 1),
            const OscilloscopePoint(2, 0.5),
          ],
        ],
        horizontalAxisLabel: 'Time',
        verticalAxisLabel: 'Voltage',
        horizontalAxisUnit: 's',
        verticalAxisUnit: 'V',
        threshold: 1.0,
      );
    });

    testWidgets('should render SimpleOscilloscope widget', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SimpleOscilloscope(oscilloscopeAxisChartData: testData),
          ),
        ),
      );

      expect(find.byType(SimpleOscilloscope), findsOneWidget);
    });

    testWidgets('should display threshold slider when active', (
      WidgetTester tester,
    ) async {
      final dataWithActiveSlider = OscilloscopeAxisChartData(
        dataPoints: testData.dataPoints,
        horizontalAxisLabel: testData.horizontalAxisLabel,
        verticalAxisLabel: testData.verticalAxisLabel,
        horizontalAxisUnit: testData.horizontalAxisUnit,
        verticalAxisUnit: testData.verticalAxisUnit,
        threshold: 1.0,
        isThresholdSliderActive: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SimpleOscilloscope(
              oscilloscopeAxisChartData: dataWithActiveSlider,
            ),
          ),
        ),
      );

      // Widget should render without errors when slider is active
      expect(find.byType(SimpleOscilloscope), findsOneWidget);

      // Pump a frame to ensure all widgets are built
      await tester.pump();
    });

    testWidgets('should handle threshold value updates', (
      WidgetTester tester,
    ) async {
      final dataWithCallback = OscilloscopeAxisChartData(
        dataPoints: testData.dataPoints,
        horizontalAxisLabel: testData.horizontalAxisLabel,
        verticalAxisLabel: testData.verticalAxisLabel,
        horizontalAxisUnit: testData.horizontalAxisUnit,
        verticalAxisUnit: testData.verticalAxisUnit,
        threshold: 1.0,
        onThresholdValueChanged: (value) => {}, // Test callback is set
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SimpleOscilloscope(
              oscilloscopeAxisChartData: dataWithCallback,
            ),
          ),
        ),
      );

      // Widget should render without errors
      expect(find.byType(SimpleOscilloscope), findsOneWidget);
    });

    testWidgets('should handle empty data points', (WidgetTester tester) async {
      final emptyData = OscilloscopeAxisChartData(
        dataPoints: <List<OscilloscopePoint>>[],
        horizontalAxisLabel: 'Time',
        verticalAxisLabel: 'Voltage',
        horizontalAxisUnit: 's',
        verticalAxisUnit: 'V',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SimpleOscilloscope(oscilloscopeAxisChartData: emptyData),
          ),
        ),
      );

      expect(find.byType(SimpleOscilloscope), findsOneWidget);
    });

    testWidgets('should handle multiple data series', (
      WidgetTester tester,
    ) async {
      final multiSeriesData = OscilloscopeAxisChartData(
        dataPoints: [
          [const OscilloscopePoint(0, 0), const OscilloscopePoint(1, 1)],
          [const OscilloscopePoint(0, 1), const OscilloscopePoint(1, 2)],
        ],
        horizontalAxisLabel: 'Time',
        verticalAxisLabel: 'Voltage',
        horizontalAxisUnit: 's',
        verticalAxisUnit: 'V',
        colors: [Colors.blue, Colors.red],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SimpleOscilloscope(
              oscilloscopeAxisChartData: multiSeriesData,
            ),
          ),
        ),
      );

      expect(find.byType(SimpleOscilloscope), findsOneWidget);
    });

    testWidgets(
      'threshold slider drag-end without a callback reverts to the prop threshold',
      (WidgetTester tester) async {
        final key = GlobalKey<SimpleOscilloscopeState>();
        final data = OscilloscopeAxisChartData(
          dataPoints: testData.dataPoints,
          horizontalAxisLabel: testData.horizontalAxisLabel,
          verticalAxisLabel: testData.verticalAxisLabel,
          horizontalAxisUnit: testData.horizontalAxisUnit,
          verticalAxisUnit: testData.verticalAxisUnit,
          threshold: 2.0,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SimpleOscilloscope(
                key: key,
                oscilloscopeAxisChartData: data,
              ),
            ),
          ),
        );

        final slider = tester.widget<ThresholdSlider>(
          find.byType(ThresholdSlider),
        );
        slider.onChangeEnd(4.5);
        await tester.pump();

        expect(key.currentState!.currentThresholdValue, 2.0);
      },
    );

    testWidgets(
      'threshold slider drag-end with a callback commits the value and invokes the callback',
      (WidgetTester tester) async {
        final key = GlobalKey<SimpleOscilloscopeState>();
        double? receivedValue;
        final data = OscilloscopeAxisChartData(
          dataPoints: testData.dataPoints,
          horizontalAxisLabel: testData.horizontalAxisLabel,
          verticalAxisLabel: testData.verticalAxisLabel,
          horizontalAxisUnit: testData.horizontalAxisUnit,
          verticalAxisUnit: testData.verticalAxisUnit,
          threshold: 2.0,
          onThresholdValueChanged: (value) => receivedValue = value,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SimpleOscilloscope(
                key: key,
                oscilloscopeAxisChartData: data,
              ),
            ),
          ),
        );

        final slider = tester.widget<ThresholdSlider>(
          find.byType(ThresholdSlider),
        );
        slider.onChangeEnd(4.5);
        await tester.pump();

        expect(key.currentState!.currentThresholdValue, 4.5);
        expect(receivedValue, 4.5);
      },
    );

    testWidgets('should handle extra plot lines', (WidgetTester tester) async {
      final dataWithExtraLines = OscilloscopeAxisChartData(
        dataPoints: testData.dataPoints,
        horizontalAxisLabel: testData.horizontalAxisLabel,
        verticalAxisLabel: testData.verticalAxisLabel,
        horizontalAxisUnit: testData.horizontalAxisUnit,
        verticalAxisUnit: testData.verticalAxisUnit,
        extraPlotLines: {1.5: Colors.grey, 2.5: Colors.black},
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SimpleOscilloscope(
              oscilloscopeAxisChartData: dataWithExtraLines,
            ),
          ),
        ),
      );

      expect(find.byType(SimpleOscilloscope), findsOneWidget);
    });

    testWidgets('threshold resets to the new prop value on didUpdateWidget', (
      WidgetTester tester,
    ) async {
      final key = GlobalKey<SimpleOscilloscopeState>();
      var data = OscilloscopeAxisChartData(
        dataPoints: testData.dataPoints,
        horizontalAxisLabel: testData.horizontalAxisLabel,
        verticalAxisLabel: testData.verticalAxisLabel,
        horizontalAxisUnit: testData.horizontalAxisUnit,
        verticalAxisUnit: testData.verticalAxisUnit,
        threshold: 2.0,
        onThresholdValueChanged: (_) {},
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SimpleOscilloscope(key: key, oscilloscopeAxisChartData: data),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final slider = tester.widget<ThresholdSlider>(
        find.byType(ThresholdSlider),
      );
      slider.onChangeEnd(4.5);
      await tester.pump();
      expect(key.currentState!.currentThresholdValue, 4.5);

      data = OscilloscopeAxisChartData(
        dataPoints: testData.dataPoints,
        horizontalAxisLabel: testData.horizontalAxisLabel,
        verticalAxisLabel: testData.verticalAxisLabel,
        horizontalAxisUnit: testData.horizontalAxisUnit,
        verticalAxisUnit: testData.verticalAxisUnit,
        threshold: 6.0,
        onThresholdValueChanged: (_) {},
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SimpleOscilloscope(key: key, oscilloscopeAxisChartData: data),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(key.currentState!.currentThresholdValue, 6.0);
    });

    testWidgets(
      'dialog Update button reverts to prop threshold without callback',
      (WidgetTester tester) async {
        final key = GlobalKey<SimpleOscilloscopeState>();
        final data = OscilloscopeAxisChartData(
          dataPoints: testData.dataPoints,
          horizontalAxisLabel: testData.horizontalAxisLabel,
          verticalAxisLabel: testData.verticalAxisLabel,
          horizontalAxisUnit: testData.horizontalAxisUnit,
          verticalAxisUnit: testData.verticalAxisUnit,
          threshold: 2.0,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SimpleOscilloscope(
                key: key,
                oscilloscopeAxisChartData: data,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        tester
            .widget<ThresholdSlider>(find.byType(ThresholdSlider))
            .onDoubleTap
            ?.call();
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextFormField), '4.5');
        await tester.tap(find.widgetWithText(TextButton, 'Update'));
        await tester.pumpAndSettle();

        expect(key.currentState!.currentThresholdValue, 2.0);
      },
    );

    testWidgets('dialog Update button with callback commits the value', (
      WidgetTester tester,
    ) async {
      final key = GlobalKey<SimpleOscilloscopeState>();
      double? receivedValue;
      final data = OscilloscopeAxisChartData(
        dataPoints: testData.dataPoints,
        horizontalAxisLabel: testData.horizontalAxisLabel,
        verticalAxisLabel: testData.verticalAxisLabel,
        horizontalAxisUnit: testData.horizontalAxisUnit,
        verticalAxisUnit: testData.verticalAxisUnit,
        threshold: 2.0,
        onThresholdValueChanged: (value) => receivedValue = value,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SimpleOscilloscope(key: key, oscilloscopeAxisChartData: data),
          ),
        ),
      );
      await tester.pumpAndSettle();

      tester
          .widget<ThresholdSlider>(find.byType(ThresholdSlider))
          .onDoubleTap
          ?.call();
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField), '4.5');
      await tester.tap(find.widgetWithText(TextButton, 'Update'));
      await tester.pumpAndSettle();

      expect(key.currentState!.currentThresholdValue, 4.5);
      expect(receivedValue, 4.5);
    });

    testWidgets(
      'isThresholdDialogEnabled false: a double tap opens no dialog',
      (WidgetTester tester) async {
        final data = OscilloscopeAxisChartData(
          dataPoints: testData.dataPoints,
          horizontalAxisLabel: testData.horizontalAxisLabel,
          verticalAxisLabel: testData.verticalAxisLabel,
          horizontalAxisUnit: testData.horizontalAxisUnit,
          verticalAxisUnit: testData.verticalAxisUnit,
          threshold: 2.0,
          isThresholdDialogEnabled: false,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SimpleOscilloscope(oscilloscopeAxisChartData: data),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          tester
              .widget<ThresholdSlider>(find.byType(ThresholdSlider))
              .onDoubleTap,
          isNull,
        );
        final slider = tester.getCenter(find.byType(ThresholdSlider));
        await tester.tapAt(slider);
        await tester.pump(kDoubleTapMinTime);
        await tester.tapAt(slider);
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);
        expect(find.byType(TextFormField), findsNothing);
        // The slider's own tap feedback timer.
        await tester.pump(const Duration(seconds: 1));
      },
    );
  });
}
