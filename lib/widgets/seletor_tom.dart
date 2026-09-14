import 'package:flutter/material.dart';
import '../data/acordes.dart';

class SeletorTom extends StatefulWidget {
  final String? tomSelecionado;
  final Function(String?) onSelecionar;

  const SeletorTom({Key? key, required this.tomSelecionado, required this.onSelecionar})
      : super(key: key);

  @override
  State<SeletorTom> createState() => _SeletorTomState();
}

class _SeletorTomState extends State<SeletorTom> {
  bool _isDragging = false;
  double? _dragX;

  static const double _kHeight = 64.0;

  int get _selectedIndex =>
      widget.tomSelecionado != null ? tons.indexOf(widget.tomSelecionado!) : -1;

  int _indexAt(double x, double totalWidth) =>
      (x / (totalWidth / tons.length)).floor().clamp(0, tons.length - 1);

  double _centerOf(int index, double keyWidth) => keyWidth * index + keyWidth / 2;

  void _selectAt(double x, double totalWidth) {
    final tom = tons[_indexAt(x, totalWidth)];
    if (tom != widget.tomSelecionado) widget.onSelecionar(tom);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final keyWidth = totalWidth / tons.length;

        final activeIndex = _isDragging && _dragX != null
            ? _indexAt(_dragX!, totalWidth)
            : _selectedIndex;

        double? indicatorX = _isDragging && _dragX != null
            ? _dragX!
            : _selectedIndex >= 0
                ? _centerOf(_selectedIndex, keyWidth)
                : null;

        return GestureDetector(
          onTapUp: (d) {
            final idx = _indexAt(d.localPosition.dx, totalWidth);
            final tom = tons[idx];
            widget.onSelecionar(widget.tomSelecionado == tom ? null : tom);
          },
          onHorizontalDragStart: (d) {
            setState(() {
              _isDragging = true;
              _dragX = d.localPosition.dx.clamp(0.0, totalWidth);
            });
            _selectAt(_dragX!, totalWidth);
          },
          onHorizontalDragUpdate: (d) {
            setState(() => _dragX = d.localPosition.dx.clamp(0.0, totalWidth));
            _selectAt(_dragX!, totalWidth);
          },
          onHorizontalDragEnd: (_) {
            if (_dragX != null) _selectAt(_dragX!, totalWidth);
            setState(() {
              _isDragging = false;
              _dragX = null;
            });
          },
          child: SizedBox(
            height: _kHeight,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                children: [
                  // ── Fretboard background ─────────────────────────
                  Positioned.fill(
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF3D1F08), Color(0xFF1E0C02)],
                        ),
                      ),
                    ),
                  ),

                  // ── Fret wires ───────────────────────────────────
                  ...List.generate(tons.length - 1, (i) => Positioned(
                    left: keyWidth * (i + 1) - 0.75,
                    top: 0,
                    bottom: 0,
                    width: 1.5,
                    child: Container(
                      color: const Color(0xFFB8C4CC).withValues(alpha: 0.3),
                    ),
                  )),

                  // ── Guitar strings ───────────────────────────────
                  Positioned(
                    left: 0, right: 0,
                    top: _kHeight * 0.37,
                    child: Container(height: 1.5,
                      color: const Color(0xFF9A8878).withValues(alpha: 0.55)),
                  ),
                  Positioned(
                    left: 0, right: 0,
                    top: _kHeight * 0.63,
                    child: Container(height: 1.5,
                      color: const Color(0xFF9A8878).withValues(alpha: 0.55)),
                  ),

                  // ── Slide indicator ──────────────────────────────
                  if (indicatorX != null)
                    AnimatedPositioned(
                      duration: _isDragging
                          ? const Duration(milliseconds: 60)
                          : const Duration(milliseconds: 320),
                      curve: _isDragging
                          ? Curves.easeOut
                          : Curves.easeOutBack,
                      left: (indicatorX - keyWidth * 0.55)
                          .clamp(0.0, totalWidth - keyWidth * 1.1),
                      top: 5,
                      bottom: 5,
                      width: keyWidth * 1.1,
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B82F6).withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFF60A5FA).withValues(alpha: 0.75),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF3B82F6).withValues(alpha: 0.25),
                              blurRadius: 20,
                              spreadRadius: 0,
                            ),
                          ],
                        ),
                      ),
                    ),

                  // ── Key labels ───────────────────────────────────
                  ...List.generate(tons.length, (i) => Positioned(
                    left: keyWidth * i,
                    width: keyWidth,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 150),
                        style: TextStyle(
                          color: i == activeIndex
                              ? Colors.white
                              : const Color(0xFFD4B896).withValues(alpha: 0.5),
                          fontWeight: i == activeIndex
                              ? FontWeight.w700
                              : FontWeight.w400,
                          fontSize: 13,
                          letterSpacing: -0.2,
                        ),
                        child: Text(tons[i]),
                      ),
                    ),
                  )),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
