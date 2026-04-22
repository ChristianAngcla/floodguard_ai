import 'package:flutter/material.dart';

class MarikinaWarningCard extends StatelessWidget {
  final bool isDarkMode;
  final String title;
  final String description;
  final bool isExpanded;
  final bool isTaglish;
  final VoidCallback? onTap;

  const MarikinaWarningCard({
    super.key,
    required this.isDarkMode,
    required this.title,
    required this.description,
    this.isExpanded = false,
    required this.isTaglish,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isDarkMode ? const Color(0xFF1E2A33) : Colors.white;
    final titleColor = isDarkMode ? Colors.white : const Color(0xFF2D3436);
    final descColor = isDarkMode ? Colors.white70 : const Color(0xFF636E72);
    const accentColor = Color(0xFFFF9F43); // Soft Amber/Orange

    return GestureDetector(
      onTap: onTap,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 400),
        curve: Curves.fastOutSlowIn,
        alignment: Alignment.topLeft,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          curve: Curves.fastOutSlowIn,
          width: isExpanded ? 230 : 48,
          decoration: BoxDecoration(
            color: bgColor.withOpacity(0.95),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color:
                  isDarkMode ? Colors.white10 : Colors.black.withOpacity(0.05),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon Section
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    color: isExpanded
                        ? accentColor.withOpacity(0.15)
                        : Colors.transparent,
                    child: const Icon(
                      Icons.warning_rounded,
                      color: accentColor,
                      size: 24,
                    ),
                  ),

                  // Text Section (Only visible when expanded)
                  if (isExpanded)
                    Container(
                      width: 210, // Flexible width container
                      padding: const EdgeInsets.fromLTRB(0, 12, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: titleColor,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            description,
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.4,
                              color: descColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
