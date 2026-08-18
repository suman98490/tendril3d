import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_export.dart';
import '../../models/cart_item_model.dart';
import '../../state/cart_state.dart';
import '../../widgets/tendril_app_bar.dart';

class OrderConfirmationScreen extends StatefulWidget {
  final String orderId;

  const OrderConfirmationScreen({super.key, required this.orderId});

  @override
  State<OrderConfirmationScreen> createState() =>
      _OrderConfirmationScreenState();
}

class _OrderConfirmationScreenState extends State<OrderConfirmationScreen>
    with TickerProviderStateMixin {
  // TODO: Replace with Riverpod/Bloc for production
  late AnimationController _checkController;
  late AnimationController _confettiController;
  late Animation<double> _checkScale;
  late Animation<double> _checkOpacity;

  List<CartItemModel> _orderedItems = [];
  double _orderTotal = 0;

  // Mock order data
  late String _paymentId;
  late String _transactionId;
  late DateTime _orderDate;

  @override
  void initState() {
    super.initState();
    final cart = CartState();
    _orderedItems = List.from(cart.items);
    _orderTotal = cart.grandTotal;
    _orderDate = DateTime.now();
    _paymentId =
        'pay_${widget.orderId.replaceAll(RegExp(r'[^A-Z0-9]'), '')}XYZ';
    _transactionId = '${widget.orderId.replaceAll('T3D', 'T3DRZP')}XYZ';

    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _checkScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _checkController, curve: Curves.elasticOut),
    );
    _checkOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _checkController,
        curve: const Interval(0.0, 0.5),
      ),
    );

    Future.microtask(() {
      _checkController.forward();
      _confettiController.repeat();
      // Clear cart after showing confirmation
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) cart.clearCart();
      });
    });
  }

  @override
  void dispose() {
    _checkController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    final minute = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}, $hour:$minute $ampm';
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: const TendrilAppBar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Breadcrumb
            Container(
              color: AppTheme.surfaceLight,
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 40 : 16,
                vertical: 12,
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.go(AppRoutes.homeScreen),
                    child: CustomIconWidget(
                      iconName: 'home',
                      color: const Color(0xFF666666),
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right,
                    size: 16,
                    color: Color(0xFF999999),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Home',
                    style: TextStyle(fontSize: 13, color: Color(0xFF666666)),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right,
                    size: 16,
                    color: Color(0xFF999999),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Order Confirmed',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 40 : 16,
                vertical: 32,
              ),
              child: Column(
                children: [
                  // Success animation
                  _SuccessHeader(
                    checkController: _checkController,
                    confettiController: _confettiController,
                    checkScale: _checkScale,
                    checkOpacity: _checkOpacity,
                  ),
                  const SizedBox(height: 32),

                  // Order info strip
                  _OrderInfoStrip(
                    orderId: widget.orderId,
                    orderDate: _formatDate(_orderDate),
                    grandTotal: _orderTotal,
                  ),
                  const SizedBox(height: 24),

                  // Three-column detail cards
                  isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _DeliveryAddressCard()),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _OrderSummaryCard(
                                items: _orderedItems,
                                grandTotal: _orderTotal,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _PaymentDetailsCard(
                                paymentId: _paymentId,
                                transactionId: _transactionId,
                                orderDate: _formatDate(_orderDate),
                                grandTotal: _orderTotal,
                              ),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            _DeliveryAddressCard(),
                            const SizedBox(height: 16),
                            _OrderSummaryCard(
                              items: _orderedItems,
                              grandTotal: _orderTotal,
                            ),
                            const SizedBox(height: 16),
                            _PaymentDetailsCard(
                              paymentId: _paymentId,
                              transactionId: _transactionId,
                              orderDate: _formatDate(_orderDate),
                              grandTotal: _orderTotal,
                            ),
                          ],
                        ),
                  const SizedBox(height: 32),

                  // What's Next
                  const Text(
                    "What's Next?",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'We will start processing your order soon and notify you once it is shipped.',
                    style: TextStyle(fontSize: 14, color: Color(0xFF666666)),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => context.go(AppRoutes.homeScreen),
                        icon: CustomIconWidget(
                          iconName: 'track_changes',
                          color: Colors.white,
                          size: 18,
                        ),
                        label: const Text('Track Your Order'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      OutlinedButton.icon(
                        onPressed: () => context.go(AppRoutes.homeScreen),
                        icon: CustomIconWidget(
                          iconName: 'shopping_bag',
                          color: AppTheme.primary,
                          size: 18,
                        ),
                        label: const Text('Continue Shopping'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.primary,
                          side: const BorderSide(color: AppTheme.borderLight),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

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
          ],
        ),
      ),
    );
  }
}

