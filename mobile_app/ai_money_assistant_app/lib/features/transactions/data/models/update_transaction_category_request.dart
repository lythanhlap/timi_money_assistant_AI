class UpdateTransactionCategoryRequest {
  final int? categoryId;

  UpdateTransactionCategoryRequest({
    this.categoryId,
  });

  Map<String, dynamic> toJson() {
    return {
      'category_id': categoryId,
    };
  }
}