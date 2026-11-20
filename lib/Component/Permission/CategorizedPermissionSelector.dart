import 'package:flutter/material.dart';
import '../../Styles/AppText.dart';
import '../../Styles/Color.dart';

class CategorizedPermissionSelector extends StatefulWidget {
  final List<String> allPermissions;
  final List<String> selectedPermissions;
  final Function(List<String>) onChanged;

  const CategorizedPermissionSelector({
    super.key,
    required this.allPermissions,
    required this.selectedPermissions,
    required this.onChanged,
  });

  // ── Public Label maps & Helpers ──────────────────────────────────────────

  static const Map<String, String> resourceLabelEn = {
    'USER': 'User',
    'ROLE': 'Role',
    'PRODUCT': 'Product',
    'BRAND': 'Brand',
    'CATEGORY': 'Product Category',
    'PURCHASE': 'Purchase',
    'SALE': 'Sale',
    'STOCK': 'Stock',
    'WEIGHT_LESS': 'Weight Loss',
    'WEIGHT_WASTAGE': 'Weight Wastage',
    'WAREHOUSE': 'Warehouse',
    'OUTLET': 'Branch',
    'EXPENSE': 'Expense',
    'EXPENSE_CATEGORY': 'Expense Category',
    'DEPOSIT': 'Deposit',
    'DEPOSIT_CATEGORY': 'Deposit Category',
    'PAYMENT_TYPE': 'Payment Method',
    'PURCHASE_REPORT': 'Purchase Report',
    'SALE_REPORT': 'Sale Report',
    'CUSTOMER_SALE_REPORT': 'Customer Sale Report',
    'EXPENSE_REPORT': 'Expense Report',
    'SUPPLIER_REPORT': 'Supplier Report',
    'STOCK_REPORT': 'Stock Report',
    'PROFIT_LOSS_REPORT': 'Profit & Loss Report',
    'DASHBOARD': 'Dashboard',
    'AUDIT_LOG': 'Audit Log',
  };

  static const Map<String, String> resourceLabelBn = {
    'USER': 'ব্যবহারকারী',
    'ROLE': 'ভূমিকা',
    'PRODUCT': 'পণ্য',
    'BRAND': 'ব্র্যান্ড',
    'CATEGORY': 'পণ্যের ক্যাটাগরি',
    'PURCHASE': 'কেনাকাটা',
    'SALE': 'বিক্রয়',
    'STOCK': 'স্টক',
    'WEIGHT_LESS': 'ওজন ঘাটতি',
    'WEIGHT_WASTAGE': 'ওজনের অপচয়',
    'WAREHOUSE': 'গুদাম',
    'OUTLET': 'শাখা',
    'EXPENSE': 'খরচ',
    'EXPENSE_CATEGORY': 'খরচের ক্যাটাগরি',
    'DEPOSIT': 'জমা',
    'DEPOSIT_CATEGORY': 'জমার ক্যাটাগরি',
    'PAYMENT_TYPE': 'পেমেন্ট পদ্ধতি',
    'PURCHASE_REPORT': 'ক্রয় রিপোর্ট',
    'SALE_REPORT': 'বিক্রয় রিপোর্ট',
    'CUSTOMER_SALE_REPORT': 'গ্রাহক বিক্রয় রিপোর্ট',
    'EXPENSE_REPORT': 'খরচের রিপোর্ট',
    'SUPPLIER_REPORT': 'সরবরাহকারী রিপোর্ট',
    'STOCK_REPORT': 'স্টক রিপোর্ট',
    'PROFIT_LOSS_REPORT': 'লাভ-লোকসান রিপোর্ট',
    'DASHBOARD': 'ড্যাশবোর্ড',
    'AUDIT_LOG': 'অডিট লগ',
  };

  static const Map<String, String> actionLabelEn = {
    'VIEW': 'View',
    'CREATE': 'Create',
    'UPDATE': 'Update',
    'DELETE': 'Delete',
  };

  static const Map<String, String> actionLabelBn = {
    'VIEW': 'দেখুন',
    'CREATE': 'তৈরি করুন',
    'UPDATE': 'আপডেট করুন',
    'DELETE': 'মুছুন',
  };

  static const Map<String, String> categoryLabelBn = {
    'Reports': 'রিপোর্ট',
    'User': 'ব্যবহারকারী',
    'Role': 'ভূমিকা',
    'Product': 'পণ্য',
    'Brand': 'ব্র্যান্ড',
    'Product Category': 'পণ্যের ক্যাটাগরি',
    'Purchase': 'কেনাকাটা',
    'Sale': 'বিক্রয়',
    'Stock': 'স্টক',
    'Weight Loss': 'ওজন ঘাটতি',
    'Weight Wastage': 'ওজনের অপচয়',
    'Warehouse': 'গুদাম',
    'Branch': 'শাখা',
    'Expense': 'খরচ',
    'Expense Category': 'খরচের ক্যাটাগরি',
    'Deposit': 'জমা',
    'Deposit Category': 'জমার ক্যাটাগরি',
    'Payment Method': 'পেমেন্ট পদ্ধতি',
    'Dashboard': 'ড্যাশবোর্ড',
    'Audit Log': 'অডিট লগ',
    'Other': 'অন্যান্য',
  };

