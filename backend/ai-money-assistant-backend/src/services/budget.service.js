const Budget = require("../models/budget.model");
const Category = require("../models/category.model");

const validateBudgetData = async (userId, data, excludeBudgetId = null) => {
  const { category_id, amount_limit, start_date, end_date } = data;

  if (!category_id || !amount_limit || !start_date || !end_date) {
    const error = new Error(
      "Vui lòng nhập đầy đủ category_id, amount_limit, start_date, end_date",
    );
    error.statusCode = 400;
    throw error;
  }

  if (Number(amount_limit) <= 0) {
    const error = new Error("Hạn mức ngân sách phải lớn hơn 0");
    error.statusCode = 400;
    throw error;
  }

  if (
    isNaN(new Date(start_date).getTime()) ||
    isNaN(new Date(end_date).getTime())
  ) {
    const error = new Error("Ngày bắt đầu hoặc ngày kết thúc không hợp lệ");
    error.statusCode = 400;
    throw error;
  }

  if (new Date(start_date) > new Date(end_date)) {
    const error = new Error("Ngày bắt đầu không được lớn hơn ngày kết thúc");
    error.statusCode = 400;
    throw error;
  }

  const category = await Category.findByIdForUser(category_id, userId);

  if (!category) {
    const error = new Error("Danh mục không tồn tại");
    error.statusCode = 404;
    throw error;
  }

  if (category.type !== "expense") {
    const error = new Error("Chỉ có thể tạo ngân sách cho danh mục chi tiêu");
    error.statusCode = 400;
    throw error;
  }

  const overlapBudget = await Budget.findOverlap(
    userId,
    Number(category_id),
    start_date,
    end_date,
    excludeBudgetId,
  );

  if (overlapBudget) {
    const error = new Error(
      "Đã tồn tại ngân sách trùng khoảng thời gian cho danh mục này",
    );
    error.statusCode = 409;
    throw error;
  }
};

const buildProgressResult = (budget, spentAmount) => {
  const amountLimit = Number(budget.amount_limit);
  const usedPercentage =
    amountLimit > 0
      ? Number(((spentAmount / amountLimit) * 100).toFixed(2))
      : 0;
  const remainingAmount = Number((amountLimit - spentAmount).toFixed(2));

  let status = "safe";
  if (spentAmount > amountLimit) {
    status = "exceeded";
  } else if (spentAmount >= amountLimit * 0.8) {
    status = "warning";
  }

  return {
    ...budget,
    amount_limit: amountLimit,
    spent_amount: spentAmount,
    remaining_amount: remainingAmount,
    used_percentage: usedPercentage,
    status,
  };
};

const getAll = async (userId) => {
  return await Budget.findAllByUser(userId);
};

const getById = async (userId, budgetId) => {
  const budget = await Budget.findById(budgetId, userId);

  if (!budget) {
    const error = new Error("Không tìm thấy ngân sách");
    error.statusCode = 404;
    throw error;
  }

  return budget;
};

const create = async (userId, data) => {
  await validateBudgetData(userId, data);

  return await Budget.create(userId, {
    category_id: Number(data.category_id),
    amount_limit: Number(data.amount_limit),
    start_date: data.start_date,
    end_date: data.end_date,
  });
};

const update = async (userId, budgetId, data) => {
  const existingBudget = await Budget.findById(budgetId, userId);

  if (!existingBudget) {
    const error = new Error(
      "Ngân sách không tồn tại hoặc bạn không có quyền chỉnh sửa",
    );
    error.statusCode = 404;
    throw error;
  }

  await validateBudgetData(userId, data, budgetId);

  return await Budget.update(budgetId, userId, {
    category_id: Number(data.category_id),
    amount_limit: Number(data.amount_limit),
    start_date: data.start_date,
    end_date: data.end_date,
  });
};

const remove = async (userId, budgetId) => {
  const existingBudget = await Budget.findById(budgetId, userId);

  if (!existingBudget) {
    const error = new Error(
      "Ngân sách không tồn tại hoặc bạn không có quyền xóa",
    );
    error.statusCode = 404;
    throw error;
  }

  await Budget.remove(budgetId, userId);

  return {
    id: Number(budgetId),
  };
};

