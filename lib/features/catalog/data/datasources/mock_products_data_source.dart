
import 'package:flutter/material.dart';

import '../../domain/models/hoodie_product.dart';

class MockProducts {
  MockProducts._();

  static const List<String> sizes = [
    'S',
    'M',
    'L',
    'XL',
  ];

  // Shared measurements for regular hoodies.
  static const Map<String, HoodieMeasurements> _regularMeasurements = {
    'S': HoodieMeasurements(chest: 54, length: 65, sleeve: 58),
    'M': HoodieMeasurements(chest: 57, length: 68, sleeve: 60),
    'L': HoodieMeasurements(chest: 60, length: 71, sleeve: 62),
    'XL': HoodieMeasurements(chest: 63, length: 74, sleeve: 64),
  };

  // Shared measurements for oversized hoodies.
  static const Map<String, HoodieMeasurements> _oversizedMeasurements = {
    'S': HoodieMeasurements(chest: 55, length: 66, sleeve: 58),
    'M': HoodieMeasurements(chest: 58, length: 69, sleeve: 60),
    'L': HoodieMeasurements(chest: 61, length: 72, sleeve: 62),
    'XL': HoodieMeasurements(chest: 64, length: 75, sleeve: 64),
  };

  static const List<HoodieProduct> products = [
    HoodieProduct(
      id: 'hoodie_01',
      name: 'Heather Grey Hoodie',
      price: 1250,
      description:
          'A premium heavyweight fleece hoodie with a relaxed silhouette and soft brushed interior.',
      availableColors: [
        HoodieColor(name: 'Heather Grey', color: Color(0xFF92918E)),
        HoodieColor(name: 'Charcoal', color: Color(0xFF41413F)),
        HoodieColor(name: 'Cream', color: Color(0xFFE5DFD2)),
        HoodieColor(name: 'Black', color: Color(0xFF292929)),
      ],
      measurements: _regularMeasurements,
    ),

    HoodieProduct(
      id: 'hoodie_02',
      name: 'Cocoa Brown Hoodie',
      price: 1390,
      description:
          'An everyday oversized hoodie in a warm cocoa tone, made for effortless layering.',
      availableColors: [
        HoodieColor(name: 'Cocoa Brown', color: Color(0xFF795442)),
        HoodieColor(name: 'Sand', color: Color(0xFFC5A98B)),
        HoodieColor(name: 'Espresso', color: Color(0xFF49352B)),
        HoodieColor(name: 'Cream', color: Color(0xFFE5DFD2)),
      ],
      measurements: _oversizedMeasurements,
    ),

    HoodieProduct(
      id: 'hoodie_03',
      name: 'Cobalt Blue Hoodie',
      price: 1450,
      description:
          'A bold cobalt blue hoodie with a comfortable oversized fit and premium fleece texture.',
      availableColors: [
        HoodieColor(name: 'Cobalt Blue', color: Color(0xFF315FAD)),
        HoodieColor(name: 'Navy', color: Color(0xFF263A5A)),
        HoodieColor(name: 'Ice Grey', color: Color(0xFFB8C0C8)),
        HoodieColor(name: 'Black', color: Color(0xFF292929)),
      ],
      measurements: _regularMeasurements,
    ),

    HoodieProduct(
      id: 'hoodie_04',
      name: 'Vibrant Orange Hoodie',
      price: 1320,
      description:
          'A vibrant orange statement hoodie with a soft heavyweight construction and modern shape.',
      availableColors: [
        HoodieColor(name: 'Vibrant Orange', color: Color(0xFFE87935)),
        HoodieColor(name: 'Rust', color: Color(0xFFAC5032)),
        HoodieColor(name: 'Cream', color: Color(0xFFE5DFD2)),
        HoodieColor(name: 'Dark Brown', color: Color(0xFF503B30)),
      ],
      measurements: _oversizedMeasurements,
    ),

    HoodieProduct(
      id: 'hoodie_05',
      name: 'Classic Black Hoodie',
      price: 1290,
      description:
          'A timeless black hoodie with a clean design and soft heavyweight fleece.',
      availableColors: [
        HoodieColor(name: 'Black', color: Color(0xFF292929)),
        HoodieColor(name: 'Charcoal', color: Color(0xFF41413F)),
        HoodieColor(name: 'Grey', color: Color(0xFF92918E)),
      ],
      measurements: _regularMeasurements,
    ),

    HoodieProduct(
      id: 'hoodie_06',
      name: 'Soft Cream Hoodie',
      price: 1350,
      description:
          'A minimal cream hoodie with a relaxed fit and a soft brushed interior.',
      availableColors: [
        HoodieColor(name: 'Cream', color: Color(0xFFE5DFD2)),
        HoodieColor(name: 'Beige', color: Color(0xFFCDBDA7)),
        HoodieColor(name: 'White', color: Color(0xFFF3F0E9)),
      ],
      measurements: _oversizedMeasurements,
    ),

    HoodieProduct(
      id: 'hoodie_07',
      name: 'Olive Green Hoodie',
      price: 1420,
      description:
          'An earthy olive hoodie with a relaxed silhouette and premium fleece fabric.',
      availableColors: [
        HoodieColor(name: 'Olive', color: Color(0xFF687052)),
        HoodieColor(name: 'Forest Green', color: Color(0xFF344B3C)),
        HoodieColor(name: 'Sand', color: Color(0xFFC5A98B)),
      ],
      measurements: _regularMeasurements,
    ),

    HoodieProduct(
      id: 'hoodie_08',
      name: 'Dusty Pink Hoodie',
      price: 1380,
      description:
          'A soft dusty pink hoodie designed for everyday comfort and effortless styling.',
      availableColors: [
        HoodieColor(name: 'Dusty Pink', color: Color(0xFFC98E91)),
        HoodieColor(name: 'Blush', color: Color(0xFFE5BFC0)),
        HoodieColor(name: 'Cream', color: Color(0xFFE5DFD2)),
      ],
      measurements: _oversizedMeasurements,
    ),

    HoodieProduct(
      id: 'hoodie_09',
      name: 'Deep Burgundy Hoodie',
      price: 1490,
      description:
          'A rich burgundy hoodie with a modern oversized fit and heavyweight feel.',
      availableColors: [
        HoodieColor(name: 'Burgundy', color: Color(0xFF713A45)),
        HoodieColor(name: 'Wine', color: Color(0xFF542C39)),
        HoodieColor(name: 'Black', color: Color(0xFF292929)),
      ],
      measurements: _oversizedMeasurements,
    ),

    HoodieProduct(
      id: 'hoodie_10',
      name: 'Midnight Navy Hoodie',
      price: 1390,
      description:
          'A deep navy hoodie with a versatile design and soft premium fleece.',
      availableColors: [
        HoodieColor(name: 'Navy', color: Color(0xFF263A5A)),
        HoodieColor(name: 'Cobalt', color: Color(0xFF315FAD)),
        HoodieColor(name: 'Ice Grey', color: Color(0xFFB8C0C8)),
      ],
      measurements: _regularMeasurements,
    ),

    HoodieProduct(
      id: 'hoodie_11',
      name: 'Warm Sand Hoodie',
      price: 1340,
      description:
          'A warm sand-colored hoodie with a relaxed fit and minimal aesthetic.',
      availableColors: [
        HoodieColor(name: 'Sand', color: Color(0xFFC5A98B)),
        HoodieColor(name: 'Cocoa', color: Color(0xFF795442)),
        HoodieColor(name: 'Cream', color: Color(0xFFE5DFD2)),
      ],
      measurements: _regularMeasurements,
    ),

    HoodieProduct(
      id: 'hoodie_12',
      name: 'Lavender Hoodie',
      price: 1460,
      description:
          'A modern lavender hoodie with a soft fleece texture and comfortable fit.',
      availableColors: [
        HoodieColor(name: 'Lavender', color: Color(0xFF9D91B9)),
        HoodieColor(name: 'Lilac', color: Color(0xFFC2B5D5)),
        HoodieColor(name: 'White', color: Color(0xFFF3F0E9)),
      ],
      measurements: _oversizedMeasurements,
    ),
  ];
}
