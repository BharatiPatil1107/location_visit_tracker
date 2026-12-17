import 'package:flutter/material.dart';
import 'package:location_visit_tracker/models/visit_model.dart';

class StatusBadge extends StatelessWidget {
  final VisitStatus status;
  final double fontSize;

  const StatusBadge({super.key, required this.status, this.fontSize = 12});

  Color _getBackgroundColor() {
    switch (status) {
      case VisitStatus.completed:
        return Colors.green.shade100;
      case VisitStatus.pending:
        return Colors.orange.shade100;
      case VisitStatus.cancelled:
        return Colors.red.shade100;
    }
  }

  Color _getTextColor() {
    switch (status) {
      case VisitStatus.completed:
        return Colors.green.shade900;
      case VisitStatus.pending:
        return Colors.orange.shade900;
      case VisitStatus.cancelled:
        return Colors.red.shade900;
    }
  }

  String _getStatusLabel() {
    switch (status) {
      case VisitStatus.completed:
        return 'Completed';
      case VisitStatus.pending:
        return 'Pending';
      case VisitStatus.cancelled:
        return 'Cancelled';
    }
  }

  IconData _getStatusIcon() {
    switch (status) {
      case VisitStatus.completed:
        return Icons.check_circle;
      case VisitStatus.pending:
        return Icons.schedule;
      case VisitStatus.cancelled:
        return Icons.cancel;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getBackgroundColor(),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_getStatusIcon(), size: 14, color: _getTextColor()),
          const SizedBox(width: 4),
          Text(
            _getStatusLabel(),
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: _getTextColor(),
            ),
          ),
        ],
      ),
    );
  }
}
