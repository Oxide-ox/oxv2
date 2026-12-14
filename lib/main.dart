import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'login_page.dart';
import 'dashboard_page.dart';
import 'home_page.dart';
import 'seller_page.dart';
import 'admin_page.dart';
import 'owner_page.dart';
import 'landing.dart';
import 'api.dart';
import 'fingerprint_gate_page.dart';
import 'app_status_gate.dart';
import 'theme_controller.dart';

// ─────────────────────────────────────────────
//  COLOR SYSTEM
// ─────────────────────────────────────────────
class _C {
  static const bg        = Color(0xFF050A12);
  static const surface   = Color(0xFF0A1525);
  static const card      = Color(0xFF0E1E35);
  static const border    = Color(0xFF162B4A);
  static const borderLit = Color(0xFF1E3F6E);

  static const steel     = Color(0xFF1A4F8A);
  static const blueMid   = Color(0xFF2370BE);
  static const blueLight = Color(0xFF4A94E8);
  static const chrome    = Color(0xFF7AB4E8);
  static const frost     = Color(0xFFADD4F5);

  static const green     = Color(0xFF22C55E);
  static const amber     = Color(0xFFF59E0B);
  static const red       = Color(0xFFEF4444);

  static const text      = Color(0xFFDEEEFB);
  static const textSub   = Color(0xFF6A92B8);
  static const textDim   = Color(0xFF2E4E6E);

