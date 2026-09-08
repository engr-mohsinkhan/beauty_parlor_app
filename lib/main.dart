import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/booking_cart.dart';
import 'utils/constants.dart';
import 'screens/auth/role_select_screen.dart';
import 'screens/customer/customer_home.dart';
import 'screens/admin/admin_dashboard.dart';

final navigatorKey = GlobalKey<NavigatorState>();

// Create AuthService once here so we can call it outside the widget tree too
final authService = AuthService();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Force sign-out on every fresh app launch (cold start), so closing the
  // app fully and reopening it always lands on the login screen — for both
  // admin and customer accounts. This does NOT affect being backgrounded
  // temporarily (e.g. the image picker opening the gallery), since that
  // doesn't re-run main().
  //
  // IMPORTANT: this calls FirebaseAuth.instance.signOut() directly, BEFORE
  // `authService` is ever created/accessed. AuthService's constructor
  // starts listening to authStateChanges() immediately, and if it were
  // created first it would briefly see the old restored session (from
  // Firebase's local persistence) before the sign-out took effect —
  // causing a quick "flash" of the logged-in screen before flipping to
  // the login screen. Signing out first means authService's listener
  // only ever sees "signed out" from the very start, so there's no blink.
  await FirebaseAuth.instance.signOut();

  runApp(const BeautyParlorApp());
}

class BeautyParlorApp extends StatefulWidget {
  const BeautyParlorApp({super.key});

  @override
  State<BeautyParlorApp> createState() => _BeautyParlorAppState();
}

class _BeautyParlorAppState extends State<BeautyParlorApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Intentionally does nothing now.
    //
    // The previous version of this app signed the user out whenever the
    // app was "paused" (backgrounded). That happens for lots of normal
    // reasons - e.g. the image picker briefly backgrounds the app while
    // the native photo gallery is open - so it was force-logging-out
    // admins in the middle of uploading a photo, which is why images
    // never made it to Firebase Storage. Removed on purpose.
    //
    // The "log out on full close" behavior is now handled once, in
    // main(), on cold start — not here.
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authService),
        ChangeNotifierProvider(create: (_) => BookingCart()),
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
        title: 'Glow Beauty Parlor',
        debugShowCheckedModeBanner: false,


      theme:  ThemeData(
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        useMaterial3: true,
      ),
        home: const AuthGate(),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();

    if (auth.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!auth.isLoggedIn || auth.appUser == null) {
      return const RoleSelectScreen();
    }
    return auth.isAdmin ? const AdminDashboard() : const CustomerHome();
  }
}