import 'dart:math';
import 'package:flutter/foundation.dart';

enum PlayerSymbol { none, x, o }

enum GameMode { pvp, pvAi }

enum AiDifficulty { easy, unbeatable }

class GameController extends ChangeNotifier {
  final GameMode mode;
  final AiDifficulty aiDifficulty;

  List<PlayerSymbol> board = List.filled(9, PlayerSymbol.none);
  PlayerSymbol currentTurn = PlayerSymbol.x;
  PlayerSymbol winner = PlayerSymbol.none;
  List<int> winningLine = [];
  bool isDraw = false;
  bool isAiThinking = false;
  bool soundEnabled = true;

  int scoreX = 0;
  int scoreO = 0;

  GameController({
    required this.mode,
    this.aiDifficulty = AiDifficulty.unbeatable,
  });

  static const List<List<int>> _winPatterns = [
    [0, 1, 2], [3, 4, 5], [6, 7, 8], // Rows
    [0, 3, 6], [1, 4, 7], [2, 5, 8], // Columns
    [0, 4, 8], [2, 4, 6],            // Diagonals
  ];

  bool get isGameOver => winner != PlayerSymbol.none || isDraw;

  void toggleSound() {
    soundEnabled = !soundEnabled;
    notifyListeners();
  }

  Future<bool> makeMove(int index) async {
    if (board[index] != PlayerSymbol.none || isGameOver || isAiThinking) {
      return false;
    }

    board[index] = currentTurn;
    _evaluateBoard();
    notifyListeners();

    if (!isGameOver &&
        mode == GameMode.pvAi &&
        currentTurn == PlayerSymbol.o) {
      isAiThinking = true;
      notifyListeners();

      await Future.delayed(const Duration(milliseconds: 420));
      final aiIndex = _chooseAiMove();
      if (aiIndex != -1 && !isGameOver) {
        board[aiIndex] = PlayerSymbol.o;
        _evaluateBoard();
      }
      isAiThinking = false;
      notifyListeners();
    }

    return true;
  }

  void _evaluateBoard() {
    for (final pattern in _winPatterns) {
      final a = board[pattern[0]];
      final b = board[pattern[1]];
      final c = board[pattern[2]];
      if (a != PlayerSymbol.none && a == b && b == c) {
        winner = a;
        winningLine = pattern;
        if (winner == PlayerSymbol.x) {
          scoreX++;
        } else {
          scoreO++;
        }
        return;
      }
    }

    if (!board.contains(PlayerSymbol.none)) {
      isDraw = true;
      return;
    }

    currentTurn =
        currentTurn == PlayerSymbol.x ? PlayerSymbol.o : PlayerSymbol.x;
  }

  /// Next Round (keeps scores)
  void playAgain() {
    board = List.filled(9, PlayerSymbol.none);
    currentTurn = PlayerSymbol.x;
    winner = PlayerSymbol.none;
    winningLine = [];
    isDraw = false;
    isAiThinking = false;
    notifyListeners();
  }

  /// Full Restart (resets scores + board)
  void restartMatch() {
    scoreX = 0;
    scoreO = 0;
    playAgain();
  }

  int _chooseAiMove() {
    final emptyCells = <int>[];
    for (int i = 0; i < 9; i++) {
      if (board[i] == PlayerSymbol.none) emptyCells.add(i);
    }
    if (emptyCells.isEmpty) return -1;

    if (aiDifficulty == AiDifficulty.easy) {
      return emptyCells[Random().nextInt(emptyCells.length)];
    }

    // Minimax Algorithm for Unbeatable AI
    int bestScore = -1000;
    int bestMove = emptyCells.first;

    for (final cell in emptyCells) {
      board[cell] = PlayerSymbol.o;
      int score = _minimax(0, false);
      board[cell] = PlayerSymbol.none;
      if (score > bestScore) {
        bestScore = score;
        bestMove = cell;
      }
    }
    return bestMove;
  }

  int _minimax(int depth, bool isMaximizing) {
    final eval = _staticWinner();
    if (eval == PlayerSymbol.o) return 10 - depth;
    if (eval == PlayerSymbol.x) return depth - 10;
    if (!board.contains(PlayerSymbol.none)) return 0;

    if (isMaximizing) {
      int best = -1000;
      for (int i = 0; i < 9; i++) {
        if (board[i] == PlayerSymbol.none) {
          board[i] = PlayerSymbol.o;
          best = max(best, _minimax(depth + 1, false));
          board[i] = PlayerSymbol.none;
        }
      }
      return best;
    } else {
      int best = 1000;
      for (int i = 0; i < 9; i++) {
        if (board[i] == PlayerSymbol.none) {
          board[i] = PlayerSymbol.x;
          best = min(best, _minimax(depth + 1, true));
          board[i] = PlayerSymbol.none;
        }
      }
      return best;
    }
  }

  PlayerSymbol _staticWinner() {
    for (final p in _winPatterns) {
      if (board[p[0]] != PlayerSymbol.none &&
          board[p[0]] == board[p[1]] &&
          board[p[1]] == board[p[2]]) {
        return board[p[0]];
      }
    }
    return PlayerSymbol.none;
  }
}