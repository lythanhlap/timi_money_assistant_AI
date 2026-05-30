import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final receiptAiSettingsProvider =
StateNotifierProvider<ReceiptAiSettingsNotifier, ReceiptAiSettingsState>(
      (ref) => ReceiptAiSettingsNotifier()..load(),
);

class ReceiptAiSettingsState {
  final bool splitReceipt;
  final bool confirmBeforeSave;

  const ReceiptAiSettingsState({
    required this.splitReceipt,
    required this.confirmBeforeSave,
  });

  factory ReceiptAiSettingsState.initial() {
    return const ReceiptAiSettingsState(
      splitReceipt: true,
      confirmBeforeSave: true,
    );
  }

  ReceiptAiSettingsState copyWith({
    bool? splitReceipt,
    bool? confirmBeforeSave,
  }) {
    return ReceiptAiSettingsState(
      splitReceipt: splitReceipt ?? this.splitReceipt,
      confirmBeforeSave: confirmBeforeSave ?? this.confirmBeforeSave,
    );
  }
}

class ReceiptAiSettingsNotifier extends StateNotifier<ReceiptAiSettingsState> {
  ReceiptAiSettingsNotifier() : super(ReceiptAiSettingsState.initial());

  static const _splitKey = 'receipt_ai_split_receipt';
  static const _confirmKey = 'receipt_ai_confirm_before_save';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    state = ReceiptAiSettingsState(
      splitReceipt: prefs.getBool(_splitKey) ?? true,
      confirmBeforeSave: prefs.getBool(_confirmKey) ?? true,
    );
  }

  Future<void> setSplitReceipt(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_splitKey, value);
    state = state.copyWith(splitReceipt: value);
  }

  Future<void> setConfirmBeforeSave(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_confirmKey, value);
    state = state.copyWith(confirmBeforeSave: value);
  }
}