  static const LinearGradient metalGrad = LinearGradient(
    colors: [Color(0xFF1A3A6A), Color(0xFF2B6CB0), Color(0xFF4A94E8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient surfaceGrad = LinearGradient(
    colors: [Color(0xFF0A1525), Color(0xFF0E1E35)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient bgGrad = LinearGradient(
    colors: [Color(0xFF050A12), Color(0xFF0A1525)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

// ─────────────────────────────────────────────
//  THEME BUILDER
// ─────────────────────────────────────────────
class _AppTheme {
  static const _font = 'ShareTechMono';

  static ThemeData build() => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: _font,
    scaffoldBackgroundColor: _C.bg,

    colorScheme: const ColorScheme.dark(
      brightness:              Brightness.dark,
      primary:                 _C.blueLight,
      onPrimary:               _C.bg,
      primaryContainer:        _C.steel,
      onPrimaryContainer:      _C.frost,
      secondary:               _C.chrome,
      onSecondary:             _C.bg,
      secondaryContainer:      _C.borderLit,
      onSecondaryContainer:    _C.text,
      tertiary:                _C.green,
      onTertiary:              _C.bg,
      error:                   _C.red,
      onError:                 _C.text,
      surface:                 _C.surface,
      onSurface:               _C.text,
      surfaceContainerHighest: _C.card,
      outline:                 _C.border,
      outlineVariant:          _C.borderLit,
      shadow:                  Colors.black,
      scrim:                   Colors.black87,
      inverseSurface:          _C.frost,
      onInverseSurface:        _C.bg,
      inversePrimary:          _C.steel,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor:        _C.surface,
      foregroundColor:        _C.text,
      elevation:              0,
      scrolledUnderElevation: 0,
      centerTitle:            false,
      titleTextStyle: TextStyle(
        fontFamily:    _font,
        fontSize:      18,
        fontWeight:    FontWeight.w600,
        color:         _C.text,
        letterSpacing: 0.4,
      ),
      iconTheme:        IconThemeData(color: _C.chrome,  size: 22),
      actionsIconTheme: IconThemeData(color: _C.textSub, size: 20),
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor:                    Colors.transparent,
        statusBarIconBrightness:           Brightness.light,
        statusBarBrightness:               Brightness.dark,
        systemNavigationBarColor:          _C.bg,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    ),

    cardTheme: CardThemeData(
      color:        _C.card,
      elevation:    0,
      margin:       EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: _C.border, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.disabled)) return _C.border;
          if (s.contains(WidgetState.pressed))  return _C.steel;
          return _C.blueLight;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.disabled)) return _C.textDim;
          return _C.bg;
        }),
        overlayColor:  WidgetStateProperty.all(_C.frost.withOpacity(0.1)),
        elevation:     WidgetStateProperty.all(0),
        shadowColor:   WidgetStateProperty.all(Colors.transparent),
        padding:       WidgetStateProperty.all(
          const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        textStyle: WidgetStateProperty.all(
          const TextStyle(fontFamily: _font, fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.8),
        ),
        animationDuration: const Duration(milliseconds: 180),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.pressed)) return _C.frost;
          return _C.chrome;
        }),
        side: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.pressed)) return const BorderSide(color: _C.chrome,    width: 1.5);
          if (s.contains(WidgetState.focused)) return const BorderSide(color: _C.blueLight, width: 1.5);
          return const BorderSide(color: _C.borderLit, width: 1);
        }),
        backgroundColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.pressed)) return _C.blueLight.withOpacity(0.08);
          return Colors.transparent;
        }),
        overlayColor: WidgetStateProperty.all(_C.blueLight.withOpacity(0.06)),
        padding:      WidgetStateProperty.all(
          const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        textStyle: WidgetStateProperty.all(
          const TextStyle(fontFamily: _font, fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.6),
        ),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.pressed)) return _C.frost;
          return _C.chrome;
        }),
        overlayColor: WidgetStateProperty.all(_C.blueLight.withOpacity(0.08)),
        padding:      WidgetStateProperty.all(
          const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        textStyle: WidgetStateProperty.all(
          const TextStyle(fontFamily: _font, fontSize: 13, fontWeight: FontWeight.w500, letterSpacing: 0.4),
        ),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled:         false,
      fillColor:      Colors.transparent,
      hoverColor:     _C.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:   const BorderSide(color: _C.border, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:   const BorderSide(color: _C.border, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:   const BorderSide(color: _C.blueLight, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:   const BorderSide(color: _C.red, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:   const BorderSide(color: _C.red, width: 1.5),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:   const BorderSide(color: _C.textDim, width: 1),
      ),
      labelStyle:         const TextStyle(color: _C.textSub,   fontSize: 13),
      hintStyle:          const TextStyle(color: _C.textDim,   fontSize: 13),
      errorStyle:         const TextStyle(color: _C.red,       fontSize: 11),
      prefixIconColor:    _C.textSub,
      suffixIconColor:    _C.textSub,
      floatingLabelStyle: const TextStyle(color: _C.blueLight, fontSize: 12),
    ),

    chipTheme: ChipThemeData(
      backgroundColor:     _C.surface,
      selectedColor:       _C.steel,
      disabledColor:       _C.border,
      deleteIconColor:     _C.textSub,
      labelStyle:          const TextStyle(color: _C.text,  fontSize: 12, fontFamily: _font),
      secondaryLabelStyle: const TextStyle(color: _C.frost, fontSize: 12, fontFamily: _font),
      padding:             const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side:         const BorderSide(color: _C.border),
      ),
      side:           const BorderSide(color: _C.border),
      elevation:      0,
      pressElevation: 0,
      showCheckmark:  false,
    ),

    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor:      _C.surface,
      selectedItemColor:    _C.blueLight,
      unselectedItemColor:  _C.textDim,
      elevation:            0,
      type:                 BottomNavigationBarType.fixed,
      selectedLabelStyle:   TextStyle(fontSize: 10, fontFamily: _font, fontWeight: FontWeight.w600),
      unselectedLabelStyle: TextStyle(fontSize: 10, fontFamily: _font),
    ),

    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: _C.surface,
      indicatorColor:  _C.steel.withOpacity(0.45),
      iconTheme: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return const IconThemeData(color: _C.blueLight, size: 22);
        return const IconThemeData(color: _C.textDim, size: 22);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) {
          return const TextStyle(color: _C.blueLight, fontSize: 11, fontFamily: _font, fontWeight: FontWeight.w600);
        }
        return const TextStyle(color: _C.textDim, fontSize: 11, fontFamily: _font);
      }),
      elevation:     0,
      overlayColor:  WidgetStateProperty.all(_C.blueLight.withOpacity(0.06)),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    ),

    navigationRailTheme: NavigationRailThemeData(
      backgroundColor:          _C.surface,
      selectedIconTheme:        const IconThemeData(color: _C.blueLight, size: 22),
      unselectedIconTheme:      const IconThemeData(color: _C.textDim,   size: 22),
      selectedLabelTextStyle:   const TextStyle(color: _C.blueLight, fontSize: 11, fontFamily: _font, fontWeight: FontWeight.w600),
      unselectedLabelTextStyle: const TextStyle(color: _C.textDim,   fontSize: 11, fontFamily: _font),
      indicatorColor:           _C.steel.withOpacity(0.4),
      elevation:                0,
      useIndicator:             true,
    ),

    drawerTheme: const DrawerThemeData(
      backgroundColor:  _C.surface,
      elevation:        0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight:    Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
    ),

    dialogTheme: DialogThemeData(
      backgroundColor:  _C.card,
      elevation:        0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side:         const BorderSide(color: _C.borderLit, width: 1),
      ),
      titleTextStyle: const TextStyle(
        fontFamily:    _font,
        fontSize:      18,
        fontWeight:    FontWeight.w700,
        color:         _C.text,
        letterSpacing: 0.2,
      ),
      contentTextStyle: const TextStyle(
        fontFamily: _font,
        fontSize:   14,
        color:      _C.textSub,
        height:     1.6,
      ),
    ),

    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor:      _C.surface,
      modalBackgroundColor: _C.surface,
      elevation:            0,
      modalElevation:       0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      showDragHandle:  true,
      dragHandleColor: _C.borderLit,
      dragHandleSize:  Size(40, 4),
      clipBehavior:    Clip.antiAlias,
    ),

    snackBarTheme: SnackBarThemeData(
      backgroundColor:  _C.card,
      contentTextStyle: const TextStyle(color: _C.text, fontFamily: _font, fontSize: 13),
      actionTextColor:  _C.blueLight,
      behavior:         SnackBarBehavior.floating,
      elevation:        0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side:         const BorderSide(color: _C.borderLit, width: 1),
      ),
    ),

    tabBarTheme: TabBarThemeData(
      labelColor:           _C.blueLight,
      unselectedLabelColor: _C.textDim,
      indicatorColor:       _C.blueLight,
      indicatorSize:        TabBarIndicatorSize.label,
      labelStyle:           const TextStyle(fontFamily: _font, fontSize: 13, fontWeight: FontWeight.w600),
      unselectedLabelStyle: const TextStyle(fontFamily: _font, fontSize: 13),
      overlayColor:         WidgetStateProperty.all(_C.blueLight.withOpacity(0.06)),
      dividerColor:         _C.border,
    ),

    listTileTheme: const ListTileThemeData(
      tileColor:         Colors.transparent,
      selectedTileColor: Color(0x1A4A94E8),
      iconColor:         _C.textSub,
      selectedColor:     _C.blueLight,
      textColor:         _C.text,
      subtitleTextStyle: TextStyle(color: _C.textSub, fontSize: 12),
      contentPadding:    EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
    ),

    dividerTheme: const DividerThemeData(
      color:     _C.border,
      thickness: 1,
      space:     1,
    ),

    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return _C.blueLight;
        return _C.textDim;
      }),
      trackColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return _C.steel.withOpacity(0.5);
        return _C.border;
      }),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      overlayColor:      WidgetStateProperty.all(_C.blueLight.withOpacity(0.08)),
    ),

    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return _C.blueLight;
        return Colors.transparent;
      }),
      checkColor:   WidgetStateProperty.all(_C.bg),
      side:         const BorderSide(color: _C.borderLit, width: 1.5),
      shape:        RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      overlayColor: WidgetStateProperty.all(_C.blueLight.withOpacity(0.08)),
    ),

    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return _C.blueLight;
        return _C.textDim;
      }),
      overlayColor: WidgetStateProperty.all(_C.blueLight.withOpacity(0.08)),
    ),

    sliderTheme: SliderThemeData(
      activeTrackColor:        _C.blueLight,
      inactiveTrackColor:      _C.border,
      thumbColor:              _C.blueLight,
      overlayColor:            _C.blueLight.withOpacity(0.12),
      valueIndicatorColor:     _C.steel,
      valueIndicatorTextStyle: const TextStyle(color: _C.text, fontSize: 12, fontFamily: _font),
      trackHeight:             3,
      thumbShape:              const RoundSliderThumbShape(enabledThumbRadius: 7),
    ),

    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color:              _C.blueLight,
      linearTrackColor:   _C.border,
      circularTrackColor: _C.border,
      linearMinHeight:    3,
    ),

    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor:    _C.blueLight,
      foregroundColor:    _C.bg,
      elevation:          0,
      focusElevation:     0,
      hoverElevation:     0,
      highlightElevation: 0,
      splashColor:        _C.frost.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),

    iconTheme:        const IconThemeData(color: _C.chrome,    size: 22),
    primaryIconTheme: const IconThemeData(color: _C.blueLight, size: 22),

    popupMenuTheme: PopupMenuThemeData(
      color:            _C.card,
      elevation:        0,
      shadowColor:      Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side:         const BorderSide(color: _C.borderLit, width: 1),
      ),
      textStyle: const TextStyle(color: _C.text, fontFamily: _font, fontSize: 13),
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(color: _C.text, fontFamily: _font, fontSize: 13),
      ),
      iconColor: _C.textSub,
    ),

    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color:        _C.surface,
        borderRadius: BorderRadius.circular(8),
        border:       Border.all(color: _C.borderLit),
      ),
      textStyle: const TextStyle(color: _C.text, fontSize: 11, fontFamily: _font),
      padding:   const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    ),

    scrollbarTheme: ScrollbarThemeData(
      thumbColor:      WidgetStateProperty.all(_C.borderLit),
      trackColor:      WidgetStateProperty.all(_C.surface),
      radius:          const Radius.circular(4),
      thickness:       WidgetStateProperty.all(3),
      crossAxisMargin: 2,
    ),

    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: _SteelTransitionBuilder(),
        TargetPlatform.iOS:     _SteelTransitionBuilder(),
        TargetPlatform.windows: _SteelTransitionBuilder(),
        TargetPlatform.macOS:   _SteelTransitionBuilder(),
        TargetPlatform.linux:   _SteelTransitionBuilder(),
      },
    ),

    textTheme: const TextTheme(
      displayLarge:   TextStyle(fontFamily: _font, fontSize: 57, fontWeight: FontWeight.w800, color: _C.text, letterSpacing: -1.5),
      displayMedium:  TextStyle(fontFamily: _font, fontSize: 45, fontWeight: FontWeight.w700, color: _C.text, letterSpacing: -1.0),
      displaySmall:   TextStyle(fontFamily: _font, fontSize: 36, fontWeight: FontWeight.w700, color: _C.text, letterSpacing: -0.5),
      headlineLarge:  TextStyle(fontFamily: _font, fontSize: 32, fontWeight: FontWeight.w700, color: _C.text, letterSpacing: -0.3),
      headlineMedium: TextStyle(fontFamily: _font, fontSize: 26, fontWeight: FontWeight.w600, color: _C.text, letterSpacing: -0.2),
      headlineSmall:  TextStyle(fontFamily: _font, fontSize: 22, fontWeight: FontWeight.w600, color: _C.text),
      titleLarge:     TextStyle(fontFamily: _font, fontSize: 18, fontWeight: FontWeight.w600, color: _C.text,    letterSpacing:  0.2),
      titleMedium:    TextStyle(fontFamily: _font, fontSize: 15, fontWeight: FontWeight.w500, color: _C.text,    letterSpacing:  0.1),
      titleSmall:     TextStyle(fontFamily: _font, fontSize: 13, fontWeight: FontWeight.w500, color: _C.textSub),
      bodyLarge:      TextStyle(fontFamily: _font, fontSize: 16, fontWeight: FontWeight.w400, color: _C.text,    height: 1.6),
      bodyMedium:     TextStyle(fontFamily: _font, fontSize: 14, fontWeight: FontWeight.w400, color: _C.text,    height: 1.6),
      bodySmall:      TextStyle(fontFamily: _font, fontSize: 12, fontWeight: FontWeight.w400, color: _C.textSub, height: 1.5),
      labelLarge:     TextStyle(fontFamily: _font, fontSize: 14, fontWeight: FontWeight.w600, color: _C.text,    letterSpacing: 0.5),
      labelMedium:    TextStyle(fontFamily: _font, fontSize: 12, fontWeight: FontWeight.w500, color: _C.textSub, letterSpacing: 0.4),
      labelSmall:     TextStyle(fontFamily: _font, fontSize: 10, fontWeight: FontWeight.w500, color: _C.textDim, letterSpacing: 0.6),
    ),
  );
}

