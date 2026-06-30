import 'package:flutter/material.dart';
 
 class AppTheme {
   // Brand Colors
   static const Color copperOrange = Color(0xFFE06F24); // Sweet Peach Orange
   static const Color bronzeCopper = Color(0xFFF09354); // Soft Orange Accent
   static const Color lightCopper = Color(0xFFFFECE0); // Cute Light Orange Fill
   
   static const Color silverGray = Color(0xFF64748B); // Slate Gray (secondary)
   static const Color lightSilver = Color(0xFF1E293B); // Dark Slate (text)
   static const Color metallicGray = Color(0xFF94A3B8); // Muted Slate Gray
   
   // Backgrounds
   static const Color backgroundObsidian = Colors.white; // Pure White Background
   static const Color backgroundCard = Color(0xFFF8FAFC); // Clean Light Card
   static const Color backgroundCardAlt = Color(0xFFF1F5F9); // focused soft card
   
   // Feedback
   static const Color correctGreen = Color(0xFF10B981);
   static const Color incorrectRed = Color(0xFFEF4444);
 
   static ThemeData get lightTheme {
     return ThemeData(
       useMaterial3: true,
       brightness: Brightness.light,
       scaffoldBackgroundColor: backgroundObsidian,
       
       colorScheme: const ColorScheme.light(
         primary: copperOrange,
         secondary: silverGray,
         tertiary: bronzeCopper,
         surface: backgroundCard,
         error: incorrectRed,
         onPrimary: Colors.white,
         onSecondary: Colors.white,
         onSurface: Color(0xFF0F172A),
       ),
 
       textTheme: const TextTheme(
         headlineLarge: TextStyle(
           fontSize: 28,
           fontWeight: FontWeight.bold,
           color: Color(0xFF0F172A),
           letterSpacing: 0.5,
         ),
         headlineMedium: TextStyle(
           fontSize: 22,
           fontWeight: FontWeight.bold,
           color: Color(0xFF1E293B),
         ),
         titleLarge: TextStyle(
           fontSize: 18,
           fontWeight: FontWeight.bold,
           color: Color(0xFF0F172A),
         ),
         bodyLarge: TextStyle(
           fontSize: 15,
           color: Color(0xFF334155),
           height: 1.4,
         ),
         bodyMedium: TextStyle(
           fontSize: 13,
           color: Color(0xFF475569),
           height: 1.3,
         ),
       ),
 
       cardTheme: CardThemeData(
         color: backgroundCard,
         elevation: 0,
         shape: RoundedRectangleBorder(
           borderRadius: BorderRadius.circular(16),
           side: const BorderSide(
             color: Color(0xFFE2E8F0), // clean, light border
             width: 1.0,
           ),
         ),
       ),
 
       appBarTheme: const AppBarTheme(
         backgroundColor: Colors.white,
         elevation: 0,
         centerTitle: true,
         titleTextStyle: TextStyle(
           fontSize: 20,
           fontWeight: FontWeight.bold,
           color: Color(0xFF0F172A),
         ),
         iconTheme: IconThemeData(color: Color(0xFF0F172A)),
       ),
 
       bottomNavigationBarTheme: const BottomNavigationBarThemeData(
         backgroundColor: Colors.white,
         selectedItemColor: copperOrange,
         unselectedItemColor: silverGray,
         type: BottomNavigationBarType.fixed,
         elevation: 8,
         selectedLabelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
         unselectedLabelStyle: TextStyle(fontWeight: FontWeight.normal, fontSize: 11),
       ),
 
       elevatedButtonTheme: ElevatedButtonThemeData(
         style: ElevatedButton.styleFrom(
           backgroundColor: copperOrange,
           foregroundColor: Colors.white,
           elevation: 1,
           padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
           shape: RoundedRectangleBorder(
             borderRadius: BorderRadius.circular(12),
           ),
           textStyle: const TextStyle(
             fontSize: 16,
             fontWeight: FontWeight.bold,
             letterSpacing: 0.5,
           ),
         ),
       ),
 
       outlinedButtonTheme: OutlinedButtonThemeData(
         style: OutlinedButton.styleFrom(
           foregroundColor: silverGray,
           side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.5),
           padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
           shape: RoundedRectangleBorder(
             borderRadius: BorderRadius.circular(12),
           ),
         ),
       ),
     );
   }
 
   // Linear gradient helper for copper buttons or cards
   static Gradient get copperGradient => const LinearGradient(
         colors: [copperOrange, bronzeCopper],
         begin: Alignment.topLeft,
         end: Alignment.bottomRight,
       );
 
   // Linear gradient helper for silver cards
   static Gradient get silverGradient => const LinearGradient(
         colors: [silverGray, Color(0xFF94A3B8)],
         begin: Alignment.topLeft,
         end: Alignment.bottomRight,
       );
 
   // Linear gradient helper for light background containers
   static Gradient get obsidianGradient => const LinearGradient(
         colors: [Color(0xFFFFF7F2), Color(0xFFFFFFFF)],
         begin: Alignment.topCenter,
         end: Alignment.bottomCenter,
       );
 
   // Smooth custom slide-up page transition
   static Route slideUpRoute(Widget page) {
     return PageRouteBuilder(
       pageBuilder: (context, animation, secondaryAnimation) => page,
       transitionsBuilder: (context, animation, secondaryAnimation, child) {
         const begin = Offset(0.0, 1.0);
         const end = Offset.zero;
         const curve = Curves.easeOutCubic;
 
         var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
 
         return SlideTransition(
           position: animation.drive(tween),
           child: child,
         );
       },
     );
   }
 
   // Smooth custom slide-right page transition (default native feeling but customizable)
   static Route slideRightRoute(Widget page) {
     return PageRouteBuilder(
       pageBuilder: (context, animation, secondaryAnimation) => page,
       transitionsBuilder: (context, animation, secondaryAnimation, child) {
         const begin = Offset(1.0, 0.0);
         const end = Offset.zero;
         const curve = Curves.easeOutCubic;
 
         var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
 
         return SlideTransition(
           position: animation.drive(tween),
           child: child,
         );
       },
     );
   }
 
   // Smooth custom fade route transition
   static Route fadeRoute(Widget page) {
     return PageRouteBuilder(
       pageBuilder: (context, animation, secondaryAnimation) => page,
       transitionsBuilder: (context, animation, secondaryAnimation, child) {
         return FadeTransition(
           opacity: animation,
           child: child,
         );
       },
     );
   }
 }
