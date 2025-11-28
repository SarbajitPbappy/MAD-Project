import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:split/firebase_options.dart';
import 'package:split/services/auth_service.dart';
import 'package:split/services/expense_service.dart';
import 'package:split/services/group_service.dart';
import 'package:split/services/meal_service.dart';
import 'package:split/services/user_service.dart';
import 'package:split/utils/router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('Firebase initialized successfully');
  } catch (e) {
    debugPrint('Firebase init failed: $e');
    // Continue running the app even if Firebase fails
    // The app will show appropriate error messages when trying to use Firebase features
  }

  runApp(const SplitterApp());
}

class SplitterApp extends StatelessWidget {
  const SplitterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => UserService()),
        ChangeNotifierProvider(create: (_) => GroupService()),
        ChangeNotifierProvider(create: (_) => ExpenseService()),
        ChangeNotifierProvider(create: (_) => MealService()),
      ],
      child: CupertinoApp.router(
        title: 'Splitter',
        theme: const CupertinoThemeData(
          primaryColor: CupertinoColors.systemIndigo,
          scaffoldBackgroundColor: CupertinoColors.systemGroupedBackground,
        ),
        routerConfig: router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
