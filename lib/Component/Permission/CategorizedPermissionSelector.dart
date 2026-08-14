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
      String category = 'Other';

      if (perm.contains('_REPORT')) {
        category = 'Reports';
      } else {
        String clean =
            perm.replaceAll(RegExp(r'^(VIEW_|CREATE_|UPDATE_|DELETE_)'), '');
        category = clean
            .split('_')
            .map((w) => w.isEmpty
                ? ''
                : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
            .join(' ');
      }

      _groupedPermissions.putIfAbsent(category, () => []).add(perm);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                          category,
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
                            perm,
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
