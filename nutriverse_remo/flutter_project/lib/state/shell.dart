import 'package:flutter/foundation.dart';

/// Selected bottom bar tab: 0 profile, 1 chat, 2 order.
final tabIndex = ValueNotifier<int>(0);

/// Profile summary the diet coach reads when a question is sent.
String coachContext = '';
