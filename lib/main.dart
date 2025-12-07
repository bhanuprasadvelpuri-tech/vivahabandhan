import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/messages_list_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/users_list_screen.dart';
import 'screens/premium_screen.dart';
import 'screens/full_profile_screen.dart';
import 'screens/terms_and_conditions_screen.dart';
import 'screens/biodata_screen.dart';
import 'screens/photo_upload_screen.dart';
import 'screens/top_rated_photos_screen.dart';
import 'screens/chat_requests_screen.dart';
import 'controllers/email_auth_controller.dart';
import 'controllers/profile_controller.dart';
import 'controllers/message_controller.dart';
import 'utils/app_theme.dart';

void main() async {
  print('🔵 [MAIN] ========================================');
  print('🔵 [MAIN] Starting app initialization...');
  print('🔵 [MAIN] ========================================');
  
  try {
    WidgetsFlutterBinding.ensureInitialized();
    print('🔵 [MAIN] ✅ WidgetsFlutterBinding initialized');
    
    print('🔵 [MAIN] Initializing Firebase...');
    print('🔵 [MAIN] Platform: ${defaultTargetPlatform}');
    
    // Initialize Firebase with timeout
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          print('🟡 [MAIN] ⚠️ Firebase initialization timeout (10s)');
          throw TimeoutException('Firebase initialization timed out after 10 seconds');
        },
      );
      print('🔵 [MAIN] ✅ Firebase initialized successfully');
      print('🔵 [MAIN] Firebase app name: ${Firebase.app().name}');
    } catch (e, stackTrace) {
      print('🔴 [MAIN] ❌ Firebase initialization failed: $e');
      print('🔴 [MAIN] Error type: ${e.runtimeType}');
      print('🔴 [MAIN] Stack trace: $stackTrace');
      // Don't rethrow - let the app continue with fallback
      print('🟡 [MAIN] Continuing app startup despite Firebase error...');
    }
    
    print('🔵 [MAIN] Running app...');
    runApp(const MyApp());
    print('🔵 [MAIN] ✅ App started');
  } catch (e, stackTrace) {
    print('🔴 [MAIN] ❌ Fatal error during app initialization: $e');
    print('🔴 [MAIN] Stack trace: $stackTrace');
    // Run app anyway with error handling
    runApp(const MyApp());
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    print('🔵 [MyApp] ========================================');
    print('🔵 [MyApp] Building GetMaterialApp widget...');
    print('🔵 [MyApp] ========================================');
    
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VivahaBandhan',
      theme: AppTheme.getTheme(),
      transitionDuration: const Duration(milliseconds: 300),
      defaultTransition: Transition.fadeIn,
      
      // Initial binding for controllers
      initialBinding: BindingsBuilder(() {
        print('🔵 [MyApp] Initializing controllers...');
        if (!Get.isRegistered<EmailAuthController>()) {
          Get.put(EmailAuthController(), permanent: true);
          print('🔵 [MyApp] ✅ EmailAuthController registered');
        }
        if (!Get.isRegistered<ProfileController>()) {
          Get.put(ProfileController(), permanent: true);
          print('🔵 [MyApp] ✅ ProfileController registered');
        }
        if (!Get.isRegistered<MessageController>()) {
          Get.put(MessageController(), permanent: true);
          print('🔵 [MyApp] ✅ MessageController registered');
        }
      }),
      
      // StreamBuilder for auth state management with timeout fallback
      home: _AuthStateWidget(),
      
      // Route definitions
      getPages: [
        GetPage(
          name: '/login',
          page: () {
            print('🔵 [Route] Navigating to /login');
            return const LoginScreen();
          },
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<EmailAuthController>()) {
              Get.lazyPut(() => EmailAuthController());
            }
          }),
        ),
        GetPage(
          name: '/register',
          page: () {
            print('🔵 [Route] Navigating to /register');
            return const RegisterScreen();
          },
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<EmailAuthController>()) {
              Get.lazyPut(() => EmailAuthController());
            }
          }),
        ),
        GetPage(
          name: '/home',
          page: () => const HomeScreen(),
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<EmailAuthController>()) {
              Get.lazyPut(() => EmailAuthController());
            }
            if (!Get.isRegistered<ProfileController>()) {
              Get.lazyPut(() => ProfileController());
            }
          }),
        ),
        GetPage(
          name: '/profile',
          page: () => const ProfileScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => ProfileController());
          }),
        ),
        GetPage(
          name: '/messages',
          page: () => const MessagesListScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => MessageController());
          }),
        ),
        GetPage(
          name: '/users',
          page: () => const UsersListScreen(),
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<MessageController>()) {
              Get.lazyPut(() => MessageController());
            }
          }),
        ),
        GetPage(
          name: '/chat',
          page: () => const ChatScreen(),
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<MessageController>()) {
              Get.lazyPut(() => MessageController());
            }
          }),
        ),
        GetPage(
          name: '/premium',
          page: () => const PremiumScreen(),
        ),
        GetPage(
          name: '/full-profile',
          page: () => const FullProfileScreen(),
        ),
        GetPage(
          name: '/terms',
          page: () => const TermsAndConditionsScreen(),
        ),
        GetPage(
          name: '/biodata',
          page: () => const BioDataScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => ProfileController());
          }),
        ),
        GetPage(
          name: '/photo-upload',
          page: () => const PhotoUploadScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => ProfileController());
          }),
        ),
        GetPage(
          name: '/top-rated-photos',
          page: () => const TopRatedPhotosScreen(),
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<ProfileController>()) {
              Get.lazyPut(() => ProfileController());
            }
          }),
        ),
        GetPage(
          name: '/chat-requests',
          page: () => const ChatRequestsScreen(),
        ),
      ],
    );
  }
}

