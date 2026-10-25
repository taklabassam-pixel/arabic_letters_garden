import 'package:flutter/material.dart';
import 'letter_tracing_controller.dart';
import 'notebook_letter_painter.dart';

class TracingScreen extends StatefulWidget {
  const TracingScreen({Key? key}) : super(key: key);

  @override
  State<TracingScreen> createState() => _TracingScreenState();
}

class _TracingScreenState extends State<TracingScreen> {
  late LetterTracingController _controller;
  final List<Offset?> _userPoints = [];
  final int totalColumns = 20;

  @override
  void initState() {
    super.initState();
    // تهيئة تجريبية لخلايا الحرف
    _controller = LetterTracingController(
      stepCellsList: [
        {10, 11, 12, 13, 14, 15, 35, 55}, // خلايا تجريبية للخطوة الأولى
      ],
      totalColumns: totalColumns,
    );
  }

  void _handleTouch(Offset localPosition, double cellSize) {
    setState(() {
      _userPoints.add(localPosition);
      _controller.handleTouch(localPosition, cellSize);
    });
  }

  void _handleTouchEnd() {
    setState(() {
      _userPoints.add(null);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('حديقة الحروف الناطقة - تجربة التتبع'),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.blue.withOpacity(0.3), width: 2),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  double dynamicCellSize = constraints.maxWidth / totalColumns;

                  return GestureDetector(
                    onPanStart: (details) => _handleTouch(details.localPosition, dynamicCellSize),
                    onPanUpdate: (details) => _handleTouch(details.localPosition, dynamicCellSize),
                    onPanEnd: (details) => _handleTouchEnd(),
                    child: CustomPaint(
                      size: Size(constraints.maxWidth, constraints.maxHeight),
                      painter: NotebookLetterPainter(
                        points: _userPoints,
                        strokeColor: Colors.blueAccent,
                        letterCells: _controller.stepCellsList[_controller.currentStepIndex],
                        coveredCells: _controller.coveredCells,
                        cellSize: dynamicCellSize,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}