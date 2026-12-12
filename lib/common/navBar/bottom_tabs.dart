import 'package:flutter/material.dart';
import '../../features/chat/screen /chat_screen.dart';
import '../../features/home /screen/home_screen.dart';
import '../../features/nutrition/screen/nutrition_screen.dart';
import '../../features/profile /screen/profile_screen.dart';
import '../../features/screen/features_screen.dart';
import 'bottom_tab_item.dart';

final List<BottomTabItem> bottomTabs = [
  BottomTabItem(
    label: "Home",
    icon: Icon(Icons.home),
    page: HomeScreen(),
    isCenter: true,
  ),
  BottomTabItem(
    label: "Feature",
    icon: Icon(Icons.fitness_center),
    page: FeaturesScreen(),
  ),
  BottomTabItem(
    label: "Nutrition",
    icon: Icon(Icons.local_dining),
    page: NutritionScreen(),
  ),
  BottomTabItem(
    label: "Chat",
    icon: Icon(Icons.chat),
    page: ChatScreen(),
  ),
  BottomTabItem(
    label: "Profile",
    icon: Icon(Icons.person),
    page: ProfileScreen(),
  ),
];