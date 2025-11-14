import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import './screens/auth/login_screen.dart';
import './screens/auth/signup_screen.dart';
import './screens/hikes/hike_list_screen.dart';
import './screens/hikes/hike_form_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: MaterialApp(
        title: 'Hiking App',
        theme: ThemeData(primarySwatch: Colors.green),
        initialRoute: '/login',
        routes: {
          '/login': (_) => LoginScreen(),
          '/signup': (_) => SignupScreen(),
          '/hikes': (_) => HikeListScreen(),
          '/hike_form': (_) => HikeFormScreen(),
        },
      ),
    );
  }
}
