import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../layouts/app_shell.dart';
import '../providers/auth_provider.dart';
import '../routes/route_names.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/authentication/login_screen.dart';
import '../screens/authentication/registration_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/transactions/transactions_screen.dart';
import '../screens/transactions/add_transaction_screen.dart';
import '../screens/transactions/edit_transaction_screen.dart';
import '../screens/transactions/transaction_details_screen.dart';
import '../screens/scanner/barcode_scanner_screen.dart';
import '../screens/scanner/scanned_product_screen.dart';
import '../screens/scanner/register_product_screen.dart';
import '../screens/scanner/receipt_camera_screen.dart';
import '../screens/documents/upload_document_screen.dart';
import '../screens/documents/document_processing_screen.dart';
import '../screens/documents/extracted_transactions_screen.dart';
import '../screens/documents/document_history_screen.dart';
import '../screens/analytics/analytics_screen.dart';
import '../screens/budgets/budget_screen.dart';
import '../screens/budgets/create_budget_screen.dart';
import '../screens/predictions/prediction_screen.dart';
import '../screens/chatbot/chatbot_screen.dart';
import '../screens/reports/reports_screen.dart';
import '../screens/reports/report_preview_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/profile/change_password_screen.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
      (dynamic _) => notifyListeners(),
    );
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final authNotifier = ref.watch(authProvider.notifier);

  return GoRouter(
    initialLocation: RouteNames.splash,
    refreshListenable: GoRouterRefreshStream(authNotifier.stream),
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final isLoggedIn = authState.status == AuthStatus.authenticated;
      final isPublicRoute = state.matchedLocation == RouteNames.login ||
          state.matchedLocation == RouteNames.register ||
          state.matchedLocation == RouteNames.splash;

      if (!isLoggedIn && !isPublicRoute) {
        return RouteNames.login;
      }

      if (isLoggedIn && (state.matchedLocation == RouteNames.login || state.matchedLocation == RouteNames.register)) {
        return RouteNames.dashboard;
      }

      return null;
    },
    routes: [
      // Public Unauthenticated Routes
      GoRoute(
        path: RouteNames.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: RouteNames.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RouteNames.register,
        builder: (context, state) => const RegistrationScreen(),
      ),

      // Persistent Shell Route for Authenticated App
      ShellRoute(
        builder: (context, state, child) {
          return AppShell(
            currentRoute: state.matchedLocation,
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: RouteNames.dashboard,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const DashboardScreen(),
            ),
          ),
          GoRoute(
            path: RouteNames.transactions,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const TransactionsScreen(),
            ),
          ),
          GoRoute(
            path: RouteNames.addTransaction,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const AddTransactionScreen(),
            ),
          ),
          GoRoute(
            path: '${RouteNames.editTransaction}/:id',
            pageBuilder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
              return NoTransitionPage(
                key: state.pageKey,
                child: EditTransactionScreen(transactionId: id),
              );
            },
          ),
          GoRoute(
            path: '${RouteNames.transactions}/:id',
            pageBuilder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
              return NoTransitionPage(
                key: state.pageKey,
                child: TransactionDetailsScreen(transactionId: id),
              );
            },
          ),
          GoRoute(
            path: RouteNames.barcodeScanner,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const BarcodeScannerScreen(),
            ),
          ),
          GoRoute(
            path: RouteNames.scannedProduct,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const ScannedProductScreen(),
            ),
          ),
          GoRoute(
            path: RouteNames.registerProduct,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const RegisterProductScreen(),
            ),
          ),
          GoRoute(
            path: RouteNames.receiptCamera,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const ReceiptCameraScreen(),
            ),
          ),
          GoRoute(
            path: RouteNames.uploadDocument,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const UploadDocumentScreen(),
            ),
          ),
          GoRoute(
            path: '${RouteNames.documentProcessing}/:id',
            pageBuilder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
              return NoTransitionPage(
                key: state.pageKey,
                child: DocumentProcessingScreen(documentId: id),
              );
            },
          ),
          GoRoute(
            path: '${RouteNames.extractedTransactions}/:id',
            pageBuilder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
              return NoTransitionPage(
                key: state.pageKey,
                child: ExtractedTransactionsScreen(documentId: id),
              );
            },
          ),
          GoRoute(
            path: RouteNames.documentHistory,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const DocumentHistoryScreen(),
            ),
          ),
          GoRoute(
            path: RouteNames.analytics,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const AnalyticsScreen(),
            ),
          ),
          GoRoute(
            path: RouteNames.budgets,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const BudgetScreen(),
            ),
          ),
          GoRoute(
            path: RouteNames.createBudget,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const CreateBudgetScreen(),
            ),
          ),
          GoRoute(
            path: RouteNames.predictions,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const PredictionScreen(),
            ),
          ),
          GoRoute(
            path: RouteNames.chatbot,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const ChatbotScreen(),
            ),
          ),
          GoRoute(
            path: RouteNames.reports,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const ReportsScreen(),
            ),
          ),
          GoRoute(
            path: RouteNames.reportPreview,
            pageBuilder: (context, state) {
              final bytes = state.extra as Uint8List?;
              return NoTransitionPage(
                key: state.pageKey,
                child: ReportPreviewScreen(pdfBytes: bytes),
              );
            },
          ),
          GoRoute(
            path: RouteNames.notifications,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const NotificationsScreen(),
            ),
          ),
          GoRoute(
            path: RouteNames.profile,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const ProfileScreen(),
            ),
          ),
          GoRoute(
            path: RouteNames.editProfile,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const EditProfileScreen(),
            ),
          ),
          GoRoute(
            path: RouteNames.changePassword,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const ChangePasswordScreen(),
            ),
          ),
        ],
      ),
    ],
  );
});
