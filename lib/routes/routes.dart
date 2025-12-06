import 'package:flutter/material.dart';
import 'package:iTech/models/quiz.dart';
import 'package:iTech/models/quiz_attempt.dart';
import 'package:iTech/pages/artikel_list_page.dart';
import 'package:iTech/pages/artikel_show_page.dart';
import 'package:iTech/pages/dashboard_page.dart';
import 'package:iTech/pages/edit_profile_page.dart';
import 'package:iTech/pages/login_page.dart';
import 'package:iTech/pages/profile_page.dart';
import 'package:iTech/pages/quiz_history_page.dart';
import 'package:iTech/pages/quiz_list_page.dart';
import 'package:iTech/pages/quiz_page.dart';
import 'package:iTech/pages/quiz_result_page.dart';
import 'package:iTech/pages/register_page.dart';
import 'package:iTech/pages/splash_screen.dart';

class AppRoute {
  static final Map<String, WidgetBuilder> routes = {
    '/': (context) => const SplashScreen(),
    '/login': (context) => const LoginPage(),
    '/register': (context) => const RegisterPage(),
    '/home': (context) => const HomePage(),
    '/quiz-list': (context) => const QuizListPage(),
    '/quiz-history': (context) => const QuizHistoryPage(),
    '/profile': (context) => const ProfilePage(),
    '/edit-profile': (context) => const EditProfilePage(),
    '/artikel-list': (context) => const ArtikelListPage(),
    
    '/quiz': (context) {
      final quiz = ModalRoute.of(context)!.settings.arguments as Quiz;
      return QuizPage(quiz: quiz);
    },
    
    '/quiz-result': (context) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      return QuizResultPage(
        quiz: args['quiz'] as Quiz,
        attempt: args['attempt'] as QuizAttempt,
      );
    },
    
    '/artikel-show': (context) {
      final slug = ModalRoute.of(context)!.settings.arguments as String;
      return ArtikelShowPage(slug: slug);
    },
  };
}