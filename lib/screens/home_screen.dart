import 'dart:math';
import 'package:flutter/material.dart';
import '../constants/colors.dart';

class HomeScreen extends StatefulWidget {
  final bool vsComputer;

  const HomeScreen({super.key, this.vsComputer = false});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<String> board = List.generate(9, (_) => '');
  bool p1Turn = true;
  int p1Score = 0;
  int p2Score = 0;
  int turn = 1;
  bool gameOver = false;

  final List<List<int>> winPatterns = const [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];

  @override
  void initState() {
    super.initState();
    // 👇 if computer should start
    if (widget.vsComputer && !p1Turn) {
      makeComputerMove();
    }
  }

  void checkWinner() {
    if (gameOver) return;

    for (var pattern in winPatterns) {
      String a = board[pattern[0]];
      String b = board[pattern[1]];
      String c = board[pattern[2]];

      if (a != '' && a == b && b == c) {
        gameOver = true;
        showWinnerDialog(a);
        if (a == 'X') {
          p1Score++;
        } else {
          p2Score++;
        }
        return;
      }
    }

    if (!board.contains('')) {
      gameOver = true;
      showWinnerDialog('Draw');
    }
  }

  void showWinnerDialog(String winner) {
    String message = winner == 'Draw'
        ? "It's a Draw!"
        : "Player ${winner == 'X' ? 1 : 2} Wins!";

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(message, textAlign: TextAlign.center),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              resetBoard();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void resetBoard() {
    setState(() {
      board = List.generate(9, (_) => '');
      gameOver = false;

      // alternate who starts
      if (turn % 2 == 0) {
        p1Turn = true;
      } else {
        p1Turn = false;
      }
      turn++;

      // 👇 make computer start if needed
      if (widget.vsComputer && !p1Turn) {
        makeComputerMove();
      }
    });
  }

  void resetGame() {
    setState(() {
      board = List.generate(9, (_) => '');
      p1Turn = true;
      p1Score = 0;
      p2Score = 0;
      turn = 1;
      gameOver = false;
    });

    if (widget.vsComputer && !p1Turn) {
      makeComputerMove();
    }
  }

  void makeComputerMove() async {
    await Future.delayed(const Duration(milliseconds: 1000));
    if (gameOver) return;

    final random = Random();
    final emptyIndices = <int>[];
    for (int i = 0; i < board.length; i++) {
      if (board[i] == '') emptyIndices.add(i);
    }

    if (emptyIndices.isNotEmpty) {
      final moveIndex = emptyIndices[random.nextInt(emptyIndices.length)];
      setState(() {
        board[moveIndex] = 'O';
        p1Turn = true;
      });
      checkWinner();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: TweenAnimationBuilder<Color?>(
          tween: ColorTween(
            begin: Colors.blue,
            end: p1Turn ? Colors.blue : Colors.red,
          ),
          duration: const Duration(milliseconds: 500),
          builder: (context, color, _) => Container(
            decoration: BoxDecoration(
              color: color,
              borderRadius:
              const BorderRadius.vertical(bottom: Radius.circular(40)),
            ),
          ),
        ),
        centerTitle: true,
        title: Text(
          widget.vsComputer
              ? (p1Turn ? "Your Turn" : "Computer's Turn")
              : (p1Turn ? "Player 1's Turn" : "Player 2's Turn"),
          style: const TextStyle(
              fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(15),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
            ),
            itemCount: 9,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () {
                  if (board[index] == '' &&
                      (!widget.vsComputer || p1Turn) &&
                      !gameOver) {
                    setState(() {
                      board[index] = p1Turn ? 'X' : 'O';
                      p1Turn = !p1Turn;
                    });
                    checkWinner();

                    if (widget.vsComputer && !p1Turn && !gameOver) {
                      makeComputerMove();
                    }
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    border: Border.all(
                      color: p1Turn ? Colors.blue : Colors.red,
                      width: 4,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      board[index],
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: board[index] == 'X'
                            ? Colors.blue
                            : Colors.red,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  children: [
                    const Text('Player 1',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue)),
                    const SizedBox(height: 10),
                    Text('$p1Score',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
                const Column(
                  children: [
                    Text(
                      'Score',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    Text(
                      widget.vsComputer ? 'Computer' : 'Player 2',
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.red),
                    ),
                    const SizedBox(height: 10),
                    Text('$p2Score',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            decoration: BoxDecoration(
              gradient: AppColors.appBarGradient,
              borderRadius: BorderRadius.circular(30),
            ),
            child: ElevatedButton(
              onPressed: resetGame,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding:
                const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                'Reset Game',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            decoration: BoxDecoration(
              gradient: AppColors.appBarGradient,
              borderRadius: BorderRadius.circular(30),
            ),
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding:
                const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                'Exit to Main Menu',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
