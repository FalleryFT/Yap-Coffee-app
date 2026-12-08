import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Pengatur jumlah (- 1 +) yang dipakai di keranjang, checkout,
/// dan sheet tambah menu.
class AppQuantityStepper extends StatelessWidget {
  const AppQuantityStepper({
    super.key,
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
    this.width = 89,
    this.height = 31,
    this.iconSize = 14,
    this.canIncrement = true,
  });

  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  /// False saat jumlah sudah mencapai stok: tombol '+' diredupkan dan tidak menambah.
  final bool canIncrement;
  final double width;
  final double height;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F3EE),
        borderRadius: BorderRadius.circular(height / 2),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _StepperButton(
            icon: Icons.remove,
            size: iconSize,
            onTap: onDecrement,
          ),
          // Angka jumlah mengecil bila perlu; ukuran stepper sendiri tetap.
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$quantity',
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
          _StepperButton(
            icon: Icons.add,
            size: iconSize,
            onTap: onIncrement,
            enabled: canIncrement,
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.size,
    required this.onTap,
    this.enabled = true,
  });

  final IconData icon;
  final double size;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Icon(
          icon,
          size: size,
          color: enabled ? AppColors.espresso : AppColors.espresso.withValues(alpha: 0.3),
        ),
      ),
    );
  }
}
