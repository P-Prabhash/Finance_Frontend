class ApiEndpoints {
  static const health = '/health';

  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String profile = '/auth/profile';
  static const String changePassword = '/auth/change-password';

  // Transactions
  static const String transactions = '/transactions';
  static const String classifyTransaction = '/transactions/classify';
  static const String categories = '/categories';

  // Barcode & Products
  static const String barcodeValidate = '/barcode/validate';
  static const String barcodeAddExpense = '/barcode/add-expense';
  static const String barcodeLookup = '/products/barcode'; // /products/barcode/{code}
  static const String products = '/products';

  // Documents
  static const String documentUpload = '/documents/upload';
  static const String scanReceipt = '/documents/scan-receipt';
  static const String documents = '/documents';

  // Dashboard
  static const String dashboardSummary = '/dashboard/summary';
  static const String dashboardRecentTransactions = '/dashboard/recent-transactions';
  static const String dashboardBudgetStatus = '/dashboard/budget-status';

  // Analytics
  static const String analyticsSummary = '/analytics/summary';
  static const String analyticsIncomeExpense = '/analytics/income-expense';
  static const String analyticsCategoryWise = '/analytics/category-wise';
  static const String analyticsSpendingTrends = '/analytics/spending-trends';
  static const String analyticsSavings = '/analytics/savings';
  static const String analyticsRecurringExpenses = '/analytics/recurring-expenses';

  // Budgets
  static const String budgets = '/budgets';
  static const String budgetUtilization = '/budgets/utilization';
  static const String budgetRecommendations = '/budgets/recommendations';

  // Predictions
  static const String predictionsNextMonth = '/predictions/next-month';
  static const String predictionsCategoryWise = '/predictions/category-wise';
  static const String predictionsHistory = '/predictions/history';
  static const String predictionsGenerate = '/predictions/generate';

  // Chatbot
  static const String chatbotMessage = '/chatbot/message';
  static const String chatbotHistory = '/chatbot/history';

  // Reports
  static const String monthlyReport = '/reports/monthly';
  static const String downloadPdfReport = '/reports/download-pdf';

  // Notifications
  static const String notifications = '/notifications';
}