class _SuccessHeader extends StatelessWidget {
  final AnimationController checkController;
  final AnimationController confettiController;
  final Animation<double> checkScale;
  final Animation<double> checkOpacity;

  const _SuccessHeader({
    required this.checkController,
    required this.confettiController,
    required this.checkScale,
    required this.checkOpacity,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 160,
          height: 160,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Confetti dots
              AnimatedBuilder(
                animation: confettiController,
                builder: (context, _) => CustomPaint(
                  size: const Size(160, 160),
                  painter: _ConfettiPainter(progress: confettiController.value),
                ),
              ),
              // Check circle
              AnimatedBuilder(
                animation: checkController,
                builder: (context, _) => FadeTransition(
                  opacity: checkOpacity,
                  child: ScaleTransition(
                    scale: checkScale,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryContainer,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.primary.withAlpha(77),
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 40,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Thank You!',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Your order has been placed successfully.',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppTheme.primary,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'We have received your order and it is being processed.',
          style: TextStyle(fontSize: 14, color: Color(0xFF666666)),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final double progress;
  _ConfettiPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final colors = [
      AppTheme.primary,
      AppTheme.primaryLight,
      const Color(0xFF81C784),
      const Color(0xFFA5D6A7),
    ];
    final random = math.Random(42);

    for (int i = 0; i < 12; i++) {
      final angle = (i / 12) * math.pi * 2 + progress * math.pi * 2;
      final radius = 55 + math.sin(progress * math.pi * 2 + i) * 15;
      final x = size.width / 2 + math.cos(angle) * radius;
      final y = size.height / 2 + math.sin(angle) * radius;

      final paint = Paint()
        ..color = colors[i % colors.length].withAlpha(179)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(x, y), 3.5, paint);
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.progress != progress;
}

class _OrderInfoStrip extends StatelessWidget {
  final String orderId;
  final String orderDate;
  final double grandTotal;

  const _OrderInfoStrip({
    required this.orderId,
    required this.orderDate,
    required this.grandTotal,
  });

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: isWide
          ? Row(
              children: [
                Expanded(
                  child: _InfoCell(
                    icon: 'receipt_long',
                    label: 'Order ID',
                    value: orderId,
                    isCopyable: true,
                  ),
                ),
                Container(width: 1, height: 80, color: AppTheme.borderLight),
                Expanded(
                  child: _InfoCell(
                    icon: 'calendar_today',
                    label: 'Order Date',
                    value: orderDate,
                  ),
                ),
                Container(width: 1, height: 80, color: AppTheme.borderLight),
                Expanded(
                  child: _InfoCell(
                    icon: 'currency_rupee',
                    label: 'Total Amount',
                    value: '₹${grandTotal.toStringAsFixed(2)}',
                    valueColor: AppTheme.primary,
                    subtitle: '(Paid Successfully)',
                  ),
                ),
              ],
            )
          : Column(
              children: [
                _InfoCell(
                  icon: 'receipt_long',
                  label: 'Order ID',
                  value: orderId,
                  isCopyable: true,
                ),
                const Divider(height: 1, color: AppTheme.borderLight),
                _InfoCell(
                  icon: 'calendar_today',
                  label: 'Order Date',
                  value: orderDate,
                ),
                const Divider(height: 1, color: AppTheme.borderLight),
                _InfoCell(
                  icon: 'currency_rupee',
                  label: 'Total Amount',
                  value: '₹${grandTotal.toStringAsFixed(2)}',
                  valueColor: AppTheme.primary,
                  subtitle: '(Paid Successfully)',
                ),
              ],
            ),
    );
  }
}

class _InfoCell extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  final Color? valueColor;
  final String? subtitle;
  final bool isCopyable;

  const _InfoCell({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.subtitle,
    this.isCopyable = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppTheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: CustomIconWidget(
              iconName: icon,
              color: AppTheme.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF888888),
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        value,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: valueColor ?? const Color(0xFF1A1A1A),
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    if (isCopyable)
                      GestureDetector(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: value));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Order ID copied!'),
                              duration: Duration(seconds: 1),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        child: CustomIconWidget(
                          iconName: 'content_copy',
                          color: const Color(0xFF888888),
                          size: 16,
                        ),
                      ),
                  ],
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF888888),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DeliveryAddressCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'location_on',
                color: AppTheme.primary,
                size: 18,
              ),
              const SizedBox(width: 8),
              const Text(
                'Delivery Address',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Suman G',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'H.No 12-3-456, Street No. 5,\nKukatpally, Hyderabad,\nTelangana - 500072\nIndia',
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF555555),
              height: 1.6,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Phone: +91 98765 43210',
            style: TextStyle(fontSize: 13, color: Color(0xFF555555)),
          ),
        ],
      ),
    );
  }
}

