import 'package:flutter/material.dart';

/// All app colors in one place. Teal = brand, amber = attention, red = danger.
class AppColors {
  static const primary = Color(0xFF0F5257); // deep teal
  static const accent = Color(0xFFF2B544); // warm amber (buttons, highlights)
  static const background = Color(0xFFF3F6F5);
  static const ink = Color(0xFF14282A);
  static const muted = Color(0xFF6B7B7C);
  static const ok = Color(0xFF2E7D5B); // in stock
  static const low = Color(0xFFD9822B); // low stock
  static const danger = Color(0xFFC73E3E); // delete / errors
}

/// Message at the bottom of the screen
void showMessage(BuildContext context, String text, {bool isError = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: isError ? AppColors.danger : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
}

/// Asks the user "are you sure?" before deleting. Returns true if confirmed.
Future<bool> confirmDelete(BuildContext context, String itemName) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete item?'),
      content: Text('"$itemName" will be deleted for good.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Delete',
              style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700)),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Rounded square with a tinted background and an icon (list leading)
class IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;

  const IconBadge({super.key, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color),
    );
  }
}

/// Small pill showing the stock: green when fine, amber when low
class QtyBadge extends StatelessWidget {
  final int quantity;
  final bool low;

  const QtyBadge({super.key, required this.quantity, required this.low});

  @override
  Widget build(BuildContext context) {
    final color = low ? AppColors.low : AppColors.ok;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$quantity',
        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: color),
      ),
    );
  }
}

/// Shown when a list has no data
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;

  const EmptyState({super.key, required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 48, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          Text(message,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.muted)),
        ],
      ),
    );
  }
}