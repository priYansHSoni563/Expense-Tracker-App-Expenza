import 'package:flutter/material.dart';

class NeuContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final Color color;
  final double depth;

  const NeuContainer({
    super.key,
    required this.child,
    this.borderRadius = 12.0,
    this.color = const Color(0xFFE0E0E0),
    this.depth = 4.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade500,
            offset: Offset(depth, depth),
            blurRadius: depth,
          ),
          BoxShadow(
            color: Colors.white,
            offset: -Offset(depth, depth),
            blurRadius: depth,
          ),
        ],
      ),
      child: child,
    );
  }
}
