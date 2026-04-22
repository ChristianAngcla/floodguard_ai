import 'package:flutter/material.dart';

class CityNavigationControls extends StatefulWidget {
  final String cityName;
  final bool isDarkMode;
  final VoidCallback onNext;
  final VoidCallback onPrev;

  const CityNavigationControls({
    super.key,
    required this.cityName,
    required this.isDarkMode,
    required this.onNext,
    required this.onPrev,
  });

  @override
  State<CityNavigationControls> createState() => _CityNavigationControlsState();
}

class _CityNavigationControlsState extends State<CityNavigationControls> {
  double _prevScale = 1.0;
  double _nextScale = 1.0;

  void _handlePrev() async {
    setState(() => _prevScale = 0.88);
    await Future.delayed(const Duration(milliseconds: 90));
    setState(() => _prevScale = 1.0);
    widget.onPrev();
  }

  void _handleNext() async {
    setState(() => _nextScale = 0.88);
    await Future.delayed(const Duration(milliseconds: 90));
    setState(() => _nextScale = 1.0);
    widget.onNext();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // ⬅️ Prev
        Positioned(
          bottom: 24,
          left: 20,
          child: AnimatedScale(
            scale: _prevScale,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            child: FloatingActionButton(
              heroTag: "prev",
              backgroundColor: const Color(0xFF4F8BBF),
              onPressed: _handlePrev,
              child: const Icon(Icons.chevron_left, color: Colors.white),
            ),
          ),
        ),

        // 🏙 City Name
        // 🏙 City Name (Animated)
        Positioned(
          bottom: 30,
          left: 0,
          right: 0,
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              transitionBuilder: (child, animation) {
                return SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.4),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  )),
                  child: FadeTransition(
                    opacity: animation,
                    child: child,
                  ),
                );
              },
              child: Container(
                key: ValueKey(widget.cityName),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  color: widget.isDarkMode
                      ? const Color(0xFF2BA7A0)
                      : const Color(0xFF4F8BBF),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 8),
                  ],
                ),
                child: Text(
                  widget.cityName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),

        // ➡️ Next
        Positioned(
          bottom: 24,
          right: 20,
          child: AnimatedScale(
            scale: _nextScale,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            child: FloatingActionButton(
              heroTag: "next",
              backgroundColor: const Color(0xFF4F8BBF),
              onPressed: _handleNext,
              child: const Icon(Icons.chevron_right, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
