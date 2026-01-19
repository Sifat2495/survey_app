import 'package:go_router/go_router.dart';
import 'package:survey/src/services/local_storage_service.dart';
import 'package:survey/src/presentation/pages/home_page.dart';
import 'package:survey/src/presentation/pages/create_survey_page.dart';
import 'package:survey/src/presentation/pages/take_survey_page.dart';
import 'package:survey/src/presentation/pages/results_page.dart';

GoRouter createRouter(LocalStorageService storage) {
  return GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => HomePage(storage: storage),
      ),
      GoRoute(
        path: '/create',
        builder: (context, state) => CreateSurveyPage(storage: storage),
      ),
      GoRoute(
        path: '/take',
        builder: (context, state) => TakeSurveyPage(storage: storage),
      ),
      GoRoute(
        path: '/results',
        builder: (context, state) => ResultsPage(storage: storage),
      ),
    ],
  );
}
