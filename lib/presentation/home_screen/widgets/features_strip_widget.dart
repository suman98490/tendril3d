import 'package:flutter/material.dart';

import '../../../core/app_export.dart';

class FeaturesStripWidget extends StatelessWidget {
  const FeaturesStripWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;

    return Container(
      color: AppTheme.surfaceVariantLight,
      padding: EdgeInsets.symmetric(vertical: 16, horizontal: isWide ? 40 : 16),
      child: isWide
          ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: const [
                _StripItem(
                  icon: 'verified',
                  text: 'High Quality — Precision Prints',
                ),
                _Dot(),
                _StripItem(
                  icon: 'security',
                  text: 'Secure Payments — 100% Safe & Secure',
                ),
                _Dot(),
                _StripItem(
                  icon: 'local_shipping',
                  text: 'Fast Delivery — On-time, Every Time',
                ),
              ],
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: const [
                  _StripItem(icon: 'verified', text: 'High Quality'),
                  SizedBox(width: 24),
                  _StripItem(icon: 'security', text: 'Secure Payments'),
                  SizedBox(width: 24),
                  _StripItem(icon: 'local_shipping', text: 'Fast Delivery'),
                ],
              ),
            ),
    );
  }
}

class _StripItem extends StatelessWidget {
  final String icon;
  final String text;

  const _StripItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppTheme.primaryContainer,
            borderRadius: BorderRadius.circular(6),
          ),
          child: CustomIconWidget(
            iconName: icon,
            color: AppTheme.primary,
            size: 16,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF333333),
          ),
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 4,
      height: 4,
      decoration: const BoxDecoration(
        color: Color(0xFFCCCCCC),
        shape: BoxShape.circle,
      ),
    );
  }
}
