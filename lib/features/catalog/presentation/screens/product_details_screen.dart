
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../shared/widgets/interactive_garment_widget.dart';
import '../../domain/models/hoodie_product.dart';

class ProductDetailsScreen extends StatefulWidget {
  final HoodieProduct product;

  const ProductDetailsScreen({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rotationController;

  late HoodieColor _selectedColor;

  String _selectedSize = 'M';

  double _angle = 0;
  double _animationStart = 0;
  double _animationEnd = 0;

  bool _isAdding = false;
  bool _addedSuccessfully = false;

  bool get _showBack => _angle >= math.pi / 2;

  HoodieMeasurements get _measurements {
    return widget.product.measurements[_selectedSize]!;
  }

  @override
  void initState() {
    super.initState();

    _selectedColor = widget.product.availableColors.first;

    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    )..addListener(_updateRotation);
  }

  void _updateRotation() {
    final progress = Curves.easeOutCubic.transform(
      _rotationController.value,
    );

    setState(() {
      _angle = _animationStart +
          (_animationEnd - _animationStart) * progress;
    });
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    _rotationController.stop();

    setState(() {
      _angle = (_angle + details.delta.dx * 0.012)
          .clamp(0.0, math.pi);
    });
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;

    double targetAngle;

    if (velocity.abs() > 350) {
      targetAngle = velocity > 0 ? math.pi : 0;
    } else {
      targetAngle = _angle >= math.pi / 2 ? math.pi : 0;
    }

    _animateTo(targetAngle);
  }

  void _animateTo(double targetAngle) {
    _animationStart = _angle;
    _animationEnd = targetAngle;

    final distance = (_animationEnd - _animationStart).abs();

    _rotationController.duration = Duration(
      milliseconds: (450 * distance / math.pi)
          .round()
          .clamp(120, 450),
    );

    _rotationController.forward(from: 0);
  }

  Future<void> _addToBag() async {
    if (_isAdding || _addedSuccessfully) return;

    setState(() {
      _isAdding = true;
    });

    await Future.delayed(
      const Duration(milliseconds: 850),
    );

    if (!mounted) return;

    setState(() {
      _isAdding = false;
      _addedSuccessfully = true;
    });

    await Future.delayed(
      const Duration(milliseconds: 500),
    );

    if (!mounted) return;

    Navigator.pop(context, true);
  }

  @override
  void dispose() {
    _rotationController
      ..removeListener(_updateRotation)
      ..dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final measurement = _measurements;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F0),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildGarmentViewer(),
                    const SizedBox(height: 24),
                    _buildProductInformation(),
                    const SizedBox(height: 27),
                    _buildColorSelector(),
                    const SizedBox(height: 27),
                    _buildSizeSelector(),
                    const SizedBox(height: 22),
                    _buildSizeGuide(measurement),
                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ),
            _buildAddButton(),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Header
  // ---------------------------------------------------------------------------

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 8,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 19,
            ),
          ),
          const Spacer(),
          const Text(
            'PRODUCT DETAILS',
            style: TextStyle(
              color: Color(0xFF292823),
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.favorite_border_rounded,
              size: 21,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Interactive garment viewer
  // ---------------------------------------------------------------------------

  Widget _buildGarmentViewer() {
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 0.92,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragUpdate: _onHorizontalDragUpdate,
            onHorizontalDragEnd: _onHorizontalDragEnd,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFECE9E1),
                borderRadius: BorderRadius.circular(4),
              ),
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  24,
                  12,
                  24,
                  8,
                ),
                child: InteractiveGarmentWidget(
                  color: _selectedColor.color,
                  rotationY: _angle,
                  showBack: _showBack,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Text(
            _showBack
                ? 'BACK  •  SWIPE TO TURN'
                : 'FRONT  •  SWIPE TO TURN',
            key: ValueKey(_showBack),
            style: const TextStyle(
              color: Color(0xFF77746D),
              fontSize: 9,
              letterSpacing: 2,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Product information
  // ---------------------------------------------------------------------------

  Widget _buildProductInformation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                widget.product.name,
                style: const TextStyle(
                  color: Color(0xFF292823),
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '${widget.product.price.toStringAsFixed(0)} EGP',
              style: const TextStyle(
                color: Color(0xFF292823),
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          widget.product.description,
          style: const TextStyle(
            color: Color(0xFF89877F),
            fontSize: 12,
            height: 1.7,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Color selector
  // ---------------------------------------------------------------------------

  Widget _buildColorSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('COLOR'),
        const SizedBox(height: 15),
        Wrap(
          spacing: 13,
          runSpacing: 12,
          children: widget.product.availableColors.map((color) {
            final isSelected =
                _selectedColor.name == color.name;

            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedColor = color;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 34,
                height: 34,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF292823)
                        : Colors.transparent,
                    width: 1.3,
                  ),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.color,
                    border: Border.all(
                      color: const Color(0xFFD5D0C6),
                      width: 0.5,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 9),
        Text(
          _selectedColor.name,
          style: const TextStyle(
            color: Color(0xFF89877F),
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Size selector
  // ---------------------------------------------------------------------------

  Widget _buildSizeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('SELECT SIZE'),
        const SizedBox(height: 14),
        Row(
          children: [
            for (final size in ['S', 'M', 'L', 'XL'])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedSize = size;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      height: 45,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _selectedSize == size
                            ? const Color(0xFF292823)
                            : Colors.transparent,
                        border: Border.all(
                          color: _selectedSize == size
                              ? const Color(0xFF292823)
                              : const Color(0xFFD8D4CA),
                        ),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        size,
                        style: TextStyle(
                          color: _selectedSize == size
                              ? Colors.white
                              : const Color(0xFF292823),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Size guide
  // ---------------------------------------------------------------------------

  Widget _buildSizeGuide(HoodieMeasurements measurement) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      switchInCurve: Curves.easeOutBack,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(
              begin: 0.94,
              end: 1,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: Container(
        key: ValueKey(_selectedSize),
        width: double.infinity,
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: const Color(0xFFECE9E1),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildSectionTitle('SIZE GUIDE'),
                const Spacer(),
                Text(
                  'SIZE $_selectedSize',
                  style: const TextStyle(
                    color: Color(0xFF89877F),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 19),
            Row(
              children: [
                Expanded(
                  child: _buildMeasurement(
                    'CHEST',
                    measurement.chest,
                  ),
                ),
                Expanded(
                  child: _buildMeasurement(
                    'LENGTH',
                    measurement.length,
                  ),
                ),
                Expanded(
                  child: _buildMeasurement(
                    'SLEEVE',
                    measurement.sleeve,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMeasurement(String title, double value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF89877F),
            fontSize: 9,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${value.toStringAsFixed(0)} cm',
          style: const TextStyle(
            color: Color(0xFF292823),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF292823),
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Add to bag
  // ---------------------------------------------------------------------------

  Widget _buildAddButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 18),
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton(
          onPressed: _isAdding || _addedSuccessfully
              ? null
              : _addToBag,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF292823),
            disabledBackgroundColor: const Color(0xFF292823),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: _isAdding
                ? const SizedBox(
                    key: ValueKey('loading'),
                    width: 19,
                    height: 19,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Row(
                    key: ValueKey(_addedSuccessfully),
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _addedSuccessfully
                            ? Icons.check_rounded
                            : Icons.shopping_bag_outlined,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        _addedSuccessfully
                            ? 'ADDED TO BAG'
                            : 'ADD TO BAG',
                        style: const TextStyle(
                          fontSize: 10,
                          letterSpacing: 1.8,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
