class DashboardModel {
  final double todaySales;
  final int todaySalesCount;
  final double todayPurchases;
  final int todayPurchasesCount;
  final double todayExpenses;
  final double todayDeposits;
  final int totalProducts;
  final int lowStockCount;
  final int outOfStockCount;
  final double totalSalesDue;
  final double totalPurchaseDue;
  final double todayProfit;
  final double monthlySales;
  final double monthlyProfit;
  final List<LowStockAlert> lowStockAlerts;

  DashboardModel({
    required this.todaySales,
    required this.todaySalesCount,
    required this.todayPurchases,
    required this.todayPurchasesCount,
    required this.todayExpenses,
    required this.todayDeposits,
    required this.totalProducts,
    required this.lowStockCount,
    required this.outOfStockCount,
    required this.totalSalesDue,
    required this.totalPurchaseDue,
    required this.todayProfit,
    required this.monthlySales,
    required this.monthlyProfit,
    required this.lowStockAlerts,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    var alertsJson = json['lowStockAlerts'] as List? ?? [];
    List<LowStockAlert> alerts = alertsJson.map((a) => LowStockAlert.fromJson(a)).toList();

    return DashboardModel(
      todaySales: (json['todaySales'] ?? 0.0).toDouble(),
      todaySalesCount: (json['todaySalesCount'] ?? 0).toInt(),
      todayPurchases: (json['todayPurchases'] ?? 0.0).toDouble(),
      todayPurchasesCount: (json['todayPurchasesCount'] ?? 0).toInt(),
      todayExpenses: (json['todayExpenses'] ?? 0.0).toDouble(),
      todayDeposits: (json['todayDeposits'] ?? 0.0).toDouble(),
      totalProducts: (json['totalProducts'] ?? 0).toInt(),
      lowStockCount: (json['lowStockCount'] ?? 0).toInt(),
      outOfStockCount: (json['outOfStockCount'] ?? 0).toInt(),
      totalSalesDue: (json['totalSalesDue'] ?? 0.0).toDouble(),
      totalPurchaseDue: (json['totalPurchaseDue'] ?? 0.0).toDouble(),
      todayProfit: (json['todayProfit'] ?? 0.0).toDouble(),
      monthlySales: (json['monthlySales'] ?? 0.0).toDouble(),
      monthlyProfit: (json['monthlyProfit'] ?? 0.0).toDouble(),
      lowStockAlerts: alerts,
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
