import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../domain/models/home_hero_slide.dart';

/// Curated promotional slides for the home hero carousel.
const List<HomeHeroSlide> kHomeHeroSlides = <HomeHeroSlide>[
  HomeHeroSlide(
    id: 'deal-days',
    eyebrow: 'ShopZone deal days',
    badge: 'Up to 40% off',
    title: 'Savings that land\nat your door.',
    subtitle:
        'Top-rated headphones, laptops, home upgrades and everyday '
        'essentials at their best prices of the season.',
    primaryLabel: "Shop today's deals",
    primaryRoute: AppRoutes.deals,
    secondaryLabel: 'Explore electronics',
    secondaryRoute: '/category/electronics',
    imageUrl:
        'https://images.unsplash.com/photo-1505740420928-5e560c06d30e'
        '?auto=format&fit=crop&w=1600&q=80',
    gradient: <Color>[Color(0xFF131921), Color(0xFF243B53)],
  ),
  HomeHeroSlide(
    id: 'new-arrivals',
    eyebrow: 'Just landed',
    badge: 'New this week',
    title: 'Fresh picks for\nyour everyday.',
    subtitle:
        'Meet the newest arrivals from the brands shoppers already love, '
        'across tech, style, home and more.',
    primaryLabel: 'Shop new arrivals',
    primaryRoute: AppRoutes.newArrivals,
    secondaryLabel: 'Browse departments',
    secondaryRoute: AppRoutes.categories,
    imageUrl:
        'https://images.unsplash.com/photo-1496181133206-80ce9b88a853'
        '?auto=format&fit=crop&w=1600&q=80',
    gradient: <Color>[Color(0xFF10202E), Color(0xFF1F4257)],
  ),
  HomeHeroSlide(
    id: 'home-kitchen',
    eyebrow: 'Home & Kitchen',
    badge: 'Up to 30% off',
    title: 'Small upgrades,\nbetter mornings.',
    subtitle:
        'Pour-over coffee sets, countertop espresso and softer bedding for '
        'the rooms you use most.',
    primaryLabel: 'Shop Home & Kitchen',
    primaryRoute: '/category/home-kitchen',
    secondaryLabel: 'See all departments',
    secondaryRoute: AppRoutes.categories,
    imageUrl:
        'https://images.unsplash.com/photo-1616486338812-3dadae4b4ace'
        '?auto=format&fit=crop&w=1600&q=80',
    gradient: <Color>[Color(0xFF1D1A16), Color(0xFF4A3B2A)],
  ),
  HomeHeroSlide(
    id: 'sports-outdoors',
    eyebrow: 'Sports & Outdoors',
    badge: 'Gear up for less',
    title: 'Move more.\nSpend less.',
    subtitle:
        'Yoga mats, adjustable dumbbells and hydration gear for home '
        'workouts and weekends outside.',
    primaryLabel: 'Shop sports & outdoors',
    primaryRoute: '/category/sports',
    secondaryLabel: "See today's deals",
    secondaryRoute: AppRoutes.deals,
    imageUrl:
        'https://images.unsplash.com/photo-1601925260368-ae2f83cf8b7f'
        '?auto=format&fit=crop&w=1600&q=80',
    gradient: <Color>[Color(0xFF0E2A26), Color(0xFF1B5A4B)],
  ),
];
