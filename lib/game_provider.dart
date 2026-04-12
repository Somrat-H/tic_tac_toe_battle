import 'dart:math';
import 'package:flutter_riverpod/legacy.dart';

/// Provider for the game state
final gameProvider =
    StateNotifierProvider<GameNotifier, GameState>((ref) => GameNotifier());

/// -----------------------------
/// Game State
/// -----------------------------
class GameState {
  final List<String> board;
  final bool isXTurn;
  final String winner;

  GameState({
    required this.board,
    required this.isXTurn,
    required this.winner,
  });

  GameState copyWith({
    List<String>? board,
    bool? isXTurn,
    String? winner,
  }) {
    return GameState(
      board: board ?? this.board,
      isXTurn: isXTurn ?? this.isXTurn,
      winner: winner ?? this.winner,
    );
  }
}

/// -----------------------------
/// Game Notifier
/// -----------------------------
class GameNotifier extends StateNotifier<GameState> {
  GameNotifier()
      : super(GameState(
          board: List.filled(9, ''),
          isXTurn: true,
          winner: '',
        ));

  void playMove(int index, {bool isSinglePlayer = false}) {
    if (state.board[index] != '' || state.winner != '') return;

    final newBoard = [...state.board];
    newBoard[index] = state.isXTurn ? 'X' : 'O';

    state = state.copyWith(
      board: newBoard,
      isXTurn: !state.isXTurn,
    );

    _checkWinner();

    if (isSinglePlayer && state.winner == '' && !state.isXTurn) {
      _computerMove();
    }
  }

  void _computerMove() {
    final empty =
        List.generate(9, (i) => i).where((i) => state.board[i] == '').toList();

    if (empty.isEmpty) return;

    int move = empty[Random().nextInt(empty.length)];

    final newBoard = [...state.board];
    newBoard[move] = 'O';

    state = state.copyWith(
      board: newBoard,
      isXTurn: true,
    );

    _checkWinner();
  }

  void _checkWinner() {
    List<List<int>> patterns = [
      [0, 1, 2],
      [3, 4, 5],
      [6, 7, 8],
      [0, 3, 6],
      [1, 4, 7],
      [2, 5, 8],
      [0, 4, 8],
      [2, 4, 6],
    ];

    for (var p in patterns) {
      String a = state.board[p[0]];
      String b = state.board[p[1]];
      String c = state.board[p[2]];

      if (a != '' && a == b && b == c) {
        state = state.copyWith(winner: a);
        return;
      }
    }

    // Check for draw
    if (!state.board.contains('')) {
      state = state.copyWith(winner: 'Draw');
    }
  }

  void resetGame() {
    state = GameState(
      board: List.filled(9, ''),
      isXTurn: true,
      winner: '',
    );
  }
}