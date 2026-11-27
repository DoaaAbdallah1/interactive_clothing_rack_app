import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../../../../shared/widgets/interactive_garment_widget.dart';
import '../../data/datasources/mock_products_data_source.dart';
import '../../domain/models/hoodie_product.dart';
import 'product_details_screen.dart';

class RackScreen extends StatefulWidget {
  const RackScreen({super.key});

  @override
  State<RackScreen> createState() => _RackScreenState();
}

class _RackScreenState extends State<RackScreen> with TickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _swayController;
  late final AnimationController _frontController;

  int _selectedIndex = 0;
  int _bagCount = 0;

  double _currentPage = 0;
  double _lastScrollPosition = 0;
  double _swayDirection = 1;

  // The selected hoodie starts sideways and turns to the front.
  static const double _sideAngle = 1.35;

  bool get _isFrontView => _frontController.value >= 0.98;

  @override
  void initState() {
    super.initState();

    _pageController = PageController(viewportFraction: 0.46);

    _swayController = AnimationController.unbounded(vsync: this, value: 0);

    _frontController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
      reverseDuration: const Duration(milliseconds: 450),
    );

    _pageController.addListener(_handlePageScroll);
  }

  // Updates the current page while scrolling.
  void _handlePageScroll() {
    if (!_pageController.hasClients) return;

    final page = _pageController.page ?? _selectedIndex.toDouble();

    if ((page - _currentPage).abs() < 0.001) return;

    setState(() {
      _currentPage = page;
    });
  }

  // Plays a damped spring motion after the rack stops moving.
  void _playSway() {
    _swayController.animateWith(
      SpringSimulation(
        const SpringDescription(mass: 1, stiffness: 180, damping: 9),
        _swayController.value,
        0,
        1.4 * _swayDirection,
      ),
    );
  }

  // Handles horizontal rack movement.
  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0) return false;

    if (notification is ScrollStartNotification) {
      // Returning to the sideways rack state when the user drags.
      if (_frontController.value > 0) {
        _frontController.reverse();
      }
    }

    if (notification is ScrollUpdateNotification) {
      final currentPosition = notification.metrics.pixels;

      if (currentPosition > _lastScrollPosition) {
        _swayDirection = -1;
      } else if (currentPosition < _lastScrollPosition) {
        _swayDirection = 1;
      }

      _lastScrollPosition = currentPosition;
    }

    if (notification is ScrollEndNotification) {
      _playSway();
    }

    return false;
  }

  // Handles the two-step garment interaction.
  Future<void> _handleGarmentTap(int index) async {
    if (index != _selectedIndex) {
      _frontController.reverse();

      await _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeOutCubic,
      );

      return;
    }

    // First tap: turn the selected hoodie to the front.
    if (_frontController.value < 0.98) {
      await _frontController.animateTo(1, curve: Curves.easeOutBack);

      return;
    }

    // Second tap: open the product details.
    await _openDetails(index);
  }

  Future<void> _openDetails(int index) async {
    final result = await Navigator.push<bool>(
      context,
      PageRouteBuilder<bool>(
        transitionDuration: const Duration(milliseconds: 550),
        reverseTransitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (context, animation, secondaryAnimation) {
          return ProductDetailsScreen(product: MockProducts.products[index]);
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final slideAnimation =
              Tween<Offset>(
                begin: const Offset(0, 0.08),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              );

          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: slideAnimation, child: child),
          );
        },
      ),
    );

    if (!mounted) return;

    if (result == true) {
      setState(() {
        _bagCount++;
      });
    }
  }

  @override
  void dispose() {
    _pageController
      ..removeListener(_handlePageScroll)
      ..dispose();

    _swayController.dispose();
    _frontController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = MockProducts.products[_selectedIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F0),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            const SizedBox(height: 14),
            _buildCollectionSubtitle(),
            const SizedBox(height: 25),
            _buildCategories(),
            const SizedBox(height: 25),
            Expanded(child: _buildRack()),
            _buildProductInfo(product),
            const SizedBox(height: 22),
          ],
        ),
      ),
    );
  }

  // Builds the top app bar.
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Row(
        children: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.search_rounded, size: 24),
            color: const Color(0xFF292823),
          ),
          const Spacer(),
          const Text(
            'Offday',
            style: TextStyle(
              color: Color(0xFF292823),
              fontSize: 30,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.5,
            ),
          ),
          const Spacer(),
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.shopping_bag_outlined, size: 24),
                color: const Color(0xFF292823),
              ),
              if (_bagCount > 0)
                Positioned(
                  top: 3,
                  right: 3,
                  child: Container(
                    width: 17,
                    height: 17,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color(0xFF292823),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$_bagCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // Builds the collection subtitle.
  Widget _buildCollectionSubtitle() {
    return const Text(
      'NEW COLLECTION  •  HEAVYWEIGHT FLEECE',
      style: TextStyle(
        fontSize: 9,
        letterSpacing: 2,
        fontWeight: FontWeight.w500,
        color: Color(0xFF89877F),
      ),
    );
  }

  // Builds the category selector.
  Widget _buildCategories() {
    const categories = ['ALL', 'HOODIES', 'ESSENTIALS', 'NEW IN'];

    return SizedBox(
      height: 30,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 26),
        itemBuilder: (context, index) {
          final isSelected = index == 0;

          return Column(
            children: [
              Text(
                categories[index],
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 1,
                  color: isSelected
                      ? const Color(0xFF292823)
                      : const Color(0xFF9B9991),
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
              const SizedBox(height: 7),
              if (isSelected)
                Container(width: 18, height: 2, color: const Color(0xFF292823)),
            ],
          );
        },
      ),
    );
  }

  // Builds the interactive clothes rack.
  Widget _buildRack() {
    return AnimatedBuilder(
      animation: Listenable.merge([_swayController, _frontController]),
      builder: (context, child) {
        return Stack(
          clipBehavior: Clip.none,
          children: [
            // The braided rope is painted behind the hangers.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: CustomPaint(
                size: const Size(double.infinity, 12),
                painter: _RackRopePainter(sway: _swayController.value),
              ),
            ),

            NotificationListener<ScrollNotification>(
              onNotification: _handleScrollNotification,
              child: PageView.builder(
                controller: _pageController,
                itemCount: MockProducts.products.length,
                onPageChanged: (index) {
                  setState(() {
                    _selectedIndex = index;
                  });

                  if (_frontController.value > 0) {
                    _frontController.reverse();
                  }
                },
                itemBuilder: (context, index) {
                  final product = MockProducts.products[index];

                  final offset = index - _currentPage;
                  final isSelected = index == _selectedIndex;

                  // Only the selected garment turns to the front.
                  final frontProgress = isSelected
                      ? _frontController.value
                      : 0.0;

                  final sideRotation = _sideAngle;

                  final rotationY = isSelected
                      ? _lerp(sideRotation, 0, frontProgress)
                      : sideRotation;

                  // Add a small swinging motion to the selected hanger.
                  final centerWeight = (1 - offset.abs())
                      .clamp(0.0, 1.0)
                      .toDouble();

                  final swayRotation =
                      _swayController.value * centerWeight * 0.10;

                  final finalRotation =
                      (rotationY + swayRotation * (1 - frontProgress))
                          .clamp(0.0, 1.5)
                          .toDouble();

                  // Neighbouring garments move away from the selected one.
                  final sideDirection = offset.sign;

                  final neighborTranslation =
                      !isSelected && _frontController.value > 0
                      ? sideDirection * 30 * _frontController.value
                      : 0.0;

                  final scale = isSelected
                      ? _lerp(0.98, 1.12, frontProgress)
                      : (1.04 - offset.abs() * 0.04)
                            .clamp(0.96, 1.04)
                            .toDouble();

                  final opacity = isSelected
                      ? 1.0
                      : (1 - _frontController.value * 0.12)
                            .clamp(0.75, 1.0)
                            .toDouble();

                  return Align(
                    alignment: Alignment.topCenter,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _handleGarmentTap(index),
                      child: Transform.translate(
                        offset: Offset(neighborTranslation, 0),
                        child: Opacity(
                          opacity: opacity,
                          child: Transform.scale(
                            scale: scale,
                            alignment: Alignment.topCenter,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 1,
                              ),
                              child: InteractiveGarmentWidget(
                                color: product.availableColors.first.color,
                                rotationY: finalRotation,
                                showPriceTag: isSelected,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  double _lerp(double begin, double end, double progress) {
    return begin + (end - begin) * progress;
  }

  // Builds the selected product information.
  Widget _buildProductInfo(HoodieProduct product) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        final slide = Tween<Offset>(
          begin: const Offset(0, 0.15),
          end: Offset.zero,
        ).animate(animation);

        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: slide, child: child),
        );
      },
      child: Column(
        key: ValueKey(product.id),
        children: [
          Text(
            product.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF292823),
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            '${product.price.toStringAsFixed(0)} EGP',
            style: const TextStyle(color: Color(0xFF77746D), fontSize: 13),
          ),
          const SizedBox(height: 12),
          AnimatedBuilder(
  animation: _frontController,
  builder: (context, child) {
    final isFront = _frontController.value >= 0.98;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Text(
        isFront
            ? 'Tap again to look closer'
            : 'TAP TO EXPLORE',
        key: ValueKey(isFront),
        style: const TextStyle(
          color: Color(0xFF929087),
          fontSize: 9,
          letterSpacing: 2,
        ),
      ),
    );
  },
),
          const SizedBox(height: 10),
          Text(
            '${_selectedIndex + 1}  /  '
            '${MockProducts.products.length}',
            style: const TextStyle(
              color: Color(0xFF292823),
              fontSize: 10,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// Draws a braided rope with a soft shadow and subtle dynamic sag.
class _RackRopePainter extends CustomPainter {
  final double sway;

  const _RackRopePainter({required this.sway});

  @override
  void paint(Canvas canvas, Size size) {
    final centerSway = sway.clamp(-0.8, 0.8);

    final path = Path()
      ..moveTo(0, 2)
      ..quadraticBezierTo(
        size.width * 0.5,
        5 + centerSway * 1.2,
        size.width,
        2,
      );

    // Soft shadow below the rope.
    canvas.drawShadow(path, Colors.black.withValues(alpha: 0.13), 3, false);

    // Main rope body.
    final ropePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFE9E3D8), Color(0xFFD5CEC2), Color(0xFFBDB4A6)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(path, ropePaint);

    // Fine highlight along the upper edge.
    final highlightPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.85);

    final highlightPath = Path()
      ..moveTo(0, 0.8)
      ..quadraticBezierTo(
        size.width * 0.5,
        3.5 + centerSway * 1.2,
        size.width,
        0.8,
      );

    canvas.drawPath(highlightPath, highlightPaint);

    // Repeated diagonal strokes create a braided texture.
    final metrics = path.computeMetrics();

    final hatchLight = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFF7F2E9).withValues(alpha: 0.9);

    final hatchDark = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.65
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF9E9588).withValues(alpha: 0.65);

    for (final metric in metrics) {
      for (double distance = 3; distance < metric.length; distance += 7) {
        final tangent = metric.getTangentForOffset(distance);

        if (tangent == null) continue;

        final point = tangent.position;
        final direction = tangent.vector;

        final normal = Offset(-direction.dy, direction.dx);

        final start = point - normal * 1.1;
        final end = point + normal * 1.1;

        canvas.drawLine(
          start,
          end,
          (distance ~/ 7).isEven ? hatchLight : hatchDark,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RackRopePainter oldDelegate) {
    return oldDelegate.sway != sway;
  }
}
