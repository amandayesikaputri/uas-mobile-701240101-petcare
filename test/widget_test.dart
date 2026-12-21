import 'package:flutter_test/flutter_test.dart';
import 'package:petcare/main.dart';

void main() {
  testWidgets('PetCareApp builds without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const PetCareApp());
    await tester.pump();

    expect(find.byType(PetCareApp), findsOneWidget);
  });
}