/// Widget to handle auth state with timeout and comprehensive logging
class _AuthStateWidget extends StatefulWidget {
  @override
  State<_AuthStateWidget> createState() => _AuthStateWidgetState();
}

class _AuthStateWidgetState extends State<_AuthStateWidget> {
  bool _hasTimedOut = false;
  Timer? _timeoutTimer;
  User? _initialUser;

  @override
  void initState() {
    super.initState();
    print('🔵 [_AuthStateWidget] initState called');
    
    // Get initial user immediately
    try {
      _initialUser = FirebaseAuth.instance.currentUser;
      print('🔵 [_AuthStateWidget] Initial user: ${_initialUser?.email ?? 'null'}');
      print('🔵 [_AuthStateWidget] Initial user UID: ${_initialUser?.uid ?? 'null'}');
    } catch (e) {
      print('🔴 [_AuthStateWidget] Error getting initial user: $e');
    }

    // Set timeout to show LoginScreen after 3 seconds
    _timeoutTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        print('🟡 [_AuthStateWidget] ⚠️ Timeout reached (3s), forcing LoginScreen');
        setState(() {
          _hasTimedOut = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _timeoutTimer?.cancel();
    print('🔵 [_AuthStateWidget] dispose called');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print('🔵 [_AuthStateWidget] build() called');
    print('🔵 [_AuthStateWidget] Has timed out: $_hasTimedOut');

    // If timeout reached, show LoginScreen immediately
    if (_hasTimedOut) {
      print('🔵 [_AuthStateWidget] Showing LoginScreen (timeout fallback)');
      return const LoginScreen();
    }

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      initialData: _initialUser,
      builder: (context, snapshot) {
        print('🔵 [StreamBuilder] ========================================');
        print('🔵 [StreamBuilder] Connection state: ${snapshot.connectionState}');
        print('🔵 [StreamBuilder] Has data: ${snapshot.hasData}');
        print('🔵 [StreamBuilder] Has error: ${snapshot.hasError}');
        print('🔵 [StreamBuilder] Data: ${snapshot.data}');
        
        if (snapshot.hasError) {
          print('🔴 [StreamBuilder] ❌ Error: ${snapshot.error}');
          print('🔴 [StreamBuilder] Error type: ${snapshot.error.runtimeType}');
        }
        
        if (snapshot.hasData && snapshot.data != null) {
          print('🔵 [StreamBuilder] User email: ${snapshot.data?.email}');
          print('🔵 [StreamBuilder] User UID: ${snapshot.data?.uid}');
          print('🔵 [StreamBuilder] User verified: ${snapshot.data?.emailVerified}');
        } else {
          print('🔵 [StreamBuilder] No user data (user is null)');
        }
        print('🔵 [StreamBuilder] ========================================');

        // Show loading UI while waiting (prevents white screen)
        if (snapshot.connectionState == ConnectionState.waiting) {
          print('🟡 [StreamBuilder] Waiting for auth state...');
          return _buildLoadingScreen();
        }

        // Show error screen if there's an error
        if (snapshot.hasError) {
          print('🔴 [StreamBuilder] Showing error screen');
          return _buildErrorScreen(snapshot.error);
        }

        // If no user data (user is null) → show LoginScreen
        if (!snapshot.hasData || snapshot.data == null) {
          print('🔵 [StreamBuilder] ✅ No user, navigating to LoginScreen');
          // Cancel timeout since we have a result
          _timeoutTimer?.cancel();
          return const LoginScreen();
        }

        // If user is logged in → show HomeScreen
        print('🔵 [StreamBuilder] ✅ User logged in, navigating to HomeScreen');
        print('🔵 [StreamBuilder] User: ${snapshot.data?.email}');
        // Cancel timeout since we have a result
        _timeoutTimer?.cancel();
        return const HomeScreen();
      },
    );
  }

  Widget _buildLoadingScreen() {
    print('🔵 [_AuthStateWidget] Building loading screen');
    return Scaffold(
      backgroundColor: AppTheme.creamBackground,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.pureGold),
            ),
            const SizedBox(height: 24),
            Text(
              'Loading...',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Initializing app',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorScreen(Object? error) {
    print('🔵 [_AuthStateWidget] Building error screen');
    return Scaffold(
      backgroundColor: AppTheme.creamBackground,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                "Error loading app",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                error?.toString() ?? 'Unknown error',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  print('🔵 [ErrorScreen] Retry button pressed');
                  // Retry by navigating to LoginScreen
                  Get.offAll(() => const LoginScreen());
                },
                child: const Text("Continue to Login"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