// ─────────────────────────────────────────────
//  CUSTOM PAGE TRANSITION
// ─────────────────────────────────────────────
class _SteelTransitionBuilder extends PageTransitionsBuilder {
  const _SteelTransitionBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final inCurve  = CurvedAnimation(parent: animation,         curve: Curves.easeOutCubic);
    final outCurve = CurvedAnimation(parent: secondaryAnimation, curve: Curves.easeInCubic);

    return FadeTransition(
      opacity: inCurve,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.035),
          end:   Offset.zero,
        ).animate(inCurve),
        child: FadeTransition(
          opacity: Tween<double>(begin: 1.0, end: 0.82).animate(outCurve),
          child: ScaleTransition(
            scale: Tween<double>(begin: 1.0, end: 0.97).animate(outCurve),
            child: child,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  ROUTE BUILDER
// ─────────────────────────────────────────────
Route<dynamic>? _generateRoute(RouteSettings settings) {
  final args = (settings.arguments is Map)
      ? Map<String, dynamic>.from(settings.arguments as Map)
      : <String, dynamic>{};

  Widget page;

  switch (settings.name) {
    case '/':
      page = const FingerprintGatePage();
      break;

    case '/landing':
      page = const LandingPage();
      break;

    case '/login':
      page = const LoginPage();
      break;

    case '/dashboard':
      page = DashboardPage(
        username:    args['username']?.toString() ?? '',
        password:    args['password']?.toString() ?? '',
        role:        args['role']?.toString() ?? 'member',
        sessionKey:  (args['key'] ?? args['sessionKey'])?.toString() ?? '',
        expiredDate: args['expiredDate']?.toString() ?? '-',
        listBug: [
          for (final item in (args['listBug'] as List? ?? []))
            if (item is Map) Map<String, dynamic>.from(item),
        ],
        listDoos: [
          for (final item in (args['listDoos'] as List? ?? []))
            if (item is Map) Map<String, dynamic>.from(item),
        ],
        news: (args['news'] as List?) ?? [],
      );
      break;

    case '/home':
      page = HomePage(
        username:    args['username']?.toString() ?? '',
        password:    args['password']?.toString() ?? '',
        role:        args['role']?.toString() ?? 'member',
        expiredDate: args['expiredDate']?.toString() ?? '-',
        sessionKey:  args['sessionKey']?.toString() ?? '',
        listBug: [
          for (final item in (args['listBug'] as List? ?? []))
            if (item is Map) Map<String, dynamic>.from(item),
        ],
      );
      break;

    case '/seller':
      page = SellerPage(keyToken: args['keyToken']?.toString() ?? '');
      break;

    case '/admin':
      page = AdminPage(sessionKey: args['sessionKey']?.toString() ?? '');
      break;

    case '/owner':
      page = OwnerPage(
        sessionKey: args['sessionKey']?.toString() ?? '',
        username:   args['username']?.toString() ?? '',
      );
      break;

    default:
      page = _NotFoundPage(routeName: settings.name ?? 'unknown');
  }

  return PageRouteBuilder<dynamic>(
    settings: settings,
    transitionDuration:        const Duration(milliseconds: 320),
    reverseTransitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, animation, secondaryAnimation, child) {
      final inCurve  = CurvedAnimation(parent: animation,         curve: Curves.easeOutCubic);
      final outCurve = CurvedAnimation(parent: secondaryAnimation, curve: Curves.easeInCubic);

      return FadeTransition(
        opacity: inCurve,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.035),
            end:   Offset.zero,
          ).animate(inCurve),
          child: FadeTransition(
            opacity: Tween<double>(begin: 1.0, end: 0.82).animate(outCurve),
            child: ScaleTransition(
              scale: Tween<double>(begin: 1.0, end: 0.97).animate(outCurve),
              child: child,
            ),
          ),
        ),
      );
    },
  );
}

