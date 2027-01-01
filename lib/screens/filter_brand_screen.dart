import 'package:flutter/material.dart';
import 'package:otlop_app/models/brand_model.dart';
import 'package:otlop_app/screens/restaurant_details_screen.dart';

/// Kept for the old Costa entry point. The real screen is
/// [RestaurantDetailsScreen], driven by the selected brand from the API.
class FilterBrandScreen extends StatelessWidget {
  const FilterBrandScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const RestaurantDetailsScreen(
      brand: BrandModel(id: 2, name: 'Costa'),
    );
  }
}