const getProgress = async (userId, budgetId) => {
  const budget = await Budget.findById(budgetId, userId);

  if (!budget) {
    const error = new Error("Không tìm thấy ngân sách");
    error.statusCode = 404;
    throw error;
  }

  const spentAmount = await Budget.getSpentAmount(
    userId,
    budget.category_id,
    budget.start_date,
    budget.end_date,
  );

  return buildProgressResult(budget, spentAmount);
};

const getWarnings = async (userId) => {
  const budgets = await Budget.findAllByUser(userId);

  const results = [];

  for (const budget of budgets) {
    const spentAmount = await Budget.getSpentAmount(
      userId,
      budget.category_id,
      budget.start_date,
      budget.end_date,
    );

    const progress = buildProgressResult(budget, spentAmount);

    if (progress.status === "warning" || progress.status === "exceeded") {
      results.push(progress);
    }
  }

  return results.sort((a, b) => b.used_percentage - a.used_percentage);
};

const getOverview = async (userId, query) => {
  const { from_date, to_date } = query;

  if (!from_date || !to_date) {
    const error = new Error("Vui lòng truyền from_date và to_date");
    error.statusCode = 400;
    throw error;
  }

  if (
    isNaN(new Date(from_date).getTime()) ||
    isNaN(new Date(to_date).getTime())
  ) {
    const error = new Error("from_date hoặc to_date không hợp lệ");
    error.statusCode = 400;
    throw error;
  }

  if (new Date(from_date) > new Date(to_date)) {
    const error = new Error("from_date không được lớn hơn to_date");
    error.statusCode = 400;
    throw error;
  }

  const budgets = await Budget.findByDateRange(userId, from_date, to_date);

  const items = [];

  let totalLimit = 0;
  let totalSpent = 0;
  let warningCount = 0;
  let exceededCount = 0;

  for (const budget of budgets) {
    const effectiveStartDate =
      new Date(budget.start_date) > new Date(from_date)
        ? budget.start_date
        : from_date;

    const effectiveEndDate =
      new Date(budget.end_date) < new Date(to_date)
        ? budget.end_date
        : to_date;

    const spentAmount = await Budget.getSpentAmountInRange(
      userId,
      budget.category_id,
      effectiveStartDate,
      effectiveEndDate,
    );

    const progress = buildProgressResult(budget, spentAmount);

    totalLimit += Number(progress.amount_limit || 0);
    totalSpent += Number(progress.spent_amount || 0);

    if (progress.status === "warning") warningCount += 1;
    if (progress.status === "exceeded") exceededCount += 1;

    items.push({
      ...progress,
      effective_start_date: effectiveStartDate,
      effective_end_date: effectiveEndDate,
    });
  }

  const remainingAmount = Number((totalLimit - totalSpent).toFixed(2));
  const usedPercentage =
    totalLimit > 0 ? Number(((totalSpent / totalLimit) * 100).toFixed(2)) : 0;

  let status = "safe";
  if (totalSpent > totalLimit && totalLimit > 0) {
    status = "exceeded";
  } else if (totalSpent >= totalLimit * 0.8 && totalLimit > 0) {
    status = "warning";
  }

  return {
    from_date,
    to_date,
    total_limit: Number(totalLimit.toFixed(2)),
    total_spent: Number(totalSpent.toFixed(2)),
    remaining_amount: remainingAmount,
    used_percentage: usedPercentage,
    status,
    warning_count: warningCount,
    exceeded_count: exceededCount,
    items: items.sort((a, b) => {
      const rank = {
        exceeded: 0,
        warning: 1,
        safe: 2,
      };

      return (rank[a.status] ?? 3) - (rank[b.status] ?? 3);
    }),
  };
};

module.exports = {
  getAll,
  getById,
  create,
  update,
  remove,
  getProgress,
  getWarnings,
  getOverview,
};
