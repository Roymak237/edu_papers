// colors.dart - Educational theme colors for EduPapers
import 'package:flutter/material.dart';

class EduColors {
  // Primary Educational Colors - Deep blues and teals for trust and learning
  static const Color primaryBlue = Color(0xFF1e3a8a); // Deep blue for trust
  static const Color primaryBlueLight = Color(0xFF3b82f6); // Lighter blue
  static const Color primaryBlueDark = Color(0xFF1e40af); // Darker blue
  
  // Secondary Colors - Teal for growth and freshness
  static const Color secondaryTeal = Color(0xFF0891b2); // Vibrant teal
  static const Color secondaryTealLight = Color(0xFF06b6d4); // Light teal
  static const Color secondaryTealDark = Color(0xFF0e7490); // Dark teal
  
  // Accent Colors - Purple for creativity and wisdom
  static const Color accentPurple = Color(0xFF7c3aed); // Creative purple
  static const Color accentPurpleLight = Color(0xFFa855f7); // Light purple
  static const Color accentPurpleDark = Color(0xFF6d28d9); // Dark purple
  
  // Semantic Colors
  static const Color success = Color(0xFF059669); // Green for achievements
  static const Color successLight = Color(0xFF10b981); // Light green
  static const Color warning = Color(0xFFd97706); // Amber for warnings
  static const Color warningLight = Color(0xFFf59e0b); // Light amber
  static const Color error = Color(0xFFdc2626); // Red for errors
  static const Color errorLight = Color(0xFFef4444); // Light red
  
  // Neutral Colors
  static const Color background = Color(0xFFf8fafc); // Light background
  static const Color surface = Color(0xFFffffff); // Card surfaces
  static const Color surfaceVariant = Color(0xFFF1F5F9); // Subtle surfaces
  static const Color outline = Color(0xFFe2e8f0); // Borders
  static const Color onSurface = Color(0xFF1e293b); // Text on surfaces
  static const Color onSurfaceVariant = Color(0xFF64748b); // Secondary text
  
  // Content Type Colors (Beautiful and distinct)
  static const Color pastPaper = Color(0xFF3b82f6); // Blue for assignments
  static const Color notes = Color(0xFF10b981); // Green for notes
  static const Color answerSheet = Color(0xFFf59e0b); // Amber for solutions
  static const Color quiz = Color(0xFF8b5cf6); // Purple for quizzes
  
  // Gradients for beautiful backgrounds
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1e3a8a), Color(0xFF3b82f6), Color(0xFF06b6d4)],
  );
  
  static const LinearGradient secondaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0891b2), Color(0xFF06b6d4), Color(0xFF22d3ee)],
  );
  
  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF7c3aed), Color(0xFFa855f7), Color(0xFFc084fc)],
  );
  
  // Card gradients for subtle depth
  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFffffff), Color(0xFFF8fafc)],
  );
  
  // Authentication screen gradients
  static const LinearGradient authGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF1e3a8a), // Deep blue
      Color(0xFF3b82f6), // Bright blue
      Color(0xFF06b6d4), // Teal
    ],
  );
  
  // Onboarding gradient - inspiring and welcoming
  static const LinearGradient onboardingGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF7c3aed), // Purple
      Color(0xFF8b5cf6), // Light purple
      Color(0xFF06b6d4), // Teal
    ],
  );
  
  // Admin theme colors (more professional than harsh red)
  static const Color adminPrimary = Color(0xFF6366f1); // Indigo for admin
  static const Color adminPrimaryDark = Color(0xFF4f46e5); // Dark indigo
  static const Color adminAccent = Color(0xFF8b5cf6); // Purple accent
  
  // Helper methods for color variations
  static Color withOpacity(Color color, double opacity) {
    return color.withValues(alpha: opacity);
  }
  
  static Color lighten(Color color, [double amount = 0.1]) {
    final hsl = HSLColor.fromColor(color);
    final lightness = (hsl.lightness + amount).clamp(0.0, 1.0);
    return hsl.withLightness(lightness).toColor();
  }
  
  static Color darken(Color color, [double amount = 0.1]) {
    final hsl = HSLColor.fromColor(color);
    final lightness = (hsl.lightness - amount).clamp(0.0, 1.0);
    return hsl.withLightness(lightness).toColor();
  }
}