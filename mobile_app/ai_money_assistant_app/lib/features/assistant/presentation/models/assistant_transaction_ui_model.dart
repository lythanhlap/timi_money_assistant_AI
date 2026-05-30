import 'package:flutter/material.dart';

class AssistantTransactionUiModel {
  final String title;
  final String subtitle;
  final double amount;
  final String type;
  final String categoryName;
  final String categoryIcon;
  final String categoryColor;

  const AssistantTransactionUiModel({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.type,
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryColor,
  });
}