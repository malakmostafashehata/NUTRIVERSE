
import 'package:flutter/material.dart';

/// Selected bottom bar tab:
/// 0 = Home
/// 1 = Profile
/// 2 = Chat
/// 3 = Community
/// 4 = Cart
final tabIndex = ValueNotifier<int>(0);

/// Profile summary the diet coach reads when a question is sent.
String coachContext = '';

/// Light / dark choice, changed from the profile page.
final appThemeMode = ValueNotifier<ThemeMode>(ThemeMode.system);
