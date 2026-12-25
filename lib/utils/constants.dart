// Add these constants at the top of the file, after the imports
import 'package:flutter/material.dart' ;

class AnimationPaths {
  static const String aiPulse = 'assets/animations/ai-pulse.json';
  static const String connecting = 'assets/animations/connecting.json';
  static const String disconnecting = 'assets/animations/disconnecting.json';
}

class UIConstants {
  static const Color primaryColor = Color(0xFF00D4FF);
  static const Color backgroundColor = Color(0xFF1A1A1A);
  static const Color borderColor = Color(0xFF333333);
  
  static const double buttonWidth = 200.0;
  static const double buttonHeight = 60.0;
  static const double borderRadius = 30.0;
  static const double iconSize = 20.0;
  static const double fontSize = 16.0;
  static const double smallFontSize = 14.0;
  
  static const EdgeInsets buttonPadding = EdgeInsets.symmetric(horizontal: 24, vertical: 12);
  static const EdgeInsets contentPadding = EdgeInsets.symmetric(horizontal: 8);
}