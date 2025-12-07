// Flame game test
//
// This test demonstrates how to test a Flame game using GameWidget.
// According to Flame documentation, tests should use GameWidget and
// specific testing methods for games.

import 'package:flutter_test/flutter_test.dart';
import 'package:flame/game.dart';
import 'package:zahvati_mena_mobile/game/zahvati_mena_game.dart';

void main() {
  testWidgets('Game initializes correctly', (WidgetTester tester) async {
    // Create game instance
    final game = ZahvatiMenaGame();
    
    // Build the game widget
    await tester.pumpWidget(GameWidget(game: game));
    
    // Wait for the game to fully initialize
    await tester.pump();
    await tester.pump();
    
    // At this point the game is fully initialized, and you can run your checks
    // Verify that the game state is correct
    expect(game.state, equals('playing'));
    expect(game.starsCollected, equals(0));
    
    // Advance in-game time by 20 milliseconds
    await tester.pump(const Duration(milliseconds: 20));
    
    // Verify game is still running
    expect(game.state, equals('playing'));
  });
}
