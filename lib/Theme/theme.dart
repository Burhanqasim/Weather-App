import 'package:flutter/material.dart';

final lightTheme = ThemeData(
  brightness: Brightness.light,
  primaryColor: Color(0xFF1a1a16),
  colorScheme: ColorScheme.light(
    primary: Color.fromARGB(26, 255, 255, 255),
    secondary: Colors.white,
    surface: Colors.white30,
    onPrimary: Colors.white70
  ),
);

final darkTheme = ThemeData(
    brightness: Brightness.dark,
  primaryColor: Color(0xFFFAFAFA),
  colorScheme: ColorScheme.dark(
    primary: Color.fromARGB(31, 0, 0, 0),
    secondary: Colors.black,
    surface: Colors.black38,
    onPrimary: Colors.black38
  )
);


// import 'package:flutter/material.dart';
//
// final ThemeData lightTheme = ThemeData(
//   brightness: Brightness.light,
//
//   // Primary neutral color
//   primaryColor: const Color(0xFF424242),
//
//   // Main background (white / light grey)
//   scaffoldBackgroundColor: const Color(0xFFF5F5F5),
//
//   colorScheme: const ColorScheme.light(
//     primary: Color(0xFF424242),     // Buttons, icons, accents
//     secondary: Color(0xFF757575),   // Subtext, secondary icons
//     surface: Colors.white,          // Default widget surfaces
//     background: Color(0xFFF5F5F5),   // Scaffold background
//     onPrimary: Colors.white,
//     onSecondary: Colors.white,
//     onSurface: Colors.black87,
//     onBackground: Colors.black87,
//   ),
//
//   // AppBar: clean white
//   appBarTheme: const AppBarTheme(
//     backgroundColor: Colors.white,
//     foregroundColor: Colors.black87,
//     elevation: 0,
//     centerTitle: true,
//   ),
//
//   // Text clarity
//   textTheme: const TextTheme(
//     titleLarge: TextStyle(
//       fontSize: 20,
//       fontWeight: FontWeight.bold,
//       color: Colors.black87,
//     ),
//     bodyMedium: TextStyle(
//       fontSize: 14,
//       color: Colors.black87,
//     ),
//     bodySmall: TextStyle(
//       fontSize: 12,
//       color: Colors.black54,
//     ),
//   ),
//
//   // Icon visibility
//   iconTheme: const IconThemeData(
//     color: Colors.black87,
//   ),
//
//   // Divider styling
//   dividerTheme: const DividerThemeData(
//     color: Colors.black12,
//     thickness: 1,
//   ),
//
//   // Remove Material 3 side effects if any
//   useMaterial3: false,
// );