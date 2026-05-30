// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appName => 'AI Money Assistant';

  @override
  String get login => 'Đăng nhập';

  @override
  String get loginTitle => 'Đăng nhập';

  @override
  String get loginSubtitle => 'Tiếp tục quản lý tài chính của bạn';

  @override
  String get loginLoading => 'Đang đăng nhập...';

  @override
  String get loginSuccess => 'Đăng nhập thành công';

  @override
  String get email => 'Email';

  @override
  String get enterEmail => 'Nhập email';

  @override
  String get password => 'Mật khẩu';

  @override
  String get enterPassword => 'Nhập mật khẩu';

  @override
  String get noAccountRegisterNow => 'Chưa có tài khoản? Đăng ký ngay';

  @override
  String get register => 'Đăng ký';

  @override
  String get registerTitle => 'Đăng ký';

  @override
  String get createNewAccount => 'Tạo tài khoản mới';

  @override
  String get registerSubtitle =>
      'Sau khi đăng ký, backend sẽ seed các danh mục mặc định cho user.';

  @override
  String get fullName => 'Họ và tên';

  @override
  String get phoneNumber => 'Số điện thoại';

  @override
  String get confirmPassword => 'Nhập lại mật khẩu';

  @override
  String get registerLoading => 'Đang đăng ký...';

  @override
  String get registerSuccess => 'Đăng ký thành công';

  @override
  String get registerFailed => 'Đăng ký thất bại';

  @override
  String get alreadyHaveAccountLogin => 'Đã có tài khoản? Đăng nhập';

  @override
  String get dashboard => 'Tổng quan';

  @override
  String get menu => 'Menu';

  @override
  String get profile => 'Hồ sơ';

  @override
  String get reports => 'Báo cáo';

  @override
  String get budgets => 'Ngân sách';

  @override
  String get settings => 'Cài đặt';

  @override
  String get month => 'Tháng';

  @override
  String monthLabel(Object month) {
    return 'Tháng $month';
  }

  @override
  String get year => 'Năm';

  @override
  String get noDashboardData => 'Không có dữ liệu dashboard';

  @override
  String get incomeShort => 'Thu';

  @override
  String get expenseShort => 'Chi';

  @override
  String get currentBalance => 'Số dư hiện tại';

  @override
  String get negativeBalance => 'Số dư âm';

  @override
  String get quickActions => 'Thao tác nhanh';

  @override
  String get add => 'Thêm';

  @override
  String get transactions => 'Giao dịch';

  @override
  String get transactionType => 'Loại giao dịch';

  @override
  String get categories => 'Danh mục';

  @override
  String get expenseCategoryInMonth => 'Danh mục chi tiêu trong tháng';

  @override
  String get incomeCategoryInMonth => 'Danh mục thu nhập trong tháng';

  @override
  String get expense => 'Chi tiêu';

  @override
  String get income => 'Thu nhập';

  @override
  String get recentTransactions => 'Giao dịch gần đây';

  @override
  String get noTransactions => 'Chưa có giao dịch nào';

  @override
  String get budgetWarnings => 'Cảnh báo ngân sách';

  @override
  String get noBudgetWarnings => 'Chưa có cảnh báo ngân sách';

  @override
  String get topExpenseCategories => 'Top danh mục chi tiêu';

  @override
  String get noExpenseCategoryData => 'Chưa có dữ liệu chi tiêu theo danh mục';

  @override
  String usedAmount(Object amount) {
    return 'Đã dùng: $amount';
  }

  @override
  String get usedAmountText => 'Đã dùng';

  @override
  String get budgetExceeded => 'Vượt mức';

  @override
  String get budgetWarning => 'Cảnh báo';

  @override
  String get safe => 'An toàn';

  @override
  String spentAmount(Object amount) {
    return 'Đã dùng: $amount';
  }

  @override
  String get budgetsTitle => 'Ngân sách';

  @override
  String get createBudget => 'Tạo ngân sách';

  @override
  String get editBudget => 'Chỉnh sửa ngân sách';

  @override
  String get budgetDetail => 'Chi tiết ngân sách';

  @override
  String get budgetLimit => 'Hạn mức ngân sách';

  @override
  String get expenseCategory => 'Danh mục chi tiêu';

  @override
  String get incomeCategoryLabel => 'Danh mục thu nhập';

  @override
  String get selectCategoryRequired => 'Vui lòng chọn danh mục';

  @override
  String get limitRequired => 'Hạn mức';

  @override
  String get limitMustBeGreaterThanZero => 'Hạn mức phải lớn hơn 0';

  @override
  String get createBudgetSubmit => 'Tạo ngân sách';

  @override
  String get saveChanges => 'Lưu thay đổi';

  @override
  String get createSuccess => 'Tạo thành công';

  @override
  String get createFailed => 'Tạo thất bại';

  @override
  String get updateSuccess => 'Cập nhật thành công';

  @override
  String get updateFailed => 'Cập nhật thất bại';

  @override
  String get deleteSuccess => 'Xóa thành công';

  @override
  String get deleteFailed => 'Xóa thất bại';

  @override
  String get deleteBudget => 'Xóa ngân sách';

  @override
  String confirmDeleteBudget(Object name) {
    return 'Bạn có chắc muốn xóa ngân sách \"$name\" không?';
  }

  @override
  String get filter => 'Bộ lọc';

  @override
  String get clearFilter => 'Xóa lọc';

  @override
  String get all => 'Tất cả';

  @override
  String get active => 'Đang hoạt động';

  @override
  String get expired => 'Đã hết hạn';

  @override
  String get warning => 'Cảnh báo';

  @override
  String get exceeded => 'Vượt mức';

  @override
  String get lastThreeMonths => '3 tháng gần nhất';

  @override
  String get noMatchingBudget => 'Không có ngân sách phù hợp';

  @override
  String get filteringAlertBudgets => 'Đang lọc ngân sách cảnh báo / vượt mức';

  @override
  String budgetAlertInThisMonth(Object count) {
    return 'Có $count ngân sách đang trong tình trạng cảnh báo hoặc vượt mức trong tháng này';
  }

  @override
  String get view => 'Xem';

  @override
  String get removeFilter => 'Bỏ lọc';

  @override
  String get time => 'Thời gian';

  @override
  String get spent => 'Đã chi';

  @override
  String get remaining => 'Còn lại';

  @override
  String get budgetTransactions => 'Giao dịch thuộc ngân sách này';

  @override
  String get noBudgetTransactions =>
      'Chưa có giao dịch nào trong ngân sách này';

  @override
  String get cannotLoadTransactions => 'Không tải được danh sách giao dịch';

  @override
  String get categoriesTitle => 'Danh mục';

  @override
  String get createCategory => 'Tạo danh mục';

  @override
  String get editCategory => 'Chỉnh sửa danh mục';

  @override
  String get deleteCategory => 'Xóa danh mục';

  @override
  String get confirmDeleteCategory =>
      'Bạn có chắc muốn xóa danh mục này không?';

  @override
  String get categoryName => 'Tên danh mục';

  @override
  String get categoryType => 'Loại danh mục';

  @override
  String get allCategories => 'Tất cả';

  @override
  String get expenseCategories => 'Chi tiêu';

  @override
  String get incomeCategories => 'Thu nhập';

  @override
  String get noCategories => 'Chưa có danh mục nào';

  @override
  String get incomeCategory => 'Danh mục thu nhập';

  @override
  String get expenseCategoryLabel => 'Danh mục chi tiêu';

  @override
  String get icon => 'Icon';

  @override
  String get chooseIcon => 'Chọn icon';

  @override
  String get chooseIconSubtitle => 'Bấm để mở danh sách icon có tìm kiếm';

  @override
  String selectedIcon(Object icon) {
    return 'Đã chọn: $icon';
  }

  @override
  String get searchIconHint => 'Tìm icon... ví dụ: restaurant, car, pay';

  @override
  String get noIconFound => 'Không tìm thấy icon phù hợp';

  @override
  String get color => 'Màu sắc';

  @override
  String get chooseColor => 'Chọn màu';

  @override
  String get choose => 'Chọn';

  @override
  String get categoryPreview => 'Xem trước danh mục';

  @override
  String get other => 'Khác';

  @override
  String categoryTransactionsSearchHint(Object name) {
    return 'Tìm kiếm trong $name...';
  }

  @override
  String get noMatchingTransactions => 'Không có giao dịch nào phù hợp';

  @override
  String get total => 'Tổng cộng';

  @override
  String get noChartData => 'Chưa có dữ liệu';

  @override
  String showMore(Object count) {
    return 'Xem thêm ($count)';
  }

  @override
  String get collapse => 'Thu gọn';

  @override
  String get updateCategorySuccess => 'Cập nhật danh mục thành công';

  @override
  String get profileTitle => 'Hồ sơ';

  @override
  String get editProfile => 'Chỉnh sửa hồ sơ';

  @override
  String get changePassword => 'Đổi mật khẩu';

  @override
  String get logout => 'Đăng xuất';

  @override
  String get loadingProfile => 'Đang tải hồ sơ...';

  @override
  String get noProfileData => 'Không có dữ liệu hồ sơ';

  @override
  String get noPhoneNumber => 'Chưa có số điện thoại';

  @override
  String get oldPassword => 'Mật khẩu cũ';

  @override
  String get newPassword => 'Mật khẩu mới';

  @override
  String get confirmNewPassword => 'Nhập lại mật khẩu mới';

  @override
  String get updatePassword => 'Cập nhật mật khẩu';

  @override
  String get changePasswordSuccess => 'Đổi mật khẩu thành công';

  @override
  String get assistantTitle => 'Timi';

  @override
  String get personalFinanceAssistant => 'Trợ lý tài chính Timi';

  @override
  String get assistantIntro =>
      'Mình có thể giúp bạn xem chi tiêu, ngân sách, số dư và gợi ý tiết kiệm.';

  @override
  String get askAIHint => 'Hỏi Timi về chi tiêu của bạn...';

  @override
  String get typing => 'Đang trả lời...';

  @override
  String get clearChatHistory => 'Xóa lịch sử chat';

  @override
  String get confirmClearChatHistory =>
      'Bạn có chắc muốn xóa toàn bộ lịch sử trò chuyện không?';

  @override
  String get questionMonthlySpending => 'Tháng này tôi chi tiêu thế nào?';

  @override
  String get questionDangerBudget => 'Ngân sách nào đang nguy hiểm?';

  @override
  String get questionSavingAdvice => 'Tôi nên tiết kiệm khoản nào?';

  @override
  String get questionTopCategory => 'Danh mục nào tôi đang chi nhiều nhất?';

  @override
  String get questionBudgetOk => 'Ngân sách của tôi có ổn không?';

  @override
  String get open => 'Mở';

  @override
  String get askAboutUrSpending => 'Hỏi về chi tiêu của bạn';

  @override
  String notificationsTitle(Object count) {
    return 'Thông báo ($count)';
  }

  @override
  String get notifications => 'Thông báo';

  @override
  String get notificationDetail => 'Chi tiết thông báo';

  @override
  String get noNotifications => 'Chưa có thông báo nào';

  @override
  String get retry => 'Thử lại';

  @override
  String get notFoundNotification => 'Không tìm thấy thông báo';

  @override
  String get budgetWarningLabel => 'Cảnh báo ngân sách';

  @override
  String get budgetExceededLabel => 'Vượt ngân sách';

  @override
  String get reminder => 'Nhắc nhở';

  @override
  String get moneyTools => 'Công cụ';

  @override
  String get budgetsSubtitle => 'Quản lý ngân sách và cảnh báo';

  @override
  String get reportsSubtitle => 'Xem báo cáo tài chính';

  @override
  String get categoriesSubtitle => 'Quản lý danh mục thu/chi';

  @override
  String get notificationsSubtitle => 'Quản lý thông báo';

  @override
  String get reportsTitle => 'Báo cáo thống kê';

  @override
  String get financeReport => 'Báo cáo tài chính';

  @override
  String get exportReport => 'Xuất báo cáo';

  @override
  String get exportPdfSuccess => 'Đã xuất PDF thành công';

  @override
  String exportPdfFailed(Object error) {
    return 'Xuất PDF thất bại: $error';
  }

  @override
  String get exportExcelSuccess => 'Đã xuất Excel thành công';

  @override
  String exportExcelFailed(Object error) {
    return 'Xuất Excel thất bại: $error';
  }

  @override
  String get startDateAfterEndDate =>
      'Ngày bắt đầu không được lớn hơn ngày kết thúc';

  @override
  String get endDateBeforeStartDate =>
      'Ngày kết thúc không được nhỏ hơn ngày bắt đầu';

  @override
  String get expenseCompare => 'So sánh Chi tiêu';

  @override
  String get incomeCompare => 'So sánh Thu nhập';

  @override
  String cannotLoadBudgetLimitOverview(Object error) {
    return 'Không tải được tổng quan hạn mức: $error';
  }

  @override
  String get budgetOverview => 'Tổng quan hạn mức';

  @override
  String get statistics => 'Thống kê';

  @override
  String get periodLimit => 'Hạn mức kỳ này';

  @override
  String get spentInPeriod => 'Đã dùng trong kỳ';

  @override
  String get remainingInPeriod => 'Còn lại trong kỳ';

  @override
  String get stable => 'Ổn định';

  @override
  String get attention => 'Cần chú ý';

  @override
  String get available => 'Khả dụng';

  @override
  String get overLimit => 'Vượt hạn mức';

  @override
  String get statusSafe => 'An toàn';

  @override
  String get statusWarning => 'Cảnh báo';

  @override
  String get statusExceeded => 'Vượt mức';

  @override
  String spentAmountLabel(Object amount) {
    return 'Đã dùng: $amount';
  }

  @override
  String remainingAmountLabel(Object amount) {
    return 'Còn lại: $amount';
  }

  @override
  String get limitLabel => 'Hạn mức: ';

  @override
  String get selectFromGallery => 'Chọn ảnh từ thư viện';

  @override
  String get receiptCaptureTitle => 'Nhập bằng ảnh hóa đơn';

  @override
  String get receiptCapturePlaceholder => 'Màn hình chụp hóa đơn';

  @override
  String get receiptCapture => 'Chụp hóa đơn';

  @override
  String get receiptAiTitle => 'AI hóa đơn';

  @override
  String get receiptAiGreeting =>
      'Chào bạn! Mình có thể đọc hóa đơn, tách giao dịch và tạo giao dịch ngay trong màn này.';

  @override
  String get receiptAiSettings => 'Cài đặt AI hóa đơn';

  @override
  String get splitReceiptByCategory => 'Tách hóa đơn theo danh mục';

  @override
  String get splitReceiptByCategorySubtitle =>
      'Bật để AI chia hóa đơn thành nhiều giao dịch.';

  @override
  String get confirmBeforeSave => 'Xác nhận trước khi lưu';

  @override
  String get confirmBeforeSaveSubtitle =>
      'Bật để xem lại kết quả trước khi tạo giao dịch.';

  @override
  String get justTookReceiptPhoto => 'Tôi vừa chụp một hóa đơn';

  @override
  String get justPickedReceiptImage => 'Tôi vừa chọn một ảnh hóa đơn';

  @override
  String get readingReceipt =>
      'Mình đang đọc hóa đơn bằng AI, đợi mình một chút nhé...';

  @override
  String get receiptScannedAutoSave =>
      'Mình đã đọc xong hóa đơn. Mình sẽ tự lưu giao dịch cho bạn.';

  @override
  String get missingCategoryTitle => 'Chưa có danh mục phù hợp';

  @override
  String missingCategoryMessage(Object title) {
    return 'Giao dịch \"$title\" chưa khớp với danh mục đã có.';
  }

  @override
  String get newCategoryName => 'Tên danh mục mới';

  @override
  String get newCategoryNameHint => 'Ví dụ: Ăn uống, Di chuyển...';

  @override
  String get unknownCategoryNote =>
      'Nếu không tạo mới, giao dịch này sẽ để là Unknown.';

  @override
  String get leaveUnknown => 'Để Unknown';

  @override
  String get createNewCategory => 'Tạo danh mục';

  @override
  String get newTransactionFallback => 'Giao dịch mới';

  @override
  String get newCategoryFallback => 'Danh mục mới';

  @override
  String get categoryCreatedSuccess => 'Đã tạo danh mục mới';

  @override
  String get createCategoryFailed => 'Tạo danh mục thất bại';

  @override
  String get receiptExpenseTitle => 'Đã ghi nhận: Chi phí';

  @override
  String get receipt => 'Hóa đơn';

  @override
  String get category => 'Danh mục';

  @override
  String get emptyCategorySaveNote =>
      'Nếu để trống, khi lưu hệ thống sẽ gợi ý tạo mới hoặc để Unknown.';

  @override
  String get confirmSave => 'Xác nhận lưu';

  @override
  String get saving => 'Đang lưu...';

  @override
  String get saveTransactionFailed => 'Lưu giao dịch thất bại.';

  @override
  String get receiptTextOnlyHint =>
      'Màn này ưu tiên xử lý hóa đơn. Bạn bấm camera hoặc thư viện để gửi hóa đơn nhé.';

  @override
  String get receiptInputHint => 'Gửi hóa đơn để Timi tách giao dịch...';

  @override
  String receiptTotalReadByAi(Object amount) {
    return 'Tổng tiền AI đọc được: $amount';
  }

  @override
  String get chooseCategory => 'Chọn danh mục';

  @override
  String get createFromReceipt => 'Tạo giao dịch từ hóa đơn';

  @override
  String get restaurant => 'Nhà hàng';

  @override
  String get fastFood => 'Ăn nhanh';

  @override
  String get pizza => 'Pizza';

  @override
  String get bread => 'Bánh mì';

  @override
  String get cake => 'Bánh ngọt';

  @override
  String get iceCream => 'Kem';

  @override
  String get coffee => 'Cà phê';

  @override
  String get alcohol => 'Rượu bia';

  @override
  String get lunch => 'Ăn trưa';

  @override
  String get supermarket => 'Siêu thị';

  @override
  String get shopping => 'Mua sắm';

  @override
  String get giftBag => 'Túi quà';

  @override
  String get sale => 'Giảm giá';

  @override
  String get creditCard => 'Thẻ tín dụng';

  @override
  String get car => 'Ô tô';

  @override
  String get motorbike => 'Xe máy';

  @override
  String get bicycle => 'Xe đạp';

  @override
  String get bus => 'Xe buýt';

  @override
  String get train => 'Tàu hỏa';

  @override
  String get flight => 'Máy bay';

  @override
  String get boat => 'Tàu thủy';

  @override
  String get transport => 'Vận tải';

  @override
  String get delivery => 'Giao hàng';

  @override
  String get home => 'Nhà ở';

  @override
  String get electricity => 'Tiền điện';

  @override
  String get water => 'Tiền nước';

  @override
  String get internet => 'Internet';

  @override
  String get energy => 'Điện năng';

  @override
  String get furniture => 'Nội thất';

  @override
  String get laundry => 'Giặt là';

  @override
  String get repair => 'Sửa chữa';

  @override
  String get medical => 'Y tế';

  @override
  String get medicine => 'Thuốc';

  @override
  String get gym => 'Gym';

  @override
  String get football => 'Bóng đá';

  @override
  String get basketball => 'Bóng rổ';

  @override
  String get swimming => 'Bơi lội';

  @override
  String get running => 'Chạy bộ';

  @override
  String get spa => 'Làm đẹp/Spa';

  @override
  String get movie => 'Phim ảnh';

  @override
  String get game => 'Trò chơi';

  @override
  String get music => 'Âm nhạc';

  @override
  String get theater => 'Sân khấu';

  @override
  String get photography => 'Chụp ảnh';

  @override
  String get travel => 'Du lịch';

  @override
  String get park => 'Công viên';

  @override
  String get forest => 'Rừng núi';

  @override
  String get payment => 'Thanh toán';

  @override
  String get savingCategory => 'Tiết kiệm';

  @override
  String get currencyExchange => 'Ngoại tệ';

  @override
  String get investment => 'Đầu tư';

  @override
  String get bank => 'Ngân hàng';

  @override
  String get phone => 'Điện thoại';

  @override
  String get hotCoffee => 'Cà phê nóng';

  @override
  String get waterBottle => 'Nước lọc';

  @override
  String get strongAlcohol => 'Rượu mạnh';

  @override
  String get wine => 'Rượu vang';

  @override
  String get cocktail => 'Cocktail';

  @override
  String get beer => 'Bia';

  @override
  String get teaMilkTea => 'Trà/Trà sữa';

  @override
  String get bottledWater => 'Nước đóng chai';

  @override
  String get pet => 'Thú cưng';

  @override
  String get charity => 'Từ thiện';

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get vietnamese => 'Tiếng Việt';

  @override
  String get english => 'English';

  @override
  String get theme => 'Giao diện';

  @override
  String get systemTheme => 'Theo hệ thống';

  @override
  String get lightTheme => 'Sáng';

  @override
  String get darkTheme => 'Tối';

  @override
  String get notificationsEnabled => 'Bật thông báo';

  @override
  String notificationsWithCount(Object count) {
    return 'Thông báo ($count)';
  }

  @override
  String get cancel => 'Hủy';

  @override
  String get delete => 'Xóa';

  @override
  String get edit => 'Chỉnh sửa';

  @override
  String get save => 'Lưu';

  @override
  String get confirm => 'Xác nhận';

  @override
  String get loading => 'Đang tải...';

  @override
  String get error => 'Có lỗi xảy ra';

  @override
  String get noData => 'Không có dữ liệu';

  @override
  String get unknown => 'Unknown';

  @override
  String get notDetermined => 'Không xác định';

  @override
  String get searchByTitleOrNote => 'Tìm theo tiêu đề hoặc ghi chú...';

  @override
  String get deleteTransaction => 'Xóa giao dịch';

  @override
  String confirmDeleteTransaction(Object title) {
    return 'Bạn có chắc muốn xóa giao dịch \"$title\" không?';
  }

  @override
  String get selectAll => 'Chọn tất cả';

  @override
  String get unselectAll => 'Bỏ chọn tất cả';

  @override
  String get deleteSelectedTransactionsTooltip => 'Xóa giao dịch đã chọn';

  @override
  String selectedCount(Object count) {
    return 'Đã chọn $count';
  }

  @override
  String confirmDeleteSelectedTransactions(Object count) {
    return 'Bạn có chắc muốn xóa $count giao dịch đã chọn không?';
  }

  @override
  String deletedTransactions(Object count) {
    return 'Đã xóa $count giao dịch';
  }

  @override
  String get type => 'Loại';

  @override
  String get from => 'Từ ngày';

  @override
  String get to => 'Đến ngày';

  @override
  String get amountLabel => 'Số tiền';

  @override
  String requiredField(Object field) {
    return '$field là bắt buộc';
  }

  @override
  String get aiAssistantTitle => 'Tạo giao dịch với Timi';

  @override
  String get aiWelcome =>
      'Chào bạn! Mình có thể giúp bạn ghi chi tiêu bằng hóa đơn, giọng nói hoặc nhập text.';

  @override
  String get aiReadingReceipt =>
      'Mình đang đọc hóa đơn và tạo một giao dịch...';

  @override
  String get aiReadingReceiptSplit =>
      'Mình đang đọc hóa đơn và tách giao dịch theo danh mục...';

  @override
  String get aiAnalyzingVoice => 'Mình đang phân tích giọng nói...';

  @override
  String get aiAnalyzingText => 'Mình đang phân tích nội dung...';

  @override
  String get aiSavingVoice => 'Đang lưu giao dịch từ giọng nói...';

  @override
  String get aiSavedVoice => 'Mình đã lưu giao dịch từ giọng nói cho bạn.';

  @override
  String get aiSavedTransaction => 'Mình đã lưu giao dịch cho bạn.';

  @override
  String get aiSaveFailed => 'Lưu giao dịch thất bại.';

  @override
  String get scanReceipt => 'Quét hóa đơn';

  @override
  String get voiceInput => 'Nhập giọng nói';

  @override
  String get inputHint => 'VD: bữa tối 100k, mua sắm 400k';

  @override
  String get processing => 'Đang xử lý...';

  @override
  String totalLabel(Object amount) {
    return 'Tổng: $amount';
  }

  @override
  String get saved => 'Đã lưu';

  @override
  String get voiceConfirm => 'Xác nhận giao dịch từ giọng nói';

  @override
  String get amount => 'Số tiền';

  @override
  String get invalidAmount => 'Số tiền không hợp lệ';

  @override
  String get emptyTitle => 'Tiêu đề không được để trống';

  @override
  String get amountGreaterThanZero => 'Số tiền phải lớn hơn 0';

  @override
  String get title => 'Tiêu đề';

  @override
  String get note => 'Ghi chú';

  @override
  String get unknownCategory => 'Danh mục không xác định';

  @override
  String get someThingWentWrong => 'Có lỗi xảy ra';

  @override
  String get expenseFromReceipt => 'Chi tiêu từ hóa đơn';

  @override
  String get naviHome => 'Trang chủ';

  @override
  String get naviTransactions => 'Giao dịch';

  @override
  String get naviCreate => 'Tạo mới';

  @override
  String get naviMoneyTools => 'Công cụ';

  @override
  String get naviSettings => 'Cài đặt';

  @override
  String get today => 'Hôm nay';

  @override
  String get yesterday => 'Hôm qua';

  @override
  String get thisWeek => 'Tuần này';

  @override
  String get older => 'Cũ hơn';
}
