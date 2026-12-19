import 'package:flutter_test/flutter_test.dart';
import 'package:tic_tac_toe/main.dart';

void main() {
  testWidgets('Neon Tic-Tac-Toe app renders splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const NeonTicTacToeApp());
    await tester.pump();

    expect(find.text('TIC-TAC-TOE'), findsOneWidget);
  });
}