import 'dart:async';
import 'dart:collection';
import 'dart:math';

import 'package:flutter/material.dart';

void main() {
  runApp(const MazeSolverApp());
}

class MazeSolverApp extends StatelessWidget {
  const MazeSolverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Algorithm Animator',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Inter',
        useMaterial3: true,
      ),
      home: const MazeScreen(),
    );
  }
}

// A simple class to represent a cell in the maze.
class MazeCell {
  final int x;
  final int y;
  bool isWall;
  bool visited;
  // A cell might have a temporary 'visited' status during the search algorithm
  // to avoid infinite loops and to handle visual animation.
  bool inSolutionPath;
  // The 'parent' cell is crucial for reconstructing the path after the solution is found.
  MazeCell? parent;

  MazeCell({
    required this.x,
    required this.y,
    this.isWall = true,
    this.visited = false,
    this.inSolutionPath = false,
  });
}

// The main screen of the application.
class MazeScreen extends StatefulWidget {
  const MazeScreen({super.key});

  @override
  State<MazeScreen> createState() => _MazeScreenState();
}

class _MazeScreenState extends State<MazeScreen> {
  // Dimensions of the maze.
  final int mazeWidth = 31;
  final int mazeHeight = 31;
  late List<List<MazeCell>> maze;
  final int animationDelay = 20;

  @override
  void initState() {
    super.initState();
    _generateMaze();
  }

  // Generates a new maze using the recursive backtracking algorithm.
  void _generateMaze() {
    // Initialize the maze with all walls.
    maze = List.generate(
      mazeHeight,
          (y) => List.generate(
        mazeWidth,
            (x) => MazeCell(x: x, y: y),
      ),
    );
    // Start the generation from a random cell.
    _recursiveBacktracking(1, 1);
    // Add start and end points.
    _addStartAndEndPoints();
    // Refresh the UI.
    setState(() {});
  }

  // Recursive backtracking algorithm for maze generation.
  void _recursiveBacktracking(int x, int y) {
    maze[y][x].isWall = false;
    maze[y][x].visited = true;

    // Get a list of unvisited neighbors.
    final List<List<int>> neighbors = [
      [x, y - 2], // Top
      [x, y + 2], // Bottom
      [x - 2, y], // Left
      [x + 2, y], // Right
    ];
    neighbors.shuffle(Random());

    for (final neighbor in neighbors) {
      final int nx = neighbor[0];
      final int ny = neighbor[1];

      if (nx > 0 && nx < mazeWidth - 1 && ny > 0 && ny < mazeHeight - 1 &&
          maze[ny][nx].isWall) {
        // Carve a path to the neighbor.
        maze[y + (ny - y) ~/ 2][x + (nx - x) ~/ 2].isWall = false;
        // Recursively call for the new cell.
        _recursiveBacktracking(nx, ny);
      }
    }
  }

  // Adds a start (green) and an end (red) point to the maze.
  void _addStartAndEndPoints() {
    // Define a random start point.
    maze[1][1].isWall = false;
    maze[1][1].inSolutionPath = true; // Mark it as part of the initial path for BFS.

    // Define the end point.
    maze[mazeHeight - 2][mazeWidth - 2].isWall = false;
  }

  // Solves the maze using the Breadth-First Search (BFS) algorithm.
  Future<void> _solveMaze() async {
    // Reset any previous solution and visited state.
    for (int y = 0; y < mazeHeight; y++) {
      for (int x = 0; x < mazeWidth; x++) {
        maze[y][x].inSolutionPath = false;
        maze[y][x].visited = false;
        maze[y][x].parent = null;
      }
    }

    final MazeCell start = maze[1][1];
    final MazeCell end = maze[mazeHeight - 2][mazeWidth - 2];
    final Queue<MazeCell> queue = Queue<MazeCell>();

    queue.add(start);
    start.visited = true;

    MazeCell? solutionEnd;

    // Main BFS loop.
    while (queue.isNotEmpty) {
      final current = queue.removeFirst();
      current.inSolutionPath = true;

      // Add a slight delay for visualization.
      await Future.delayed(Duration(milliseconds: animationDelay));
      setState(() {});

      if (current.x == end.x && current.y == end.y) {
        solutionEnd = current;
        break;
      }

      // Define possible neighbor movements (up, down, left, right).
      final List<List<int>> neighbors = [
        [current.x, current.y - 1],
        [current.x, current.y + 1],
        [current.x - 1, current.y],
        [current.x + 1, current.y],
      ];

      for (final neighbor in neighbors) {
        final int nx = neighbor[0];
        final int ny = neighbor[1];

        // Check for valid and unvisited neighbors that are not walls.
        if (nx >= 0 && nx < mazeWidth && ny >= 0 && ny < mazeHeight &&
            !maze[ny][nx].isWall && !maze[ny][nx].visited) {
          final nextCell = maze[ny][nx];
          nextCell.visited = true;
          nextCell.parent = current;
          queue.add(nextCell);
        }
      }
    }

    // Reconstruct the path from the end to the start.
    if (solutionEnd != null) {
      MazeCell? cell = solutionEnd;
      while (cell != null) {
        cell.inSolutionPath = true;
        await Future.delayed(Duration(milliseconds: 50));
        setState(() {});
        cell = cell.parent;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Algorithm Animator'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // The maze display area.
            Container(
              margin: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black, width: 2),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.5),
                    spreadRadius: 5,
                    blurRadius: 7,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CustomPaint(
                  size: Size.square(MediaQuery.of(context).size.width * 0.9),
                  painter: MazePainter(maze, mazeWidth, mazeHeight),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Button to generate a new maze.
                ElevatedButton.icon(
                  onPressed: _generateMaze,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Generate New Maze'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                // Button to solve the maze.
                ElevatedButton.icon(
                  onPressed: _solveMaze,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Solve Maze (BFS)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Custom painter to draw the maze efficiently.
class MazePainter extends CustomPainter {
  final List<List<MazeCell>> maze;
  final int mazeWidth;
  final int mazeHeight;

  MazePainter(this.maze, this.mazeWidth, this.mazeHeight);

  @override
  void paint(Canvas canvas, Size size) {
    final double cellWidth = size.width / mazeWidth;
    final double cellHeight = size.height / mazeHeight;

    for (int y = 0; y < mazeHeight; y++) {
      for (int x = 0; x < mazeWidth; x++) {
        final cell = maze[y][x];
        Color color;

        if (cell.x == 1 && cell.y == 1) {
          color = Colors.green; // Start point
        } else if (cell.x == mazeWidth - 2 && cell.y == mazeHeight - 2) {
          color = Colors.red; // End point
        } else if (cell.isWall) {
          color = Colors.black; // Wall
        } else if (cell.inSolutionPath) {
          color = Colors.blue.shade300; // Path during exploration/solution
        } else {
          color = Colors.white; // Open path
        }

        final paint = Paint()..color = color;
        canvas.drawRect(
          Rect.fromLTWH(x * cellWidth, y * cellHeight, cellWidth, cellHeight),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true; // Always repaint when the state changes.
  }
}