  /// Returns a clean human-readable label for any permission enum.
  static String labelFor(String perm, bool isBn) {
    final actionMap = isBn ? actionLabelBn : actionLabelEn;
    final resourceMap = isBn ? resourceLabelBn : resourceLabelEn;
    String? action;
    String resource = perm;
    for (final a in ['VIEW', 'CREATE', 'UPDATE', 'DELETE']) {
      if (perm.startsWith('${a}_')) {
        action = actionMap[a];
        resource = perm.substring(a.length + 1);
        break;
      }
    }
    final resourceLabel = resourceMap[resource] ??
        resource
            .split('_')
            .map((w) =>
                w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
            .join(' ');
    if (action == null) return resourceLabel;
    return isBn ? '$resourceLabel $action' : '$action $resourceLabel';
  }

  /// Groups permissions logically into consistent category names.
  static String categoryFor(String perm) {
    if (perm.contains('_REPORT')) return 'Reports';
    if (perm == 'VIEW_DASHBOARD') return 'Dashboard';
    if (perm == 'VIEW_AUDIT_LOG') return 'Audit Log';
    for (final a in ['VIEW_', 'CREATE_', 'UPDATE_', 'DELETE_']) {
      if (perm.startsWith(a)) {
        final resource = perm.substring(a.length);
        return resourceLabelEn[resource] ??
            resource
                .split('_')
                .map((w) => w.isEmpty
                    ? ''
                    : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
                .join(' ');
      }
    }
    return 'Other';
  }

  /// Translates category name to Bengali if requested.
  static String categoryLabel(String key, bool isBn) =>
      isBn ? (categoryLabelBn[key] ?? key) : key;

  @override
  State<CategorizedPermissionSelector> createState() =>
      _CategorizedPermissionSelectorState();
}

class _CategorizedPermissionSelectorState
    extends State<CategorizedPermissionSelector> {
  late Map<String, List<String>> _groupedPermissions;
  final Set<String> _expandedCategories = {};

  @override
  void initState() {
    super.initState();
    _groupPermissions();
    _expandedCategories.addAll(_groupedPermissions.keys);
  }

  @override
  void didUpdateWidget(covariant CategorizedPermissionSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.allPermissions != widget.allPermissions) {
      _groupPermissions();
    }
  }

  void _groupPermissions() {
    _groupedPermissions = {};
    for (final perm in widget.allPermissions) {
      final category = CategorizedPermissionSelector.categoryFor(perm);
      _groupedPermissions.putIfAbsent(category, () => []).add(perm);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBn = Localizations.localeOf(context).languageCode == 'bn';

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _groupedPermissions.keys.length,
      itemBuilder: (context, index) {
        final category = _groupedPermissions.keys.elementAt(index);
        final perms = _groupedPermissions[category]!;
        final selectedCount = perms
            .where((p) => widget.selectedPermissions.contains(p))
            .length;
        final isAllCategorySelected = selectedCount == perms.length;
        final isSomeCategorySelected =
            selectedCount > 0 && !isAllCategorySelected;
        final isExpanded = _expandedCategories.contains(category);

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: color.cardBackgroundColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selectedCount > 0
                  ? color.primaryColor
                  : color.borderColor,
              width: selectedCount > 0 ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              // Category Header
              InkWell(
                onTap: () {
                  setState(() {
                    if (isExpanded) {
                      _expandedCategories.remove(category);
                    } else {
                      _expandedCategories.add(category);
                    }
                  });
                },
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                  child: Row(
                    children: [
                      // Category Checkbox
                      Checkbox(
                        value: isAllCategorySelected
                            ? true
                            : (isSomeCategorySelected ? null : false),
                        tristate: true,
                        activeColor: color.primaryColor,
                        onChanged: (val) {
                          final updated = List<String>.from(widget.selectedPermissions);
                          if (isAllCategorySelected) {
                            updated.removeWhere((p) => perms.contains(p));
                          } else {
                            for (final p in perms) {
                              if (!updated.contains(p)) updated.add(p);
                            }
                          }
                          widget.onChanged(updated);
                        },
                      ),
                      Icon(
                        Icons.folder_special_outlined,
                        size: 20,
                        color: color.primaryColor,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          CategorizedPermissionSelector.categoryLabel(category, isBn),
                          style: AppText.SubHeadingText().copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: color.primaryColor,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: selectedCount > 0
                              ? color.primaryColor.withOpacity(0.15)
                              : Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "$selectedCount / ${perms.length}",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: selectedCount > 0
                                ? color.primaryColor
                                : color.textSecondaryColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        isExpanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: color.primaryColor,
                      ),
                    ],
                  ),
                ),
              ),

              // Permission Checkboxes
              if (isExpanded) ...[
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: perms.map((perm) {
                      final isSelected =
                          widget.selectedPermissions.contains(perm);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? color.primaryColor.withOpacity(0.08)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected
                                ? color.primaryColor.withOpacity(0.4)
                                : color.borderColor,
                          ),
                        ),
                        child: CheckboxListTile(
                          dense: true,
                          title: Text(
                            CategorizedPermissionSelector.labelFor(perm, isBn),
                            style: AppText.BodyText().copyWith(
                              fontSize: 13,
                              color: color.textPrimaryColor,
                            ),
                          ),
                          value: isSelected,
                          activeColor: color.primaryColor,
                          onChanged: (val) {
                            final updated =
                                List<String>.from(widget.selectedPermissions);
                            if (val == true) {
                              if (!updated.contains(perm)) updated.add(perm);
                            } else {
                              updated.remove(perm);
                            }
                            widget.onChanged(updated);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
