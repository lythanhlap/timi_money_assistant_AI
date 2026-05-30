// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'AI Money Assistant';

  @override
  String get login => 'Login';

  @override
  String get loginTitle => 'Login';

  @override
  String get loginSubtitle => 'Continue managing your finances';

  @override
  String get loginLoading => 'Logging in...';

  @override
  String get loginSuccess => 'Login successful';

  @override
  String get email => 'Email';

  @override
  String get enterEmail => 'Enter email';

  @override
  String get password => 'Password';

  @override
  String get enterPassword => 'Enter password';

  @override
  String get noAccountRegisterNow => 'Don\'t have an account? Register now';

  @override
  String get register => 'Register';

  @override
  String get registerTitle => 'Register';

  @override
  String get createNewAccount => 'Create a new account';

  @override
  String get registerSubtitle =>
      'After registration, the backend will seed default categories for the user.';

  @override
  String get fullName => 'Full name';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get registerLoading => 'Registering...';

  @override
  String get registerSuccess => 'Registration successful';

  @override
  String get registerFailed => 'Registration failed';

  @override
  String get alreadyHaveAccountLogin => 'Already have an account? Login';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get menu => 'Menu';

  @override
  String get profile => 'Profile';

  @override
  String get reports => 'Reports';

  @override
  String get budgets => 'Budgets';

  @override
  String get settings => 'Settings';

  @override
  String get month => 'Month';

  @override
  String monthLabel(Object month) {
    return 'Month $month';
  }

  @override
  String get year => 'Year';

  @override
  String get noDashboardData => 'No dashboard data';

  @override
  String get incomeShort => 'Income';

  @override
  String get expenseShort => 'Expense';

  @override
  String get currentBalance => 'Current balance';

  @override
  String get negativeBalance => 'Negative balance';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get add => 'Add';

  @override
  String get transactions => 'Transactions';

  @override
  String get transactionType => 'Transaction type';

  @override
  String get categories => 'Categories';

  @override
  String get expenseCategoryInMonth => 'Expense categories this month';

  @override
  String get incomeCategoryInMonth => 'Income categories this month';

  @override
  String get expense => 'Expense';

  @override
  String get income => 'Income';

  @override
  String get recentTransactions => 'Recent transactions';

  @override
  String get noTransactions => 'No transactions yet';

  @override
  String get budgetWarnings => 'Budget warnings';

  @override
  String get noBudgetWarnings => 'No budget warnings';

  @override
  String get topExpenseCategories => 'Top spending categories';

  @override
  String get noExpenseCategoryData => 'No spending category data yet';

  @override
  String usedAmount(Object amount) {
    return 'Used: $amount';
  }

  @override
  String get usedAmountText => 'Đã dùng';

  @override
  String get budgetExceeded => 'Exceeded';

  @override
  String get budgetWarning => 'Warning';

  @override
  String get safe => 'Safe';

  @override
  String spentAmount(Object amount) {
    return 'Spent: $amount';
  }

  @override
  String get budgetsTitle => 'Budgets';

  @override
  String get createBudget => 'Create budget';

  @override
  String get editBudget => 'Edit budget';

  @override
  String get budgetDetail => 'Budget detail';

  @override
  String get budgetLimit => 'Budget limit';

  @override
  String get expenseCategory => 'Expense category';

  @override
  String get incomeCategoryLabel => 'Income category';

  @override
  String get selectCategoryRequired => 'Please select a category';

  @override
  String get limitRequired => 'Limit';

  @override
  String get limitMustBeGreaterThanZero => 'Limit must be greater than 0';

  @override
  String get createBudgetSubmit => 'Create budget';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get createSuccess => 'Created successfully';

  @override
  String get createFailed => 'Create failed';

  @override
  String get updateSuccess => 'Updated successfully';

  @override
  String get updateFailed => 'Update failed';

  @override
  String get deleteSuccess => 'Deleted successfully';

  @override
  String get deleteFailed => 'Delete failed';

  @override
  String get deleteBudget => 'Delete budget';

  @override
  String confirmDeleteBudget(Object name) {
    return 'Are you sure you want to delete the budget \"$name\"?';
  }

  @override
  String get filter => 'Filter';

  @override
  String get clearFilter => 'Clear filter';

  @override
  String get all => 'All';

  @override
  String get active => 'Active';

  @override
  String get expired => 'Expired';

  @override
  String get warning => 'Warning';

  @override
  String get exceeded => 'Exceeded';

  @override
  String get lastThreeMonths => 'Last 3 months';

  @override
  String get noMatchingBudget => 'No matching budgets';

  @override
  String get filteringAlertBudgets => 'Filtering warning / exceeded budgets';

  @override
  String budgetAlertInThisMonth(Object count) {
    return 'There are $count budgets in warning or exceeded status this month';
  }

  @override
  String get view => 'View';

  @override
  String get removeFilter => 'Remove filter';

  @override
  String get time => 'Time';

  @override
  String get spent => 'Spent';

  @override
  String get remaining => 'Remaining';

  @override
  String get budgetTransactions => 'Transactions in this budget';

  @override
  String get noBudgetTransactions => 'No transactions in this budget yet';

  @override
  String get cannotLoadTransactions => 'Could not load transactions';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get createCategory => 'Create category';

  @override
  String get editCategory => 'Edit category';

  @override
  String get deleteCategory => 'Delete category';

  @override
  String get confirmDeleteCategory =>
      'Are you sure you want to delete this category?';

  @override
  String get categoryName => 'Category name';

  @override
  String get categoryType => 'Category type';

  @override
  String get allCategories => 'All';

  @override
  String get expenseCategories => 'Expenses';

  @override
  String get incomeCategories => 'Income';

  @override
  String get noCategories => 'No categories yet';

  @override
  String get incomeCategory => 'Income category';

  @override
  String get expenseCategoryLabel => 'Expense category';

  @override
  String get icon => 'Icon';

  @override
  String get chooseIcon => 'Choose icon';

  @override
  String get chooseIconSubtitle => 'Tap to open the searchable icon list';

  @override
  String selectedIcon(Object icon) {
    return 'Selected: $icon';
  }

  @override
  String get searchIconHint => 'Search icon... e.g. restaurant, car, pay';

  @override
  String get noIconFound => 'No matching icons found';

  @override
  String get color => 'Color';

  @override
  String get chooseColor => 'Choose color';

  @override
  String get choose => 'Choose';

  @override
  String get categoryPreview => 'Category preview';

  @override
  String get other => 'Other';

  @override
  String categoryTransactionsSearchHint(Object name) {
    return 'Search in $name...';
  }

  @override
  String get noMatchingTransactions => 'No matching transactions';

  @override
  String get total => 'Total';

  @override
  String get noChartData => 'No data yet';

  @override
  String showMore(Object count) {
    return 'Show more ($count)';
  }

  @override
  String get collapse => 'Collapse';

  @override
  String get updateCategorySuccess => 'Update category success';

  @override
  String get profileTitle => 'Profile';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get changePassword => 'Change password';

  @override
  String get logout => 'Log out';

  @override
  String get loadingProfile => 'Loading profile...';

  @override
  String get noProfileData => 'No profile data';

  @override
  String get noPhoneNumber => 'No phone number yet';

  @override
  String get oldPassword => 'Old password';

  @override
  String get newPassword => 'New password';

  @override
  String get confirmNewPassword => 'Confirm new password';

  @override
  String get updatePassword => 'Update password';

  @override
  String get changePasswordSuccess => 'Password changed successfully';

  @override
  String get assistantTitle => 'Timi';

  @override
  String get personalFinanceAssistant => 'Timi finance assistant';

  @override
  String get assistantIntro =>
      'I can help you review spending, budgets, balances, and suggest savings.';

  @override
  String get askAIHint => 'Ask Timi about your spending...';

  @override
  String get typing => 'Typing...';

  @override
  String get clearChatHistory => 'Clear chat history';

  @override
  String get confirmClearChatHistory =>
      'Are you sure you want to clear all chatbot history?';

  @override
  String get questionMonthlySpending => 'How is my spending this month?';

  @override
  String get questionDangerBudget => 'Which budgets are in danger?';

  @override
  String get questionSavingAdvice => 'Where should I save money?';

  @override
  String get questionTopCategory => 'Which category am I spending the most on?';

  @override
  String get questionBudgetOk => 'Are my budgets okay?';

  @override
  String get open => 'Open';

  @override
  String get askAboutUrSpending => 'Ask about your spending';

  @override
  String notificationsTitle(Object count) {
    return 'Notifications ($count)';
  }

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationDetail => 'Notification detail';

  @override
  String get noNotifications => 'No notifications yet';

  @override
  String get retry => 'Retry';

  @override
  String get notFoundNotification => 'Notification not found';

  @override
  String get budgetWarningLabel => 'Budget warning';

  @override
  String get budgetExceededLabel => 'Budget exceeded';

  @override
  String get reminder => 'Reminder';

  @override
  String get moneyTools => 'MoneyTools';

  @override
  String get budgetsSubtitle => 'Manage budgets and alerts';

  @override
  String get reportsSubtitle => 'View financial reports';

  @override
  String get categoriesSubtitle => 'Manage income/expense categories';

  @override
  String get notificationsSubtitle => 'Manage notifications';

  @override
  String get reportsTitle => 'Reports';

  @override
  String get financeReport => 'Finance report';

  @override
  String get exportReport => 'Export report';

  @override
  String get exportPdfSuccess => 'PDF exported successfully';

  @override
  String exportPdfFailed(Object error) {
    return 'PDF export failed: $error';
  }

  @override
  String get exportExcelSuccess => 'Excel exported successfully';

  @override
  String exportExcelFailed(Object error) {
    return 'Excel export failed: $error';
  }

  @override
  String get startDateAfterEndDate => 'Start date cannot be after end date';

  @override
  String get endDateBeforeStartDate => 'End date cannot be before start date';

  @override
  String get expenseCompare => 'Compare expenses';

  @override
  String get incomeCompare => 'Compare income';

  @override
  String cannotLoadBudgetLimitOverview(Object error) {
    return 'Could not load budget limit overview: $error';
  }

  @override
  String get budgetOverview => 'Budget overview';

  @override
  String get statistics => 'Statistics';

  @override
  String get periodLimit => 'Period limit';

  @override
  String get spentInPeriod => 'Spent in period';

  @override
  String get remainingInPeriod => 'Remaining in period';

  @override
  String get stable => 'Stable';

  @override
  String get attention => 'Needs attention';

  @override
  String get available => 'Available';

  @override
  String get overLimit => 'Over limit';

  @override
  String get statusSafe => 'Safe';

  @override
  String get statusWarning => 'Warning';

  @override
  String get statusExceeded => 'Exceeded';

  @override
  String spentAmountLabel(Object amount) {
    return 'Spent: $amount';
  }

  @override
  String remainingAmountLabel(Object amount) {
    return 'Remaining: $amount';
  }

  @override
  String get limitLabel => 'Limit: ';

  @override
  String get selectFromGallery => 'Select from gallery';

  @override
  String get receiptCaptureTitle => 'Enter by receipt image';

  @override
  String get receiptCapturePlaceholder => 'Receipt capture screen';

  @override
  String get receiptCapture => 'Receipt capture';

  @override
  String get receiptAiTitle => 'Receipt AI';

  @override
  String get receiptAiGreeting =>
      'Hi! I can read receipts, split transactions, and create transactions on this screen.';

  @override
  String get receiptAiSettings => 'Receipt AI settings';

  @override
  String get splitReceiptByCategory => 'Split receipt by category';

  @override
  String get splitReceiptByCategorySubtitle =>
      'Turn on to let split the receipt into multiple transactions.';

  @override
  String get confirmBeforeSave => 'Confirm before saving';

  @override
  String get confirmBeforeSaveSubtitle =>
      'Turn on to review results before creating transactions.';

  @override
  String get justTookReceiptPhoto => 'I just took a receipt photo';

  @override
  String get justPickedReceiptImage => 'I just selected a receipt image';

  @override
  String get readingReceipt =>
      'I\'m reading the receipt with AI. Please wait a moment...';

  @override
  String get receiptScannedAutoSave =>
      'Timi has finished reading the receipt. I will save the transaction automatically.';

  @override
  String get missingCategoryTitle => 'No matching category';

  @override
  String missingCategoryMessage(Object title) {
    return 'The transaction \"$title\" does not match any existing category.';
  }

  @override
  String get newCategoryName => 'New category name';

  @override
  String get newCategoryNameHint => 'Example: Food, Transport...';

  @override
  String get unknownCategoryNote =>
      'If you do not create one, this transaction will be saved as Unknown.';

  @override
  String get leaveUnknown => 'Leave Unknown';

  @override
  String get createNewCategory => 'Create category';

  @override
  String get newTransactionFallback => 'New transaction';

  @override
  String get newCategoryFallback => 'New category';

  @override
  String get categoryCreatedSuccess => 'New category created';

  @override
  String get createCategoryFailed => 'Create category failed';

  @override
  String get receiptExpenseTitle => 'Recorded: Expense';

  @override
  String get receipt => 'Receipt';

  @override
  String get category => 'Category';

  @override
  String get emptyCategorySaveNote =>
      'If empty, the system will suggest creating a new category or leave it as Unknown when saving.';

  @override
  String get confirmSave => 'Confirm save';

  @override
  String get saving => 'Saving...';

  @override
  String get saveTransactionFailed => 'Save transaction failed.';

  @override
  String get receiptTextOnlyHint =>
      'This screen prioritizes receipt processing. Tap camera or gallery to send a receipt.';

  @override
  String get receiptInputHint =>
      'Send a receipt for Timi to split transactions...';

  @override
  String receiptTotalReadByAi(Object amount) {
    return 'Total amount read by Timi: $amount';
  }

  @override
  String get chooseCategory => 'Choose category';

  @override
  String get createFromReceipt => 'Create transaction from receipt';

  @override
  String get restaurant => 'Restaurant';

  @override
  String get fastFood => 'Fast food';

  @override
  String get pizza => 'Pizza';

  @override
  String get bread => 'Bread';

  @override
  String get cake => 'Cake';

  @override
  String get iceCream => 'Ice cream';

  @override
  String get coffee => 'Coffee';

  @override
  String get alcohol => 'Alcohol';

  @override
  String get lunch => 'Lunch';

  @override
  String get supermarket => 'Supermarket';

  @override
  String get shopping => 'Shopping';

  @override
  String get giftBag => 'Gift bag';

  @override
  String get sale => 'Sale';

  @override
  String get creditCard => 'Credit card';

  @override
  String get car => 'Car';

  @override
  String get motorbike => 'Motorbike';

  @override
  String get bicycle => 'Bicycle';

  @override
  String get bus => 'Bus';

  @override
  String get train => 'Train';

  @override
  String get flight => 'Flight';

  @override
  String get boat => 'Boat';

  @override
  String get transport => 'Transport';

  @override
  String get delivery => 'Delivery';

  @override
  String get home => 'Home';

  @override
  String get electricity => 'Electricity bill';

  @override
  String get water => 'Water bill';

  @override
  String get internet => 'Internet';

  @override
  String get energy => 'Energy';

  @override
  String get furniture => 'Furniture';

  @override
  String get laundry => 'Laundry';

  @override
  String get repair => 'Repair';

  @override
  String get medical => 'Medical';

  @override
  String get medicine => 'Medicine';

  @override
  String get gym => 'Gym';

  @override
  String get football => 'Football';

  @override
  String get basketball => 'Basketball';

  @override
  String get swimming => 'Swimming';

  @override
  String get running => 'Running';

  @override
  String get spa => 'Beauty/Spa';

  @override
  String get movie => 'Movies';

  @override
  String get game => 'Games';

  @override
  String get music => 'Music';

  @override
  String get theater => 'Theater';

  @override
  String get photography => 'Photography';

  @override
  String get travel => 'Travel';

  @override
  String get park => 'Park';

  @override
  String get forest => 'Forest';

  @override
  String get payment => 'Payment';

  @override
  String get savingCategory => 'Savings';

  @override
  String get currencyExchange => 'Currency exchange';

  @override
  String get investment => 'Investment';

  @override
  String get bank => 'Bank';

  @override
  String get phone => 'Phone';

  @override
  String get hotCoffee => 'Hot coffee';

  @override
  String get waterBottle => 'Water';

  @override
  String get strongAlcohol => 'Liquor';

  @override
  String get wine => 'Wine';

  @override
  String get cocktail => 'Cocktail';

  @override
  String get beer => 'Beer';

  @override
  String get teaMilkTea => 'Tea/Milk tea';

  @override
  String get bottledWater => 'Bottled water';

  @override
  String get pet => 'Pet';

  @override
  String get charity => 'Charity';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get vietnamese => 'Tiếng Việt';

  @override
  String get english => 'English';

  @override
  String get theme => 'Theme';

  @override
  String get systemTheme => 'System';

  @override
  String get lightTheme => 'Light';

  @override
  String get darkTheme => 'Dark';

  @override
  String get notificationsEnabled => 'Enable notifications';

  @override
  String notificationsWithCount(Object count) {
    return 'Notifications ($count)';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get save => 'Save';

  @override
  String get confirm => 'Confirm';

  @override
  String get loading => 'Loading...';

  @override
  String get error => 'Something went wrong';

  @override
  String get noData => 'No data';

  @override
  String get unknown => 'Unknown';

  @override
  String get notDetermined => 'Not determined';

  @override
  String get searchByTitleOrNote => 'Search by title or note...';

  @override
  String get deleteTransaction => 'Delete transaction';

  @override
  String confirmDeleteTransaction(Object title) {
    return 'Are you sure you want to delete \"$title\"?';
  }

  @override
  String get selectAll => 'Select all';

  @override
  String get unselectAll => 'Unselect all';

  @override
  String get deleteSelectedTransactionsTooltip =>
      'Delete selected transactions';

  @override
  String selectedCount(Object count) {
    return 'Selected $count';
  }

  @override
  String confirmDeleteSelectedTransactions(Object count) {
    return 'Are you sure you want to delete $count selected transactions?';
  }

  @override
  String deletedTransactions(Object count) {
    return 'Deleted $count transactions';
  }

  @override
  String get type => 'Type';

  @override
  String get from => 'From date';

  @override
  String get to => 'To date';

  @override
  String get amountLabel => 'Amount';

  @override
  String requiredField(Object field) {
    return '$field is required';
  }

  @override
  String get aiAssistantTitle => 'Create transactions with Timi';

  @override
  String get aiWelcome =>
      'Hi! I can help you record expenses using receipts, voice or text.';

  @override
  String get aiReadingReceipt =>
      'Reading receipt and creating a transaction...';

  @override
  String get aiReadingReceiptSplit =>
      'Reading receipt and splitting transactions...';

  @override
  String get aiAnalyzingVoice => 'Analyzing voice...';

  @override
  String get aiAnalyzingText => 'Analyzing content...';

  @override
  String get aiSavingVoice => 'Saving voice transaction...';

  @override
  String get aiSavedVoice => 'Saved voice transaction.';

  @override
  String get aiSavedTransaction => 'Transaction saved.';

  @override
  String get aiSaveFailed => 'Failed to save transaction.';

  @override
  String get scanReceipt => 'Scan receipt';

  @override
  String get voiceInput => 'Voice input';

  @override
  String get inputHint => 'E.g: dinner 100k, shopping 400k';

  @override
  String get processing => 'Processing...';

  @override
  String totalLabel(Object amount) {
    return 'Total: $amount';
  }

  @override
  String get saved => 'Saved';

  @override
  String get voiceConfirm => 'Confirm voice transaction';

  @override
  String get amount => 'Amount';

  @override
  String get invalidAmount => 'Invalid amount';

  @override
  String get emptyTitle => 'Title cannot be empty';

  @override
  String get amountGreaterThanZero => 'Amount must be greater than 0';

  @override
  String get title => 'Title';

  @override
  String get note => 'Note';

  @override
  String get unknownCategory => 'Unknown category';

  @override
  String get someThingWentWrong => 'Có lỗi xảy ra';

  @override
  String get expenseFromReceipt => 'Expense from receipt';

  @override
  String get naviHome => 'Home';

  @override
  String get naviTransactions => 'Transactions';

  @override
  String get naviCreate => 'Create';

  @override
  String get naviMoneyTools => 'Money Tools';

  @override
  String get naviSettings => 'Settings';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get thisWeek => 'This week';

  @override
  String get older => 'Older';
}
