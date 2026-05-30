const Report = require("../models/report.model");

const formatDate = (date) => {
  return date.toISOString().split("T")[0];
};

const getCurrentMonthRange = () => {
  const now = new Date();
  const firstDay = new Date(now.getFullYear(), now.getMonth(), 1);
  const lastDay = new Date(now.getFullYear(), now.getMonth() + 1, 0);

  return {
    fromDate: formatDate(firstDay),
    toDate: formatDate(lastDay),
  };
};

const validateDateRange = (fromDate, toDate) => {
  if (
    isNaN(new Date(fromDate).getTime()) ||
    isNaN(new Date(toDate).getTime())
  ) {
    const error = new Error("Khoảng thời gian không hợp lệ");
    error.statusCode = 400;
    throw error;
  }

  if (new Date(fromDate) > new Date(toDate)) {
    const error = new Error("from_date không được lớn hơn to_date");
    error.statusCode = 400;
    throw error;
  }
};

const getOverview = async (userId, query) => {
  const { fromDate, toDate } = (() => {
    if (query.from_date && query.to_date) {
      return {
        fromDate: query.from_date,
        toDate: query.to_date,
      };
    }
    return getCurrentMonthRange();
  })();

  validateDateRange(fromDate, toDate);

  const overview = await Report.getOverview(userId, fromDate, toDate);

  return {
    from_date: fromDate,
    to_date: toDate,
    ...overview,
  };
};

const getDailyReport = async (userId, query) => {
  const { fromDate, toDate } = (() => {
    if (query.from_date && query.to_date) {
      return {
        fromDate: query.from_date,
        toDate: query.to_date,
      };
    }
    return getCurrentMonthRange();
  })();

  validateDateRange(fromDate, toDate);

  const rows = await Report.getDailyReport(userId, fromDate, toDate);

  return {
    from_date: fromDate,
    to_date: toDate,
    items: rows.map((row) => ({
      date: row.date,
      type: row.type,
      total_amount: Number(row.total_amount || 0),
    })),
  };
};

const getWeeklyReport = async (userId, query) => {
  const { fromDate, toDate } = (() => {
    if (query.from_date && query.to_date) {
      return {
        fromDate: query.from_date,
        toDate: query.to_date,
      };
    }
    return getCurrentMonthRange();
  })();

  validateDateRange(fromDate, toDate);

  const rows = await Report.getWeeklyReport(userId, fromDate, toDate);

  return {
    from_date: fromDate,
    to_date: toDate,
    items: rows.map((row) => ({
      year: Number(row.year),
      week: Number(row.week),
      type: row.type,
      total_amount: Number(row.total_amount || 0),
    })),
  };
};

const getMonthlyReport = async (userId, query) => {
  const year = Number(query.year || new Date().getFullYear());

  if (!year || year < 2000 || year > 3000) {
    const error = new Error("Năm không hợp lệ");
    error.statusCode = 400;
    throw error;
  }

  const rows = await Report.getMonthlyReport(userId, year);

  return {
    year,
    items: rows.map((row) => ({
      month: Number(row.month),
      type: row.type,
      total_amount: Number(row.total_amount || 0),
    })),
  };
};

const getByCategoryReport = async (userId, query) => {
  const { fromDate, toDate } = (() => {
    if (query.from_date && query.to_date) {
      return {
        fromDate: query.from_date,
        toDate: query.to_date,
      };
    }
    return getCurrentMonthRange();
  })();

  const type = query.type || "expense";

  if (!["income", "expense"].includes(type)) {
    const error = new Error("type không hợp lệ");
    error.statusCode = 400;
    throw error;
  }

  validateDateRange(fromDate, toDate);

  const rows = await Report.getByCategoryReport(userId, fromDate, toDate, type);

  return {
    from_date: fromDate,
    to_date: toDate,
    type,
    items: rows.map((row) => ({
      category_id: row.category_id,
      category_name: row.category_name,
      category_icon: row.category_icon,
      category_color: row.category_color,
      total_amount: Number(row.total_amount || 0),
    })),
  };
};

const getCashFlowReport = async (userId, query) => {
  const { fromDate, toDate } = (() => {
    if (query.from_date && query.to_date) {
      return {
        fromDate: query.from_date,
        toDate: query.to_date,
      };
    }
    return getCurrentMonthRange();
  })();

  validateDateRange(fromDate, toDate);

  const rows = await Report.getCashFlowReport(userId, fromDate, toDate);

  return {
    from_date: fromDate,
    to_date: toDate,
    items: rows.map((row) => ({
      date: row.date,
      total_income: Number(row.total_income || 0),
      total_expense: Number(row.total_expense || 0),
      balance: Number(
        (
          Number(row.total_income || 0) - Number(row.total_expense || 0)
        ).toFixed(2),
      ),
    })),
  };
};

module.exports = {
  getOverview,
  getDailyReport,
  getWeeklyReport,
  getMonthlyReport,
  getByCategoryReport,
  getCashFlowReport,
};
