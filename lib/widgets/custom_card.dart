import 'package:flutter/material.dart';

class CustomCard extends StatelessWidget {
  final Widget child;
  final double padding;
  final double borderRadius;
  final Color? backgroundColor;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final double elevation;

  const CustomCard({
    super.key,
    required this.child,
    this.padding = 16.0,
    this.borderRadius = 12.0,
    this.backgroundColor,
    this.margin,
    this.onTap,
    this.elevation = 2.0,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: margin ?? EdgeInsets.zero,
      elevation: elevation,
      color: backgroundColor ?? Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Padding(padding: EdgeInsets.all(padding), child: child),
      ),
    );
  }
}
