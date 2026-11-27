
import 'package:flutter/material.dart';

class HoodieColor {
  final String name;
  final Color color;

  const HoodieColor({
    required this.name,
    required this.color,
  });
}

class HoodieMeasurements {
  final double chest;
  final double length;
  final double sleeve;

  const HoodieMeasurements({
    required this.chest,
    required this.length,
    required this.sleeve,
  });
}

class HoodieProduct {
  final String id;
  final String name;
  final double price;
  final String description;
  final List<HoodieColor> availableColors;
  final Map<String, HoodieMeasurements> measurements;

  const HoodieProduct({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.availableColors,
    required this.measurements,
  });
}