// ─────────────────────────────────────────────
//  404 PAGE
// ─────────────────────────────────────────────
class _NotFoundPage extends StatefulWidget {
  const _NotFoundPage({required this.routeName});
  final String routeName;

  @override
  State<_NotFoundPage> createState() => _NotFoundPageState();
}

class _NotFoundPageState extends State<_NotFoundPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double>   _fade;
  late final Animation<Offset>   _slide;
  late final Animation<double>   _glow;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))
      ..forward();

    _fade  = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _glow  = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _ctrl, curve: const Interval(0.5, 1, curve: Curves.easeOut)));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: SlideTransition(
            position: _slide,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: _glow,
                    builder: (_, child) => Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _C.surface,
                        border: Border.all(color: _C.borderLit, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color:        _C.blueLight.withOpacity(0.18 * _glow.value),
                            blurRadius:   40,
                            spreadRadius: 6,
                          ),
                        ],
                      ),
                      child: child,
                    ),
                    child: const Icon(Icons.explore_off_rounded, color: _C.textSub, size: 34),
                  ),

                  const SizedBox(height: 28),

                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [_C.textDim, _C.borderLit],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ).createShader(bounds),
                    child: const Text(
                      '404',
                      style: TextStyle(
                        fontFamily:    'ShareTechMono',
                        fontSize:      72,
                        fontWeight:    FontWeight.w800,
                        color:         Colors.white,
                        height:        1,
                        letterSpacing: -3,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Route not found',
                    style: TextStyle(
                      fontFamily:    'ShareTechMono',
                      fontSize:      16,
                      fontWeight:    FontWeight.w600,
                      color:         _C.textSub,
                      letterSpacing: 0.3,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color:        _C.surface,
                      borderRadius: BorderRadius.circular(6),
                      border:       Border.all(color: _C.border),
                    ),
                    child: Text(
                      '"${widget.routeName}"',
                      style: const TextStyle(
                        fontFamily:    'ShareTechMono',
                        fontSize:      12,
                        color:         _C.textDim,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),

                  const SizedBox(height: 36),

                  OutlinedButton.icon(
                    onPressed: () =>
                        Navigator.of(context).pushNamedAndRemoveUntil('/landing', (_) => false),
                    icon:  const Icon(Icons.arrow_back_rounded, size: 16),
                    label: const Text('Back to Home'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  ENTRY POINT & ROOT APP
// ─────────────────────────────────────────────
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  Api.loadGh().catchError((e) {
    debugPrint('Gagal load API config: $e');
  });

  try {
    await ThemeController.loadSaved();
  } catch (e) {
    debugPrint('Gagal load tema: $e');
  }

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor:                    Colors.transparent,
    statusBarIconBrightness:           Brightness.light,
    statusBarBrightness:               Brightness.dark,
    systemNavigationBarColor:          _C.bg,
    systemNavigationBarDividerColor:   Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const _OrcaApp());
}

class _OrcaApp extends StatelessWidget {
  const _OrcaApp();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        ThemeController.textColor,
        ThemeController.buttonColor,
        ThemeController.backgroundColor,
        ThemeController.rainbow,
        ThemeController.use3D,
      ]),
      builder: (context, _) {
        final base = _AppTheme.build();

        final textColor = ThemeController.rainbow.value
            ? ThemeController.palette[23]
            : ThemeController.textColor.value;
        final buttonColor = ThemeController.rainbow.value
            ? ThemeController.palette[67]
            : ThemeController.buttonColor.value;
        final backgroundColor = ThemeController.backgroundColor.value;

        final is3D = ThemeController.use3D.value;

        final scheme = base.colorScheme.copyWith(
          primary:     buttonColor,
          secondary:   ThemeController.rainbow.value ? ThemeController.palette[4] : buttonColor,
          tertiary:    ThemeController.rainbow.value ? ThemeController.palette[81] : buttonColor,
          surface:     backgroundColor,
          onSurface:   textColor,
          onPrimary:   textColor,
          onSecondary: textColor,
        );

        final themed = base.copyWith(
          colorScheme: scheme,
          scaffoldBackgroundColor: backgroundColor,
          textTheme: base.textTheme.apply(bodyColor: textColor, displayColor: textColor),
          primaryTextTheme: base.primaryTextTheme.apply(bodyColor: textColor, displayColor: textColor),
          appBarTheme: base.appBarTheme.copyWith(
            backgroundColor: backgroundColor,
            foregroundColor: textColor,
            titleTextStyle: base.appBarTheme.titleTextStyle?.copyWith(color: textColor),
            iconTheme: IconThemeData(color: textColor),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: base.elevatedButtonTheme.style?.copyWith(
              backgroundColor: WidgetStatePropertyAll(buttonColor),
              foregroundColor: WidgetStatePropertyAll(textColor),
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(is3D ? 4 : 12)),
              ),
            ),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: buttonColor,
              foregroundColor: textColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(is3D ? 4 : 12)),
            ),
          ),
          floatingActionButtonTheme: base.floatingActionButtonTheme.copyWith(
            backgroundColor: buttonColor,
            foregroundColor: textColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(is3D ? 4 : 16)),
          ),
          navigationBarTheme: base.navigationBarTheme.copyWith(
            backgroundColor: backgroundColor,
            indicatorColor: buttonColor.withOpacity(.25),
          ),
          iconTheme: IconThemeData(color: textColor),
          primaryIconTheme: IconThemeData(color: textColor),
          textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: buttonColor)),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: textColor,
              side: BorderSide(color: buttonColor),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(is3D ? 4 : 12)),
            ),
          ),
          cardTheme: base.cardTheme.copyWith(
            color: backgroundColor.withOpacity(.94),
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(is3D ? 4 : 16),
              side: BorderSide(color: buttonColor.withOpacity(0.5), width: is3D ? 2 : 1),
            ),
            elevation: is3D ? 12 : 0,
            shadowColor: is3D ? buttonColor.withOpacity(0.5) : Colors.transparent,
          ),
          dialogTheme: base.dialogTheme.copyWith(
            backgroundColor: backgroundColor,
            titleTextStyle: base.textTheme.titleLarge?.copyWith(color: textColor),
            contentTextStyle: base.textTheme.bodyMedium?.copyWith(color: textColor),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(is3D ? 4 : 20),
              side: BorderSide(color: buttonColor),
            ),
          ),
          snackBarTheme: base.snackBarTheme.copyWith(
            backgroundColor: buttonColor,
            contentTextStyle: base.textTheme.bodyMedium?.copyWith(color: textColor),
          ),
          progressIndicatorTheme: base.progressIndicatorTheme.copyWith(color: buttonColor),
          checkboxTheme: base.checkboxTheme.copyWith(
            fillColor: WidgetStatePropertyAll(buttonColor),
            checkColor: WidgetStatePropertyAll(textColor),
          ),
          switchTheme: base.switchTheme.copyWith(
            thumbColor: WidgetStatePropertyAll(buttonColor),
            trackColor: WidgetStatePropertyAll(buttonColor.withOpacity(.35)),
          ),
          sliderTheme: base.sliderTheme.copyWith(
            activeTrackColor: buttonColor,
            thumbColor: buttonColor,
            inactiveTrackColor: buttonColor.withOpacity(.25),
          ),
          dividerTheme: base.dividerTheme.copyWith(color: textColor.withOpacity(.25)),
          bottomNavigationBarTheme: base.bottomNavigationBarTheme.copyWith(
            backgroundColor: backgroundColor,
            selectedItemColor: buttonColor,
            unselectedItemColor: textColor.withOpacity(.58),
          ),
          tabBarTheme: base.tabBarTheme.copyWith(
            labelColor: buttonColor,
            unselectedLabelColor: textColor.withOpacity(.62),
            indicatorColor: buttonColor,
            dividerColor: buttonColor.withOpacity(.22),
          ),
          listTileTheme: base.listTileTheme.copyWith(
            iconColor: buttonColor,
            textColor: textColor,
            tileColor: backgroundColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(is3D ? 4 : 10)),
          ),
          chipTheme: base.chipTheme.copyWith(
            backgroundColor: buttonColor.withOpacity(.14),
            selectedColor: buttonColor.withOpacity(.28),
            secondarySelectedColor: buttonColor.withOpacity(.28),
            labelStyle: base.textTheme.labelLarge?.copyWith(color: textColor),
            side: BorderSide(color: buttonColor.withOpacity(.45)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(is3D ? 4 : 8)),
          ),
          radioTheme: base.radioTheme.copyWith(
            fillColor: WidgetStatePropertyAll(buttonColor),
          ),
          popupMenuTheme: base.popupMenuTheme.copyWith(
            color: backgroundColor,
            textStyle: base.textTheme.bodyMedium?.copyWith(color: textColor),
          ),
          dropdownMenuTheme: base.dropdownMenuTheme.copyWith(
            textStyle: base.textTheme.bodyMedium?.copyWith(color: textColor),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: backgroundColor,
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: buttonColor.withOpacity(.45)),
                borderRadius: BorderRadius.circular(is3D ? 4 : 12),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: buttonColor, width: 2),
                borderRadius: BorderRadius.circular(is3D ? 4 : 12),
              ),
            ),
          ),
          inputDecorationTheme: base.inputDecorationTheme.copyWith(
            labelStyle: TextStyle(color: textColor.withOpacity(.8)),
            hintStyle: TextStyle(color: textColor.withOpacity(.55)),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: buttonColor.withOpacity(.6))),
            focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: buttonColor, width: 2)),
          ),
        );

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title:           'TramsFlox',
          theme:           themed,
          initialRoute:    '/',
          onGenerateRoute: _generateRoute,
          builder: (context, child) {
            return MediaQuery.withClampedTextScaling(
              minScaleFactor: 0.85,
              maxScaleFactor: 1.2,
              child: AppStatusGate(child: child ?? const SizedBox.shrink()),
            );
          },
        );
      },
    );
  }
}
