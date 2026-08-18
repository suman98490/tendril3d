import 'package:flutter/material.dart';

import '../core/app_export.dart';

class TendrilFooter extends StatelessWidget {
  const TendrilFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;

    return Container(
      color: const Color(0xFF1A1A1A),
      child: Column(
        children: [
          // Features strip
          Container(
            color: AppTheme.surfaceVariantLight,
            padding: EdgeInsets.symmetric(
              vertical: 24,
              horizontal: isWide ? 40 : 16,
            ),
            child: isWide
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: const [
                      _FeatureItem(
                        icon: 'verified',
                        title: 'Premium Quality',
                        subtitle: 'High quality 3D prints',
                      ),
                      _FeatureItem(
                        icon: 'inventory_2',
                        title: 'Wide Range',
                        subtitle: 'Products for every need',
                      ),
                      _FeatureItem(
                        icon: 'security',
                        title: 'Secure Payments',
                        subtitle: '100% safe & secure',
                      ),
                      _FeatureItem(
                        icon: 'local_shipping',
                        title: 'Fast Delivery',
                        subtitle: 'On-time delivery',
                      ),
                      _FeatureItem(
                        icon: 'headset_mic',
                        title: 'Customer Support',
                        subtitle: "We're here to help",
                      ),
                    ],
                  )
                : Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: const [
                      _FeatureItem(
                        icon: 'verified',
                        title: 'Premium Quality',
                        subtitle: 'High quality 3D prints',
                      ),
                      _FeatureItem(
                        icon: 'security',
                        title: 'Secure Payments',
                        subtitle: '100% safe & secure',
                      ),
                      _FeatureItem(
                        icon: 'local_shipping',
                        title: 'Fast Delivery',
                        subtitle: 'On-time, every time',
                      ),
                      _FeatureItem(
                        icon: 'headset_mic',
                        title: 'Customer Support',
                        subtitle: "We're here to help",
                      ),
                    ],
                  ),
          ),

          // Main footer
          Padding(
            padding: EdgeInsets.symmetric(
              vertical: 40,
              horizontal: isWide ? 40 : 16,
            ),
            child: isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 2, child: _BrandColumn()),
                      const SizedBox(width: 40),
                      Expanded(
                        child: _FooterColumn(
                          title: 'Shop',
                          items: const [
                            'All Products',
                            'Toys',
                            'Home Decor',
                            'Gift Articles',
                            '3D Miniatures',
                          ],
                        ),
                      ),
                      Expanded(
                        child: _FooterColumn(
                          title: 'Customer Service',
                          items: const [
                            'Track Order',
                            'Shipping & Delivery',
                            'Returns & Refunds',
                            'FAQ',
                            'Contact Us',
                          ],
                        ),
                      ),
                      Expanded(
                        child: _FooterColumn(
                          title: 'My Account',
                          items: const [
                            'Login / Register',
                            'My Orders',
                            'Addresses',
                            'Payment Methods',
                          ],
                        ),
                      ),
                      Expanded(child: _ContactColumn()),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _BrandColumn(),
                      const SizedBox(height: 24),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _FooterColumn(
                              title: 'Shop',
                              items: const [
                                'All Products',
                                'Toys',
                                'Home Decor',
                                'Gift Articles',
                              ],
                            ),
                          ),
                          Expanded(
                            child: _FooterColumn(
                              title: 'Support',
                              items: const [
                                'Track Order',
                                'Shipping',
                                'Returns',
                                'FAQ',
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),

          // Bottom bar
          Container(
            padding: EdgeInsets.symmetric(
              vertical: 16,
              horizontal: isWide ? 40 : 16,
            ),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFF333333))),
            ),
            child: isWide
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '© 2025 Tendril 3D Labs. All rights reserved.',
                        style: TextStyle(
                          color: Color(0xFF888888),
                          fontSize: 13,
                        ),
                      ),
                      Row(
                        children: [
                          _PaymentBadge(label: 'VISA'),
                          const SizedBox(width: 8),
                          _PaymentBadge(label: 'MC'),
                          const SizedBox(width: 8),
                          _PaymentBadge(label: 'RuPay'),
                          const SizedBox(width: 8),
                          _PaymentBadge(label: 'UPI'),
                        ],
                      ),
                    ],
                  )
                : Column(
                    children: [
                      const Text(
                        '© 2025 Tendril 3D Labs. All rights reserved.',
                        style: TextStyle(
                          color: Color(0xFF888888),
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _PaymentBadge(label: 'VISA'),
                          const SizedBox(width: 8),
                          _PaymentBadge(label: 'MC'),
                          const SizedBox(width: 8),
                          _PaymentBadge(label: 'RuPay'),
                          const SizedBox(width: 8),
                          _PaymentBadge(label: 'UPI'),
                        ],
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;

  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppTheme.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: CustomIconWidget(
            iconName: icon,
            color: AppTheme.primary,
            size: 22,
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A1A),
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
            ),
          ],
        ),
      ],
    );
  }
}

class _BrandColumn extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Center(
                child: Text(
                  'T3D',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TENDRIL',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
                Text(
                  '3D LABS',
                  style: TextStyle(
                    color: AppTheme.primaryLight,
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        const SizedBox(
          width: 220,
          child: Text(
            'Tendril 3D Labs is your trusted partner for premium 3D printed products. Quality, precision and creativity in every print.',
            style: TextStyle(
              color: Color(0xFF888888),
              fontSize: 13,
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _SocialIcon(icon: 'facebook'),
            const SizedBox(width: 8),
            _SocialIcon(icon: 'photo_camera'),
            const SizedBox(width: 8),
            _SocialIcon(icon: 'play_circle_outline'),
            const SizedBox(width: 8),
            _SocialIcon(icon: 'link'),
          ],
        ),
      ],
    );
  }
}

class _SocialIcon extends StatelessWidget {
  final String icon;
  const _SocialIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: const Color(0xFF333333),
        borderRadius: BorderRadius.circular(6),
      ),
      child: CustomIconWidget(
        iconName: icon,
        color: const Color(0xFFAAAAAA),
        size: 16,
      ),
    );
  }
}

class _FooterColumn extends StatelessWidget {
  final String title;
  final List<String> items;

  const _FooterColumn({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              item,
              style: const TextStyle(color: Color(0xFF888888), fontSize: 13),
            ),
          ),
        ),
      ],
    );
  }
}

class _ContactColumn extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Contact Us',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        _ContactRow(icon: 'phone', text: '+91 98765 43210'),
        const SizedBox(height: 8),
        _ContactRow(icon: 'email', text: 'info@tendril3dlabs.com'),
        const SizedBox(height: 8),
        _ContactRow(icon: 'location_on', text: 'Bengaluru, Karnataka, India'),
      ],
    );
  }
}

class _ContactRow extends StatelessWidget {
  final String icon;
  final String text;
  const _ContactRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomIconWidget(
          iconName: icon,
          color: AppTheme.primaryLight,
          size: 14,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Color(0xFF888888), fontSize: 13),
          ),
        ),
      ],
    );
  }
}

class _PaymentBadge extends StatelessWidget {
  final String label;
  const _PaymentBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1A1A1A),
        ),
      ),
    );
  }
}
