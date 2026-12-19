import 'package:aqua2door_customer/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows setup guidance without Supabase configuration',
      (WidgetTester tester) async {
    await tester.pumpWidget(const Aqua2DoorApp());

    expect(find.text('Supabase setup required'), findsOneWidget);
  });
}
