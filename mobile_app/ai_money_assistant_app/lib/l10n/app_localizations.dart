import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @appName.
  ///
  /// In vi, this message translates to:
  /// **'AI Money Assistant'**
  String get appName;

  /// No description provided for @login.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập'**
  String get login;

  /// No description provided for @loginTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục quản lý tài chính của bạn'**
  String get loginSubtitle;

  /// No description provided for @loginLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang đăng nhập...'**
  String get loginLoading;

  /// No description provided for @loginSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập thành công'**
  String get loginSuccess;

  /// No description provided for @email.
  ///
  /// In vi, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @enterEmail.
  ///
  /// In vi, this message translates to:
  /// **'Nhập email'**
  String get enterEmail;

  /// No description provided for @password.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu'**
  String get password;

  /// No description provided for @enterPassword.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mật khẩu'**
  String get enterPassword;

  /// No description provided for @noAccountRegisterNow.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tài khoản? Đăng ký ngay'**
  String get noAccountRegisterNow;

  /// No description provided for @register.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký'**
  String get register;

  /// No description provided for @registerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký'**
  String get registerTitle;

  /// No description provided for @createNewAccount.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tài khoản mới'**
  String get createNewAccount;

  /// No description provided for @registerSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Sau khi đăng ký, backend sẽ seed các danh mục mặc định cho user.'**
  String get registerSubtitle;

  /// No description provided for @fullName.
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên'**
  String get fullName;

  /// No description provided for @phoneNumber.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại'**
  String get phoneNumber;

  /// No description provided for @confirmPassword.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lại mật khẩu'**
  String get confirmPassword;

  /// No description provided for @registerLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang đăng ký...'**
  String get registerLoading;

  /// No description provided for @registerSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký thành công'**
  String get registerSuccess;

  /// No description provided for @registerFailed.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký thất bại'**
  String get registerFailed;

  /// No description provided for @alreadyHaveAccountLogin.
  ///
  /// In vi, this message translates to:
  /// **'Đã có tài khoản? Đăng nhập'**
  String get alreadyHaveAccountLogin;

  /// No description provided for @dashboard.
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan'**
  String get dashboard;

  /// No description provided for @menu.
  ///
  /// In vi, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @profile.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ'**
  String get profile;

  /// No description provided for @reports.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo'**
  String get reports;

  /// No description provided for @budgets.
  ///
  /// In vi, this message translates to:
  /// **'Ngân sách'**
  String get budgets;

  /// No description provided for @settings.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get settings;

  /// No description provided for @month.
  ///
  /// In vi, this message translates to:
  /// **'Tháng'**
  String get month;

  /// No description provided for @monthLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tháng {month}'**
  String monthLabel(Object month);

  /// No description provided for @year.
  ///
  /// In vi, this message translates to:
  /// **'Năm'**
  String get year;

  /// No description provided for @noDashboardData.
  ///
  /// In vi, this message translates to:
  /// **'Không có dữ liệu dashboard'**
  String get noDashboardData;

  /// No description provided for @incomeShort.
  ///
  /// In vi, this message translates to:
  /// **'Thu'**
  String get incomeShort;

  /// No description provided for @expenseShort.
  ///
  /// In vi, this message translates to:
  /// **'Chi'**
  String get expenseShort;

  /// No description provided for @currentBalance.
  ///
  /// In vi, this message translates to:
  /// **'Số dư hiện tại'**
  String get currentBalance;

  /// No description provided for @negativeBalance.
  ///
  /// In vi, this message translates to:
  /// **'Số dư âm'**
  String get negativeBalance;

  /// No description provided for @quickActions.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác nhanh'**
  String get quickActions;

  /// No description provided for @add.
  ///
  /// In vi, this message translates to:
  /// **'Thêm'**
  String get add;

  /// No description provided for @transactions.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch'**
  String get transactions;

  /// No description provided for @transactionType.
  ///
  /// In vi, this message translates to:
  /// **'Loại giao dịch'**
  String get transactionType;

  /// No description provided for @categories.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục'**
  String get categories;

  /// No description provided for @expenseCategoryInMonth.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục chi tiêu trong tháng'**
  String get expenseCategoryInMonth;

  /// No description provided for @incomeCategoryInMonth.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục thu nhập trong tháng'**
  String get incomeCategoryInMonth;

  /// No description provided for @expense.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiêu'**
  String get expense;

  /// No description provided for @income.
  ///
  /// In vi, this message translates to:
  /// **'Thu nhập'**
  String get income;

  /// No description provided for @recentTransactions.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch gần đây'**
  String get recentTransactions;

  /// No description provided for @noTransactions.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giao dịch nào'**
  String get noTransactions;

  /// No description provided for @budgetWarnings.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo ngân sách'**
  String get budgetWarnings;

  /// No description provided for @noBudgetWarnings.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có cảnh báo ngân sách'**
  String get noBudgetWarnings;

  /// No description provided for @topExpenseCategories.
  ///
  /// In vi, this message translates to:
  /// **'Top danh mục chi tiêu'**
  String get topExpenseCategories;

  /// No description provided for @noExpenseCategoryData.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu chi tiêu theo danh mục'**
  String get noExpenseCategoryData;

  /// No description provided for @usedAmount.
  ///
  /// In vi, this message translates to:
  /// **'Đã dùng: {amount}'**
  String usedAmount(Object amount);

  /// No description provided for @usedAmountText.
  ///
  /// In vi, this message translates to:
  /// **'Đã dùng'**
  String get usedAmountText;

  /// No description provided for @budgetExceeded.
  ///
  /// In vi, this message translates to:
  /// **'Vượt mức'**
  String get budgetExceeded;

  /// No description provided for @budgetWarning.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo'**
  String get budgetWarning;

  /// No description provided for @safe.
  ///
  /// In vi, this message translates to:
  /// **'An toàn'**
  String get safe;

  /// No description provided for @spentAmount.
  ///
  /// In vi, this message translates to:
  /// **'Đã dùng: {amount}'**
  String spentAmount(Object amount);

  /// No description provided for @budgetsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngân sách'**
  String get budgetsTitle;

  /// No description provided for @createBudget.
  ///
  /// In vi, this message translates to:
  /// **'Tạo ngân sách'**
  String get createBudget;

  /// No description provided for @editBudget.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa ngân sách'**
  String get editBudget;

  /// No description provided for @budgetDetail.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết ngân sách'**
  String get budgetDetail;

  /// No description provided for @budgetLimit.
  ///
  /// In vi, this message translates to:
  /// **'Hạn mức ngân sách'**
  String get budgetLimit;

  /// No description provided for @expenseCategory.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục chi tiêu'**
  String get expenseCategory;

  /// No description provided for @incomeCategoryLabel.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục thu nhập'**
  String get incomeCategoryLabel;

  /// No description provided for @selectCategoryRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn danh mục'**
  String get selectCategoryRequired;

  /// No description provided for @limitRequired.
  ///
  /// In vi, this message translates to:
  /// **'Hạn mức'**
  String get limitRequired;

  /// No description provided for @limitMustBeGreaterThanZero.
  ///
  /// In vi, this message translates to:
  /// **'Hạn mức phải lớn hơn 0'**
  String get limitMustBeGreaterThanZero;

  /// No description provided for @createBudgetSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Tạo ngân sách'**
  String get createBudgetSubmit;

  /// No description provided for @saveChanges.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thay đổi'**
  String get saveChanges;

  /// No description provided for @createSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Tạo thành công'**
  String get createSuccess;

  /// No description provided for @createFailed.
  ///
  /// In vi, this message translates to:
  /// **'Tạo thất bại'**
  String get createFailed;

  /// No description provided for @updateSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật thành công'**
  String get updateSuccess;

  /// No description provided for @updateFailed.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật thất bại'**
  String get updateFailed;

  /// No description provided for @deleteSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Xóa thành công'**
  String get deleteSuccess;

  /// No description provided for @deleteFailed.
  ///
  /// In vi, this message translates to:
  /// **'Xóa thất bại'**
  String get deleteFailed;

  /// No description provided for @deleteBudget.
  ///
  /// In vi, this message translates to:
  /// **'Xóa ngân sách'**
  String get deleteBudget;

  /// No description provided for @confirmDeleteBudget.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có chắc muốn xóa ngân sách \"{name}\" không?'**
  String confirmDeleteBudget(Object name);

  /// No description provided for @filter.
  ///
  /// In vi, this message translates to:
  /// **'Bộ lọc'**
  String get filter;

  /// No description provided for @clearFilter.
  ///
  /// In vi, this message translates to:
  /// **'Xóa lọc'**
  String get clearFilter;

  /// No description provided for @all.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get all;

  /// No description provided for @active.
  ///
  /// In vi, this message translates to:
  /// **'Đang hoạt động'**
  String get active;

  /// No description provided for @expired.
  ///
  /// In vi, this message translates to:
  /// **'Đã hết hạn'**
  String get expired;

  /// No description provided for @warning.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo'**
  String get warning;

  /// No description provided for @exceeded.
  ///
  /// In vi, this message translates to:
  /// **'Vượt mức'**
  String get exceeded;

  /// No description provided for @lastThreeMonths.
  ///
  /// In vi, this message translates to:
  /// **'3 tháng gần nhất'**
  String get lastThreeMonths;

  /// No description provided for @noMatchingBudget.
  ///
  /// In vi, this message translates to:
  /// **'Không có ngân sách phù hợp'**
  String get noMatchingBudget;

  /// No description provided for @filteringAlertBudgets.
  ///
  /// In vi, this message translates to:
  /// **'Đang lọc ngân sách cảnh báo / vượt mức'**
  String get filteringAlertBudgets;

  /// No description provided for @budgetAlertInThisMonth.
  ///
  /// In vi, this message translates to:
  /// **'Có {count} ngân sách đang trong tình trạng cảnh báo hoặc vượt mức trong tháng này'**
  String budgetAlertInThisMonth(Object count);

  /// No description provided for @view.
  ///
  /// In vi, this message translates to:
  /// **'Xem'**
  String get view;

  /// No description provided for @removeFilter.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ lọc'**
  String get removeFilter;

  /// No description provided for @time.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian'**
  String get time;

  /// No description provided for @spent.
  ///
  /// In vi, this message translates to:
  /// **'Đã chi'**
  String get spent;

  /// No description provided for @remaining.
  ///
  /// In vi, this message translates to:
  /// **'Còn lại'**
  String get remaining;

  /// No description provided for @budgetTransactions.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch thuộc ngân sách này'**
  String get budgetTransactions;

  /// No description provided for @noBudgetTransactions.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giao dịch nào trong ngân sách này'**
  String get noBudgetTransactions;

  /// No description provided for @cannotLoadTransactions.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được danh sách giao dịch'**
  String get cannotLoadTransactions;

  /// No description provided for @categoriesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục'**
  String get categoriesTitle;

  /// No description provided for @createCategory.
  ///
  /// In vi, this message translates to:
  /// **'Tạo danh mục'**
  String get createCategory;

  /// No description provided for @editCategory.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa danh mục'**
  String get editCategory;

  /// No description provided for @deleteCategory.
  ///
  /// In vi, this message translates to:
  /// **'Xóa danh mục'**
  String get deleteCategory;

  /// No description provided for @confirmDeleteCategory.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có chắc muốn xóa danh mục này không?'**
  String get confirmDeleteCategory;

  /// No description provided for @categoryName.
  ///
  /// In vi, this message translates to:
  /// **'Tên danh mục'**
  String get categoryName;

  /// No description provided for @categoryType.
  ///
  /// In vi, this message translates to:
  /// **'Loại danh mục'**
  String get categoryType;

  /// No description provided for @allCategories.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get allCategories;

  /// No description provided for @expenseCategories.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiêu'**
  String get expenseCategories;

  /// No description provided for @incomeCategories.
  ///
  /// In vi, this message translates to:
  /// **'Thu nhập'**
  String get incomeCategories;

  /// No description provided for @noCategories.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có danh mục nào'**
  String get noCategories;

  /// No description provided for @incomeCategory.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục thu nhập'**
  String get incomeCategory;

  /// No description provided for @expenseCategoryLabel.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục chi tiêu'**
  String get expenseCategoryLabel;

  /// No description provided for @icon.
  ///
  /// In vi, this message translates to:
  /// **'Icon'**
  String get icon;

  /// No description provided for @chooseIcon.
  ///
  /// In vi, this message translates to:
  /// **'Chọn icon'**
  String get chooseIcon;

  /// No description provided for @chooseIconSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Bấm để mở danh sách icon có tìm kiếm'**
  String get chooseIconSubtitle;

  /// No description provided for @selectedIcon.
  ///
  /// In vi, this message translates to:
  /// **'Đã chọn: {icon}'**
  String selectedIcon(Object icon);

  /// No description provided for @searchIconHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm icon... ví dụ: restaurant, car, pay'**
  String get searchIconHint;

  /// No description provided for @noIconFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy icon phù hợp'**
  String get noIconFound;

  /// No description provided for @color.
  ///
  /// In vi, this message translates to:
  /// **'Màu sắc'**
  String get color;

  /// No description provided for @chooseColor.
  ///
  /// In vi, this message translates to:
  /// **'Chọn màu'**
  String get chooseColor;

  /// No description provided for @choose.
  ///
  /// In vi, this message translates to:
  /// **'Chọn'**
  String get choose;

  /// No description provided for @categoryPreview.
  ///
  /// In vi, this message translates to:
  /// **'Xem trước danh mục'**
  String get categoryPreview;

  /// No description provided for @other.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get other;

  /// No description provided for @categoryTransactionsSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm kiếm trong {name}...'**
  String categoryTransactionsSearchHint(Object name);

  /// No description provided for @noMatchingTransactions.
  ///
  /// In vi, this message translates to:
  /// **'Không có giao dịch nào phù hợp'**
  String get noMatchingTransactions;

  /// No description provided for @total.
  ///
  /// In vi, this message translates to:
  /// **'Tổng cộng'**
  String get total;

  /// No description provided for @noChartData.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu'**
  String get noChartData;

  /// No description provided for @showMore.
  ///
  /// In vi, this message translates to:
  /// **'Xem thêm ({count})'**
  String showMore(Object count);

  /// No description provided for @collapse.
  ///
  /// In vi, this message translates to:
  /// **'Thu gọn'**
  String get collapse;

  /// No description provided for @updateCategorySuccess.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật danh mục thành công'**
  String get updateCategorySuccess;

  /// No description provided for @profileTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ'**
  String get profileTitle;

  /// No description provided for @editProfile.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa hồ sơ'**
  String get editProfile;

  /// No description provided for @changePassword.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mật khẩu'**
  String get changePassword;

  /// No description provided for @logout.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất'**
  String get logout;

  /// No description provided for @loadingProfile.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải hồ sơ...'**
  String get loadingProfile;

  /// No description provided for @noProfileData.
  ///
  /// In vi, this message translates to:
  /// **'Không có dữ liệu hồ sơ'**
  String get noProfileData;

  /// No description provided for @noPhoneNumber.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có số điện thoại'**
  String get noPhoneNumber;

  /// No description provided for @oldPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu cũ'**
  String get oldPassword;

  /// No description provided for @newPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới'**
  String get newPassword;

  /// No description provided for @confirmNewPassword.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lại mật khẩu mới'**
  String get confirmNewPassword;

  /// No description provided for @updatePassword.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật mật khẩu'**
  String get updatePassword;

  /// No description provided for @changePasswordSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mật khẩu thành công'**
  String get changePasswordSuccess;

  /// No description provided for @assistantTitle.
  ///
  /// In vi, this message translates to:
  /// **'Timi'**
  String get assistantTitle;

  /// No description provided for @personalFinanceAssistant.
  ///
  /// In vi, this message translates to:
  /// **'Trợ lý tài chính Timi'**
  String get personalFinanceAssistant;

  /// No description provided for @assistantIntro.
  ///
  /// In vi, this message translates to:
  /// **'Mình có thể giúp bạn xem chi tiêu, ngân sách, số dư và gợi ý tiết kiệm.'**
  String get assistantIntro;

  /// No description provided for @askAIHint.
  ///
  /// In vi, this message translates to:
  /// **'Hỏi Timi về chi tiêu của bạn...'**
  String get askAIHint;

  /// No description provided for @typing.
  ///
  /// In vi, this message translates to:
  /// **'Đang trả lời...'**
  String get typing;

  /// No description provided for @clearChatHistory.
  ///
  /// In vi, this message translates to:
  /// **'Xóa lịch sử chat'**
  String get clearChatHistory;

  /// No description provided for @confirmClearChatHistory.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có chắc muốn xóa toàn bộ lịch sử trò chuyện không?'**
  String get confirmClearChatHistory;

  /// No description provided for @questionMonthlySpending.
  ///
  /// In vi, this message translates to:
  /// **'Tháng này tôi chi tiêu thế nào?'**
  String get questionMonthlySpending;

  /// No description provided for @questionDangerBudget.
  ///
  /// In vi, this message translates to:
  /// **'Ngân sách nào đang nguy hiểm?'**
  String get questionDangerBudget;

  /// No description provided for @questionSavingAdvice.
  ///
  /// In vi, this message translates to:
  /// **'Tôi nên tiết kiệm khoản nào?'**
  String get questionSavingAdvice;

  /// No description provided for @questionTopCategory.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục nào tôi đang chi nhiều nhất?'**
  String get questionTopCategory;

  /// No description provided for @questionBudgetOk.
  ///
  /// In vi, this message translates to:
  /// **'Ngân sách của tôi có ổn không?'**
  String get questionBudgetOk;

  /// No description provided for @open.
  ///
  /// In vi, this message translates to:
  /// **'Mở'**
  String get open;

  /// No description provided for @askAboutUrSpending.
  ///
  /// In vi, this message translates to:
  /// **'Hỏi về chi tiêu của bạn'**
  String get askAboutUrSpending;

  /// No description provided for @notificationsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo ({count})'**
  String notificationsTitle(Object count);

  /// No description provided for @notifications.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get notifications;

  /// No description provided for @notificationDetail.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết thông báo'**
  String get notificationDetail;

  /// No description provided for @noNotifications.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông báo nào'**
  String get noNotifications;

  /// No description provided for @retry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get retry;

  /// No description provided for @notFoundNotification.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy thông báo'**
  String get notFoundNotification;

  /// No description provided for @budgetWarningLabel.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo ngân sách'**
  String get budgetWarningLabel;

  /// No description provided for @budgetExceededLabel.
  ///
  /// In vi, this message translates to:
  /// **'Vượt ngân sách'**
  String get budgetExceededLabel;

  /// No description provided for @reminder.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc nhở'**
  String get reminder;

  /// No description provided for @moneyTools.
  ///
  /// In vi, this message translates to:
  /// **'Công cụ'**
  String get moneyTools;

  /// No description provided for @budgetsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý ngân sách và cảnh báo'**
  String get budgetsSubtitle;

  /// No description provided for @reportsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Xem báo cáo tài chính'**
  String get reportsSubtitle;

  /// No description provided for @categoriesSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý danh mục thu/chi'**
  String get categoriesSubtitle;

  /// No description provided for @notificationsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý thông báo'**
  String get notificationsSubtitle;

  /// No description provided for @reportsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo thống kê'**
  String get reportsTitle;

  /// No description provided for @financeReport.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo tài chính'**
  String get financeReport;

  /// No description provided for @exportReport.
  ///
  /// In vi, this message translates to:
  /// **'Xuất báo cáo'**
  String get exportReport;

  /// No description provided for @exportPdfSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã xuất PDF thành công'**
  String get exportPdfSuccess;

  /// No description provided for @exportPdfFailed.
  ///
  /// In vi, this message translates to:
  /// **'Xuất PDF thất bại: {error}'**
  String exportPdfFailed(Object error);

  /// No description provided for @exportExcelSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã xuất Excel thành công'**
  String get exportExcelSuccess;

  /// No description provided for @exportExcelFailed.
  ///
  /// In vi, this message translates to:
  /// **'Xuất Excel thất bại: {error}'**
  String exportExcelFailed(Object error);

  /// No description provided for @startDateAfterEndDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày bắt đầu không được lớn hơn ngày kết thúc'**
  String get startDateAfterEndDate;

  /// No description provided for @endDateBeforeStartDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày kết thúc không được nhỏ hơn ngày bắt đầu'**
  String get endDateBeforeStartDate;

  /// No description provided for @expenseCompare.
  ///
  /// In vi, this message translates to:
  /// **'So sánh Chi tiêu'**
  String get expenseCompare;

  /// No description provided for @incomeCompare.
  ///
  /// In vi, this message translates to:
  /// **'So sánh Thu nhập'**
  String get incomeCompare;

  /// No description provided for @cannotLoadBudgetLimitOverview.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được tổng quan hạn mức: {error}'**
  String cannotLoadBudgetLimitOverview(Object error);

  /// No description provided for @budgetOverview.
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan hạn mức'**
  String get budgetOverview;

  /// No description provided for @statistics.
  ///
  /// In vi, this message translates to:
  /// **'Thống kê'**
  String get statistics;

  /// No description provided for @periodLimit.
  ///
  /// In vi, this message translates to:
  /// **'Hạn mức kỳ này'**
  String get periodLimit;

  /// No description provided for @spentInPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Đã dùng trong kỳ'**
  String get spentInPeriod;

  /// No description provided for @remainingInPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Còn lại trong kỳ'**
  String get remainingInPeriod;

  /// No description provided for @stable.
  ///
  /// In vi, this message translates to:
  /// **'Ổn định'**
  String get stable;

  /// No description provided for @attention.
  ///
  /// In vi, this message translates to:
  /// **'Cần chú ý'**
  String get attention;

  /// No description provided for @available.
  ///
  /// In vi, this message translates to:
  /// **'Khả dụng'**
  String get available;

  /// No description provided for @overLimit.
  ///
  /// In vi, this message translates to:
  /// **'Vượt hạn mức'**
  String get overLimit;

  /// No description provided for @statusSafe.
  ///
  /// In vi, this message translates to:
  /// **'An toàn'**
  String get statusSafe;

  /// No description provided for @statusWarning.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo'**
  String get statusWarning;

  /// No description provided for @statusExceeded.
  ///
  /// In vi, this message translates to:
  /// **'Vượt mức'**
  String get statusExceeded;

  /// No description provided for @spentAmountLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đã dùng: {amount}'**
  String spentAmountLabel(Object amount);

  /// No description provided for @remainingAmountLabel.
  ///
  /// In vi, this message translates to:
  /// **'Còn lại: {amount}'**
  String remainingAmountLabel(Object amount);

  /// No description provided for @limitLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hạn mức: '**
  String get limitLabel;

  /// No description provided for @selectFromGallery.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh từ thư viện'**
  String get selectFromGallery;

  /// No description provided for @receiptCaptureTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhập bằng ảnh hóa đơn'**
  String get receiptCaptureTitle;

  /// No description provided for @receiptCapturePlaceholder.
  ///
  /// In vi, this message translates to:
  /// **'Màn hình chụp hóa đơn'**
  String get receiptCapturePlaceholder;

  /// No description provided for @receiptCapture.
  ///
  /// In vi, this message translates to:
  /// **'Chụp hóa đơn'**
  String get receiptCapture;

  /// No description provided for @receiptAiTitle.
  ///
  /// In vi, this message translates to:
  /// **'AI hóa đơn'**
  String get receiptAiTitle;

  /// No description provided for @receiptAiGreeting.
  ///
  /// In vi, this message translates to:
  /// **'Chào bạn! Mình có thể đọc hóa đơn, tách giao dịch và tạo giao dịch ngay trong màn này.'**
  String get receiptAiGreeting;

  /// No description provided for @receiptAiSettings.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt AI hóa đơn'**
  String get receiptAiSettings;

  /// No description provided for @splitReceiptByCategory.
  ///
  /// In vi, this message translates to:
  /// **'Tách hóa đơn theo danh mục'**
  String get splitReceiptByCategory;

  /// No description provided for @splitReceiptByCategorySubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Bật để AI chia hóa đơn thành nhiều giao dịch.'**
  String get splitReceiptByCategorySubtitle;

  /// No description provided for @confirmBeforeSave.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận trước khi lưu'**
  String get confirmBeforeSave;

  /// No description provided for @confirmBeforeSaveSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Bật để xem lại kết quả trước khi tạo giao dịch.'**
  String get confirmBeforeSaveSubtitle;

  /// No description provided for @justTookReceiptPhoto.
  ///
  /// In vi, this message translates to:
  /// **'Tôi vừa chụp một hóa đơn'**
  String get justTookReceiptPhoto;

  /// No description provided for @justPickedReceiptImage.
  ///
  /// In vi, this message translates to:
  /// **'Tôi vừa chọn một ảnh hóa đơn'**
  String get justPickedReceiptImage;

  /// No description provided for @readingReceipt.
  ///
  /// In vi, this message translates to:
  /// **'Mình đang đọc hóa đơn bằng AI, đợi mình một chút nhé...'**
  String get readingReceipt;

  /// No description provided for @receiptScannedAutoSave.
  ///
  /// In vi, this message translates to:
  /// **'Mình đã đọc xong hóa đơn. Mình sẽ tự lưu giao dịch cho bạn.'**
  String get receiptScannedAutoSave;

  /// No description provided for @missingCategoryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có danh mục phù hợp'**
  String get missingCategoryTitle;

  /// No description provided for @missingCategoryMessage.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch \"{title}\" chưa khớp với danh mục đã có.'**
  String missingCategoryMessage(Object title);

  /// No description provided for @newCategoryName.
  ///
  /// In vi, this message translates to:
  /// **'Tên danh mục mới'**
  String get newCategoryName;

  /// No description provided for @newCategoryNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Ăn uống, Di chuyển...'**
  String get newCategoryNameHint;

  /// No description provided for @unknownCategoryNote.
  ///
  /// In vi, this message translates to:
  /// **'Nếu không tạo mới, giao dịch này sẽ để là Unknown.'**
  String get unknownCategoryNote;

  /// No description provided for @leaveUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Để Unknown'**
  String get leaveUnknown;

  /// No description provided for @createNewCategory.
  ///
  /// In vi, this message translates to:
  /// **'Tạo danh mục'**
  String get createNewCategory;

  /// No description provided for @newTransactionFallback.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch mới'**
  String get newTransactionFallback;

  /// No description provided for @newCategoryFallback.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục mới'**
  String get newCategoryFallback;

  /// No description provided for @categoryCreatedSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo danh mục mới'**
  String get categoryCreatedSuccess;

  /// No description provided for @createCategoryFailed.
  ///
  /// In vi, this message translates to:
  /// **'Tạo danh mục thất bại'**
  String get createCategoryFailed;

  /// No description provided for @receiptExpenseTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi nhận: Chi phí'**
  String get receiptExpenseTitle;

  /// No description provided for @receipt.
  ///
  /// In vi, this message translates to:
  /// **'Hóa đơn'**
  String get receipt;

  /// No description provided for @category.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục'**
  String get category;

  /// No description provided for @emptyCategorySaveNote.
  ///
  /// In vi, this message translates to:
  /// **'Nếu để trống, khi lưu hệ thống sẽ gợi ý tạo mới hoặc để Unknown.'**
  String get emptyCategorySaveNote;

  /// No description provided for @confirmSave.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận lưu'**
  String get confirmSave;

  /// No description provided for @saving.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu...'**
  String get saving;

  /// No description provided for @saveTransactionFailed.
  ///
  /// In vi, this message translates to:
  /// **'Lưu giao dịch thất bại.'**
  String get saveTransactionFailed;

  /// No description provided for @receiptTextOnlyHint.
  ///
  /// In vi, this message translates to:
  /// **'Màn này ưu tiên xử lý hóa đơn. Bạn bấm camera hoặc thư viện để gửi hóa đơn nhé.'**
  String get receiptTextOnlyHint;

  /// No description provided for @receiptInputHint.
  ///
  /// In vi, this message translates to:
  /// **'Gửi hóa đơn để Timi tách giao dịch...'**
  String get receiptInputHint;

  /// No description provided for @receiptTotalReadByAi.
  ///
  /// In vi, this message translates to:
  /// **'Tổng tiền AI đọc được: {amount}'**
  String receiptTotalReadByAi(Object amount);

  /// No description provided for @chooseCategory.
  ///
  /// In vi, this message translates to:
  /// **'Chọn danh mục'**
  String get chooseCategory;

  /// No description provided for @createFromReceipt.
  ///
  /// In vi, this message translates to:
  /// **'Tạo giao dịch từ hóa đơn'**
  String get createFromReceipt;

  /// No description provided for @restaurant.
  ///
  /// In vi, this message translates to:
  /// **'Nhà hàng'**
  String get restaurant;

  /// No description provided for @fastFood.
  ///
  /// In vi, this message translates to:
  /// **'Ăn nhanh'**
  String get fastFood;

  /// No description provided for @pizza.
  ///
  /// In vi, this message translates to:
  /// **'Pizza'**
  String get pizza;

  /// No description provided for @bread.
  ///
  /// In vi, this message translates to:
  /// **'Bánh mì'**
  String get bread;

  /// No description provided for @cake.
  ///
  /// In vi, this message translates to:
  /// **'Bánh ngọt'**
  String get cake;

  /// No description provided for @iceCream.
  ///
  /// In vi, this message translates to:
  /// **'Kem'**
  String get iceCream;

  /// No description provided for @coffee.
  ///
  /// In vi, this message translates to:
  /// **'Cà phê'**
  String get coffee;

  /// No description provided for @alcohol.
  ///
  /// In vi, this message translates to:
  /// **'Rượu bia'**
  String get alcohol;

  /// No description provided for @lunch.
  ///
  /// In vi, this message translates to:
  /// **'Ăn trưa'**
  String get lunch;

  /// No description provided for @supermarket.
  ///
  /// In vi, this message translates to:
  /// **'Siêu thị'**
  String get supermarket;

  /// No description provided for @shopping.
  ///
  /// In vi, this message translates to:
  /// **'Mua sắm'**
  String get shopping;

  /// No description provided for @giftBag.
  ///
  /// In vi, this message translates to:
  /// **'Túi quà'**
  String get giftBag;

  /// No description provided for @sale.
  ///
  /// In vi, this message translates to:
  /// **'Giảm giá'**
  String get sale;

  /// No description provided for @creditCard.
  ///
  /// In vi, this message translates to:
  /// **'Thẻ tín dụng'**
  String get creditCard;

  /// No description provided for @car.
  ///
  /// In vi, this message translates to:
  /// **'Ô tô'**
  String get car;

  /// No description provided for @motorbike.
  ///
  /// In vi, this message translates to:
  /// **'Xe máy'**
  String get motorbike;

  /// No description provided for @bicycle.
  ///
  /// In vi, this message translates to:
  /// **'Xe đạp'**
  String get bicycle;

  /// No description provided for @bus.
  ///
  /// In vi, this message translates to:
  /// **'Xe buýt'**
  String get bus;

  /// No description provided for @train.
  ///
  /// In vi, this message translates to:
  /// **'Tàu hỏa'**
  String get train;

  /// No description provided for @flight.
  ///
  /// In vi, this message translates to:
  /// **'Máy bay'**
  String get flight;

  /// No description provided for @boat.
  ///
  /// In vi, this message translates to:
  /// **'Tàu thủy'**
  String get boat;

  /// No description provided for @transport.
  ///
  /// In vi, this message translates to:
  /// **'Vận tải'**
  String get transport;

  /// No description provided for @delivery.
  ///
  /// In vi, this message translates to:
  /// **'Giao hàng'**
  String get delivery;

  /// No description provided for @home.
  ///
  /// In vi, this message translates to:
  /// **'Nhà ở'**
  String get home;

  /// No description provided for @electricity.
  ///
  /// In vi, this message translates to:
  /// **'Tiền điện'**
  String get electricity;

  /// No description provided for @water.
  ///
  /// In vi, this message translates to:
  /// **'Tiền nước'**
  String get water;

  /// No description provided for @internet.
  ///
  /// In vi, this message translates to:
  /// **'Internet'**
  String get internet;

  /// No description provided for @energy.
  ///
  /// In vi, this message translates to:
  /// **'Điện năng'**
  String get energy;

  /// No description provided for @furniture.
  ///
  /// In vi, this message translates to:
  /// **'Nội thất'**
  String get furniture;

  /// No description provided for @laundry.
  ///
  /// In vi, this message translates to:
  /// **'Giặt là'**
  String get laundry;

  /// No description provided for @repair.
  ///
  /// In vi, this message translates to:
  /// **'Sửa chữa'**
  String get repair;

  /// No description provided for @medical.
  ///
  /// In vi, this message translates to:
  /// **'Y tế'**
  String get medical;

  /// No description provided for @medicine.
  ///
  /// In vi, this message translates to:
  /// **'Thuốc'**
  String get medicine;

  /// No description provided for @gym.
  ///
  /// In vi, this message translates to:
  /// **'Gym'**
  String get gym;

  /// No description provided for @football.
  ///
  /// In vi, this message translates to:
  /// **'Bóng đá'**
  String get football;

  /// No description provided for @basketball.
  ///
  /// In vi, this message translates to:
  /// **'Bóng rổ'**
  String get basketball;

  /// No description provided for @swimming.
  ///
  /// In vi, this message translates to:
  /// **'Bơi lội'**
  String get swimming;

  /// No description provided for @running.
  ///
  /// In vi, this message translates to:
  /// **'Chạy bộ'**
  String get running;

  /// No description provided for @spa.
  ///
  /// In vi, this message translates to:
  /// **'Làm đẹp/Spa'**
  String get spa;

  /// No description provided for @movie.
  ///
  /// In vi, this message translates to:
  /// **'Phim ảnh'**
  String get movie;

  /// No description provided for @game.
  ///
  /// In vi, this message translates to:
  /// **'Trò chơi'**
  String get game;

  /// No description provided for @music.
  ///
  /// In vi, this message translates to:
  /// **'Âm nhạc'**
  String get music;

  /// No description provided for @theater.
  ///
  /// In vi, this message translates to:
  /// **'Sân khấu'**
  String get theater;

  /// No description provided for @photography.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh'**
  String get photography;

  /// No description provided for @travel.
  ///
  /// In vi, this message translates to:
  /// **'Du lịch'**
  String get travel;

  /// No description provided for @park.
  ///
  /// In vi, this message translates to:
  /// **'Công viên'**
  String get park;

  /// No description provided for @forest.
  ///
  /// In vi, this message translates to:
  /// **'Rừng núi'**
  String get forest;

  /// No description provided for @payment.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán'**
  String get payment;

  /// No description provided for @savingCategory.
  ///
  /// In vi, this message translates to:
  /// **'Tiết kiệm'**
  String get savingCategory;

  /// No description provided for @currencyExchange.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tệ'**
  String get currencyExchange;

  /// No description provided for @investment.
  ///
  /// In vi, this message translates to:
  /// **'Đầu tư'**
  String get investment;

  /// No description provided for @bank.
  ///
  /// In vi, this message translates to:
  /// **'Ngân hàng'**
  String get bank;

  /// No description provided for @phone.
  ///
  /// In vi, this message translates to:
  /// **'Điện thoại'**
  String get phone;

  /// No description provided for @hotCoffee.
  ///
  /// In vi, this message translates to:
  /// **'Cà phê nóng'**
  String get hotCoffee;

  /// No description provided for @waterBottle.
  ///
  /// In vi, this message translates to:
  /// **'Nước lọc'**
  String get waterBottle;

  /// No description provided for @strongAlcohol.
  ///
  /// In vi, this message translates to:
  /// **'Rượu mạnh'**
  String get strongAlcohol;

  /// No description provided for @wine.
  ///
  /// In vi, this message translates to:
  /// **'Rượu vang'**
  String get wine;

  /// No description provided for @cocktail.
  ///
  /// In vi, this message translates to:
  /// **'Cocktail'**
  String get cocktail;

  /// No description provided for @beer.
  ///
  /// In vi, this message translates to:
  /// **'Bia'**
  String get beer;

  /// No description provided for @teaMilkTea.
  ///
  /// In vi, this message translates to:
  /// **'Trà/Trà sữa'**
  String get teaMilkTea;

  /// No description provided for @bottledWater.
  ///
  /// In vi, this message translates to:
  /// **'Nước đóng chai'**
  String get bottledWater;

  /// No description provided for @pet.
  ///
  /// In vi, this message translates to:
  /// **'Thú cưng'**
  String get pet;

  /// No description provided for @charity.
  ///
  /// In vi, this message translates to:
  /// **'Từ thiện'**
  String get charity;

  /// No description provided for @settingsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get settingsTitle;

  /// No description provided for @language.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get language;

  /// No description provided for @vietnamese.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Việt'**
  String get vietnamese;

  /// No description provided for @english.
  ///
  /// In vi, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @theme.
  ///
  /// In vi, this message translates to:
  /// **'Giao diện'**
  String get theme;

  /// No description provided for @systemTheme.
  ///
  /// In vi, this message translates to:
  /// **'Theo hệ thống'**
  String get systemTheme;

  /// No description provided for @lightTheme.
  ///
  /// In vi, this message translates to:
  /// **'Sáng'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In vi, this message translates to:
  /// **'Tối'**
  String get darkTheme;

  /// No description provided for @notificationsEnabled.
  ///
  /// In vi, this message translates to:
  /// **'Bật thông báo'**
  String get notificationsEnabled;

  /// No description provided for @notificationsWithCount.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo ({count})'**
  String notificationsWithCount(Object count);

  /// No description provided for @cancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa'**
  String get edit;

  /// No description provided for @save.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get save;

  /// No description provided for @confirm.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận'**
  String get confirm;

  /// No description provided for @loading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In vi, this message translates to:
  /// **'Có lỗi xảy ra'**
  String get error;

  /// No description provided for @noData.
  ///
  /// In vi, this message translates to:
  /// **'Không có dữ liệu'**
  String get noData;

  /// No description provided for @unknown.
  ///
  /// In vi, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @notDetermined.
  ///
  /// In vi, this message translates to:
  /// **'Không xác định'**
  String get notDetermined;

  /// No description provided for @searchByTitleOrNote.
  ///
  /// In vi, this message translates to:
  /// **'Tìm theo tiêu đề hoặc ghi chú...'**
  String get searchByTitleOrNote;

  /// No description provided for @deleteTransaction.
  ///
  /// In vi, this message translates to:
  /// **'Xóa giao dịch'**
  String get deleteTransaction;

  /// No description provided for @confirmDeleteTransaction.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có chắc muốn xóa giao dịch \"{title}\" không?'**
  String confirmDeleteTransaction(Object title);

  /// No description provided for @selectAll.
  ///
  /// In vi, this message translates to:
  /// **'Chọn tất cả'**
  String get selectAll;

  /// No description provided for @unselectAll.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ chọn tất cả'**
  String get unselectAll;

  /// No description provided for @deleteSelectedTransactionsTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Xóa giao dịch đã chọn'**
  String get deleteSelectedTransactionsTooltip;

  /// No description provided for @selectedCount.
  ///
  /// In vi, this message translates to:
  /// **'Đã chọn {count}'**
  String selectedCount(Object count);

  /// No description provided for @confirmDeleteSelectedTransactions.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có chắc muốn xóa {count} giao dịch đã chọn không?'**
  String confirmDeleteSelectedTransactions(Object count);

  /// No description provided for @deletedTransactions.
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa {count} giao dịch'**
  String deletedTransactions(Object count);

  /// No description provided for @type.
  ///
  /// In vi, this message translates to:
  /// **'Loại'**
  String get type;

  /// No description provided for @from.
  ///
  /// In vi, this message translates to:
  /// **'Từ ngày'**
  String get from;

  /// No description provided for @to.
  ///
  /// In vi, this message translates to:
  /// **'Đến ngày'**
  String get to;

  /// No description provided for @amountLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền'**
  String get amountLabel;

  /// No description provided for @requiredField.
  ///
  /// In vi, this message translates to:
  /// **'{field} là bắt buộc'**
  String requiredField(Object field);

  /// No description provided for @aiAssistantTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo giao dịch với Timi'**
  String get aiAssistantTitle;

  /// No description provided for @aiWelcome.
  ///
  /// In vi, this message translates to:
  /// **'Chào bạn! Mình có thể giúp bạn ghi chi tiêu bằng hóa đơn, giọng nói hoặc nhập text.'**
  String get aiWelcome;

  /// No description provided for @aiReadingReceipt.
  ///
  /// In vi, this message translates to:
  /// **'Mình đang đọc hóa đơn và tạo một giao dịch...'**
  String get aiReadingReceipt;

  /// No description provided for @aiReadingReceiptSplit.
  ///
  /// In vi, this message translates to:
  /// **'Mình đang đọc hóa đơn và tách giao dịch theo danh mục...'**
  String get aiReadingReceiptSplit;

  /// No description provided for @aiAnalyzingVoice.
  ///
  /// In vi, this message translates to:
  /// **'Mình đang phân tích giọng nói...'**
  String get aiAnalyzingVoice;

  /// No description provided for @aiAnalyzingText.
  ///
  /// In vi, this message translates to:
  /// **'Mình đang phân tích nội dung...'**
  String get aiAnalyzingText;

  /// No description provided for @aiSavingVoice.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu giao dịch từ giọng nói...'**
  String get aiSavingVoice;

  /// No description provided for @aiSavedVoice.
  ///
  /// In vi, this message translates to:
  /// **'Mình đã lưu giao dịch từ giọng nói cho bạn.'**
  String get aiSavedVoice;

  /// No description provided for @aiSavedTransaction.
  ///
  /// In vi, this message translates to:
  /// **'Mình đã lưu giao dịch cho bạn.'**
  String get aiSavedTransaction;

  /// No description provided for @aiSaveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Lưu giao dịch thất bại.'**
  String get aiSaveFailed;

  /// No description provided for @scanReceipt.
  ///
  /// In vi, this message translates to:
  /// **'Quét hóa đơn'**
  String get scanReceipt;

  /// No description provided for @voiceInput.
  ///
  /// In vi, this message translates to:
  /// **'Nhập giọng nói'**
  String get voiceInput;

  /// No description provided for @inputHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: bữa tối 100k, mua sắm 400k'**
  String get inputHint;

  /// No description provided for @processing.
  ///
  /// In vi, this message translates to:
  /// **'Đang xử lý...'**
  String get processing;

  /// No description provided for @totalLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tổng: {amount}'**
  String totalLabel(Object amount);

  /// No description provided for @saved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu'**
  String get saved;

  /// No description provided for @voiceConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận giao dịch từ giọng nói'**
  String get voiceConfirm;

  /// No description provided for @amount.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền'**
  String get amount;

  /// No description provided for @invalidAmount.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền không hợp lệ'**
  String get invalidAmount;

  /// No description provided for @emptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu đề không được để trống'**
  String get emptyTitle;

  /// No description provided for @amountGreaterThanZero.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền phải lớn hơn 0'**
  String get amountGreaterThanZero;

  /// No description provided for @title.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu đề'**
  String get title;

  /// No description provided for @note.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get note;

  /// No description provided for @unknownCategory.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục không xác định'**
  String get unknownCategory;

  /// No description provided for @someThingWentWrong.
  ///
  /// In vi, this message translates to:
  /// **'Có lỗi xảy ra'**
  String get someThingWentWrong;

  /// No description provided for @expenseFromReceipt.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiêu từ hóa đơn'**
  String get expenseFromReceipt;

  /// No description provided for @naviHome.
  ///
  /// In vi, this message translates to:
  /// **'Trang chủ'**
  String get naviHome;

  /// No description provided for @naviTransactions.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch'**
  String get naviTransactions;

  /// No description provided for @naviCreate.
  ///
  /// In vi, this message translates to:
  /// **'Tạo mới'**
  String get naviCreate;

  /// No description provided for @naviMoneyTools.
  ///
  /// In vi, this message translates to:
  /// **'Công cụ'**
  String get naviMoneyTools;

  /// No description provided for @naviSettings.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get naviSettings;

  /// No description provided for @today.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm qua'**
  String get yesterday;

  /// No description provided for @thisWeek.
  ///
  /// In vi, this message translates to:
  /// **'Tuần này'**
  String get thisWeek;

  /// No description provided for @older.
  ///
  /// In vi, this message translates to:
  /// **'Cũ hơn'**
  String get older;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
