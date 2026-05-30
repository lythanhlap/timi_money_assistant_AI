class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://ai-money-assistant-backend-deploy-render.onrender.com/api';

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  static const String login = '/auth/login';
  static const String googleLogin = '/auth/google';
  static const String register = '/auth/register';
  static const String me = '/auth/me';

  static const String profile = '/users/profile';
  static const String changePassword = '/users/change-password';

  static const String categories = '/categories';
  static const String transactions = '/transactions';
  static const String budgets = '/budgets';
  static const String dashboard = '/dashboard';

  static const String reportOverview = '/reports/overview';
  static const String reportDaily = '/reports/daily';
  static const String reportWeekly = '/reports/weekly';
  static const String reportMonthly = '/reports/monthly';
  static const String reportByCategory = '/reports/by-category';
  static const String reportCashFlow = '/reports/cash-flow';

  static const String receipts = '/receipts';
  static const String receiptScan = '/receipts/scan';
  static const String receiptScanSplit = '/receipts/scan-split';
  static const String receiptCreateTransaction = '/receipts/create-transaction';
  static const String receiptSplitTransactions = '/receipts/split-transactions';

  static const String voice = '/voice';
  static const String voiceParse = '/voice/parse';
  static const String voiceCreateTransaction = '/voice/create-transaction';

  static const String aiSuggestions = '/ai/suggestions';
  static const String aiGenerateSuggestions = '/ai/suggestions/generate';

  static const String notifications = '/notifications';
  static const String deviceTokens = '/device-tokens';

}