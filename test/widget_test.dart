import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:volunteer_camp/database.dart';
import 'package:volunteer_camp/attendance_repository.dart';
import 'package:volunteer_camp/attendance_provider.dart';
import 'package:volunteer_camp/main.dart';

void main() {
  testWidgets('App compiles and loads successfully', (WidgetTester tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    final repository = AttendanceRepository(database);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AppDatabase>.value(value: database),
          Provider<AttendanceRepository>.value(value: repository),
          ChangeNotifierProvider(create: (_) => AttendanceProvider()),
        ],
        child: const VolunteerCampApp(),
      ),
    );

    expect(find.byType(MaterialApp), findsOneWidget);
    await database.close();
  });
}
