import 'package:flutter_test/flutter_test.dart';
import 'package:neet_app/main.dart';
 
 void main() {
   testWidgets('Sinus Core app onboarding smoke test', (WidgetTester tester) async {
     // Build our app and trigger a frame.
     await tester.pumpWidget(const MyApp());
 
     // Verify that the Onboarding Registration Screen is shown first.
     expect(find.text('Join Sinus Core'), findsOneWidget);
     expect(find.text('Full Name'), findsOneWidget);
     expect(find.text('Email Address'), findsOneWidget);
     expect(find.text('REGISTER'), findsOneWidget);
   });
 }
