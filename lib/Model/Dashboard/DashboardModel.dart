class DashboardModel {
  final double todaySales;
  final int todaySalesCount;
  final double todayPurchases;
  final int todayPurchasesCount;
  final double todayExpenses;
  final double todayDeposits;
  final int totalProducts;
  final int totalCategories;
  final int totalBrands;
  final int setup;
  final int lowStockCount;
  final int outOfStockCount;
  final double totalSalesDue;
  final double totalPurchaseDue;
  final double todayProfit;
  final double monthlySales;
  final double monthlyProfit;
  final List<LowStockAlert> lowStockAlerts;
  final List<double> revenueTrend;
  final List<RecentTransaction> recentSales;
  final List<RecentTransaction> recentPurchases;
  final List<TopProductSummary> topProducts;

  DashboardModel({
    required this.todaySales,
    required this.todaySalesCount,
    required this.todayPurchases,
    required this.todayPurchasesCount,
    required this.todayExpenses,
    required this.todayDeposits,
    required this.totalProducts,
    this.totalCategories = 0,
    this.totalBrands = 0,
    this.setup = 0,
    required this.lowStockCount,
    required this.outOfStockCount,
    required this.totalSalesDue,
    required this.totalPurchaseDue,
    required this.todayProfit,
    required this.monthlySales,
    required this.monthlyProfit,
    required this.lowStockAlerts,
    required this.revenueTrend,
    required this.recentSales,
    required this.recentPurchases,
    required this.topProducts,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    var alertsJson = json['lowStockAlerts'] as List? ?? [];
    List<LowStockAlert> alerts = alertsJson.map((a) => LowStockAlert.fromJson(a)).toList();

    var trendJson = json['revenueTrend'] as List? ?? [];
    List<double> revenueTrend = trendJson.map<double>((v) => (v ?? 0.0).toDouble()).toList();

    var recentSalesJson = json['recentSales'] as List? ?? [];
    List<RecentTransaction> recentSales =
        recentSalesJson.map((t) => RecentTransaction.fromJson(t)).toList();

    var recentPurchasesJson = json['recentPurchases'] as List? ?? [];
    List<RecentTransaction> recentPurchases =
        recentPurchasesJson.map((t) => RecentTransaction.fromJson(t)).toList();

    var topProductsJson = json['topProducts'] as List? ?? [];
    List<TopProductSummary> topProducts =
        topProductsJson.map((t) => TopProductSummary.fromJson(t)).toList();

    return DashboardModel(
      todaySales: (json['todaySales'] ?? 0.0).toDouble(),
      todaySalesCount: (json['todaySalesCount'] ?? 0).toInt(),
      todayPurchases: (json['todayPurchases'] ?? 0.0).toDouble(),
      todayPurchasesCount: (json['todayPurchasesCount'] ?? 0).toInt(),
      todayExpenses: (json['todayExpenses'] ?? 0.0).toDouble(),
      todayDeposits: (json['todayDeposits'] ?? 0.0).toDouble(),
      totalProducts: (json['totalProducts'] ?? 0).toInt(),
      totalCategories: (json['totalCategories'] ?? 0).toInt(),
      totalBrands: (json['totalBrands'] ?? 0).toInt(),
      setup: (json['setup'] ?? 0).toInt(),
      lowStockCount: (json['lowStockCount'] ?? 0).toInt(),
      outOfStockCount: (json['outOfStockCount'] ?? 0).toInt(),
      totalSalesDue: (json['totalSalesDue'] ?? 0.0).toDouble(),
      totalPurchaseDue: (json['totalPurchaseDue'] ?? 0.0).toDouble(),
      todayProfit: (json['todayProfit'] ?? 0.0).toDouble(),
      monthlySales: (json['monthlySales'] ?? 0.0).toDouble(),
      monthlyProfit: (json['monthlyProfit'] ?? 0.0).toDouble(),
      lowStockAlerts: alerts,
      revenueTrend: revenueTrend,
      recentSales: recentSales,
      recentPurchases: recentPurchases,
      topProducts: topProducts,
    );
  }
}

class LowStockAlert {
  final String productId;
  final String productName;
  final String productCode;
  final double currentStock;
  final double minimumStockLevel;

  LowStockAlert({
    required this.productId,
    required this.productName,
    required this.productCode,
    required this.currentStock,
    required this.minimumStockLevel,
  });

  factory LowStockAlert.fromJson(Map<String, dynamic> json) {
    return LowStockAlert(
      productId: json['productId']?.toString() ?? '',
      productName: json['productName']?.toString() ?? '',
      productCode: json['productCode']?.toString() ?? '',
      currentStock: (json['currentStock'] ?? 0.0).toDouble(),
      minimumStockLevel: (json['minimumStockLevel'] ?? 0.0).toDouble(),
    );
  }
}

/// A single recent sale or purchase for the dashboard "Recent Activity" feed.
/// [partyName] is the customer (sales) or supplier (purchases) and may be empty.
/// [date] is the backend LocalDate serialized as an ISO string (e.g. "2026-08-26").
class RecentTransaction {
  final int id;
  final String reference;
  final String partyName;
  final String date;
  final double amount;

  RecentTransaction({
    required this.id,
    required this.reference,
    required this.partyName,
    required this.date,
    required this.amount,
  });

  factory RecentTransaction.fromJson(Map<String, dynamic> json) {
    return RecentTransaction(
      id: (json['id'] ?? 0).toInt(),
      reference: json['reference']?.toString() ?? '',
      partyName: json['partyName']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      amount: (json['amount'] ?? 0.0).toDouble(),
    );
  }
}

/// A best-selling product for the dashboard "Top Products" list.
class TopProductSummary {
  final int productId;
  final String productName;
  final double quantitySold;

  TopProductSummary({
    required this.productId,
    required this.productName,
    required this.quantitySold,
  });

  factory TopProductSummary.fromJson(Map<String, dynamic> json) {
    return TopProductSummary(
      productId: (json['productId'] ?? 0).toInt(),
      productName: json['productName']?.toString() ?? '',
      quantitySold: (json['quantitySold'] ?? 0.0).toDouble(),
    );
  }
}
