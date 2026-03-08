import 'package:flutter/material.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/camera/camera_screen.dart';
import '../screens/story/story_player_screen.dart';
import '../screens/food/food_nearby_screen.dart';
import '../screens/map/map_view_screen.dart';

class AppRoutes {
  static const onboarding = "/";
  static const camera = "/camera";
  static const story = "/story";
  static const food = "/food";
  static const map = "/map";

  static Map<String, WidgetBuilder> routes = {
    onboarding: (_) => const OnboardingScreen(),
    camera: (_) => const CameraScreen(),
    story: (_) => const StoryPlayerScreen(),
    food: (_) => const FoodNearbyScreen(),
    map: (_) => const MapViewScreen(),
  };
}