class _OrderSummaryCard extends StatelessWidget {
  final List<CartItemModel> items;
  final double grandTotal;

  const _OrderSummaryCard({required this.items, required this.grandTotal});

  @override
  Widget build(BuildContext context) {
    // Use mock items if cart was already cleared
    final displayItems = items.isNotEmpty ? items : _mockDisplayItems();

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CustomIconWidget(
                    iconName: 'shopping_bag',
                    color: AppTheme.primary,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Order Summary',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  const Text(
                    'View Details',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  CustomIconWidget(
                    iconName: 'arrow_forward',
                    color: AppTheme.primary,
                    size: 14,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Product thumbnails
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: displayItems
                .map((item) => _ProductThumb(item: item))
                .toList(),
          ),
        ],
      ),
    );
  }

  List<CartItemModel> _mockDisplayItems() {
    // Fallback mock for display when cart is cleared
    return [];
  }
}

class _ProductThumb extends StatelessWidget {
  final CartItemModel item;

  const _ProductThumb({required this.item});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.borderLight),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: CustomImageWidget(
                  imageUrl: item.product.imageUrl,
                  width: 72,
                  height: 72,
                  fit: BoxFit.contain,
                  semanticLabel: item.product.semanticLabel,
                ),
              ),
            ),
            Positioned(
              top: -6,
              right: -6,
              child: Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(
                  color: AppTheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    'x${item.quantity}',
                    style: const TextStyle(
                      fontSize: 9,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: 72,
          child: Text(
            item.product.itemName,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A1A1A),
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Text(
          '₹${item.product.price.toStringAsFixed(0)}',
          style: const TextStyle(
            fontSize: 11,
            color: AppTheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _PaymentDetailsCard extends StatelessWidget {
  final String paymentId;
  final String transactionId;
  final String orderDate;
  final double grandTotal;

  const _PaymentDetailsCard({
    required this.paymentId,
    required this.transactionId,
    required this.orderDate,
    required this.grandTotal,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'credit_card',
                color: AppTheme.primary,
                size: 18,
              ),
              const SizedBox(width: 8),
              const Text(
                'Payment Details',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _PayRow(
            label: 'Payment Method',
            value: 'Razorpay (UPI)',
            badge: 'Paid',
          ),
          const SizedBox(height: 10),
          _PayRow(label: 'Payment ID', value: paymentId),
          const SizedBox(height: 10),
          _PayRow(label: 'Transaction ID', value: transactionId),
          const SizedBox(height: 10),
          _PayRow(label: 'Payment Date', value: orderDate),
          const SizedBox(height: 10),
          _PayRow(
            label: 'Amount Paid',
            value: '₹${grandTotal.toStringAsFixed(2)}',
            valueColor: AppTheme.primary,
            isBold: true,
          ),
        ],
      ),
    );
  }
}

class _PayRow extends StatelessWidget {
  final String label;
  final String value;
  final String? badge;
  final Color? valueColor;
  final bool isBold;

  const _PayRow({
    required this.label,
    required this.value,
    this.badge,
    this.valueColor,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: Color(0xFF888888)),
          ),
        ),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
                    color: valueColor ?? const Color(0xFF1A1A1A),
                  ),
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryContainer,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppTheme.primary.withAlpha(77)),
                  ),
                  child: Text(
                    badge!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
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
