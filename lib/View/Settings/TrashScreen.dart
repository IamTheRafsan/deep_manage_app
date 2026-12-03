import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Component/CircularIndicator/CustomCircularIndicator.dart';
import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Component/SnackBar/SuccessSnackBar.dart';
import 'package:deep_manage_app/Component/SnackBar/WarningSnackBar.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../Service/AppSetup.dart';
import 'package:deep_manage_app/Styles/Color.dart';

// ── model ──────────────────────────────────────────────────────────────────

class TrashItem {
  final String id;
  final String displayName;
  final String? deletedByName;
  final String? deletedDate;
  final String? deletedTime;

  TrashItem({
    required this.id,
    required this.displayName,
    this.deletedByName,
    this.deletedDate,
    this.deletedTime,
  });

  factory TrashItem.fromJson(Map<String, dynamic> json) => TrashItem(
        id: json['id']?.toString() ?? '',
        displayName: json['displayName']?.toString() ?? '',
        deletedByName: json['deletedByName']?.toString(),
        deletedDate: json['deletedDate']?.toString(),
        deletedTime: json['deletedTime']?.toString(),
      );
}

// ── screen ─────────────────────────────────────────────────────────────────

class TrashScreen extends StatefulWidget {
  const TrashScreen({super.key});

  @override
  State<TrashScreen> createState() => _TrashScreenState();
}

class _TrashScreenState extends State<TrashScreen> {
  static const _entityTypes = [
    ('product', 'Products'),
    ('sale', 'Sales'),
    ('sale-return', 'Sale Returns'),
    ('purchase', 'Purchases'),
    ('purchase-return', 'Purchase Returns'),
    ('user', 'Users'),
    ('warehouse', 'Warehouses'),
    ('outlet', 'Outlets'),
    ('category', 'Categories'),
    ('brand', 'Brands'),
    ('payment-type', 'Payment Types'),
    ('expense', 'Expenses'),
  ];

  String _selected = 'product';
  bool _loading = false;
  List<TrashItem> _items = [];
  int _page = 0;
  bool _hasMore = true;
  final ScrollController _scroll = ScrollController();

  late final Dio _dio;

  @override
  void initState() {
    super.initState();
    _dio = AppSetup.createDio();
    _scroll.addListener(_onScroll);
    _load(reset: true);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200 &&
        !_loading &&
        _hasMore) {
      _load();
    }
  }

  Future<void> _load({bool reset = false}) async {
    if (_loading) return;
    if (reset) {
      setState(() {
        _items = [];
        _page = 0;
        _hasMore = true;
      });
    }
    setState(() => _loading = true);
    try {
      final resp = await _dio
          .get('/trash/$_selected', queryParameters: {'page': _page, 'size': 20});
      final data = resp.data;
      final meta = (data['page'] as Map<String, dynamic>?) ?? data;
      final content = (data['content'] as List<dynamic>? ?? [])
          .map((e) => TrashItem.fromJson(e as Map<String, dynamic>))
          .toList();
      setState(() {
        _items.addAll(content);
        _page++;
        _hasMore = !((meta['last'] as bool?) ?? content.isEmpty);
      });
    } catch (e) {
      if (mounted) {
        WarningSnackBar.show(context, message: 'Failed to load trash: $e');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _restore(TrashItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(AppLocalizations.of(context).restoreRecord),
        content: Text('${AppLocalizations.of(context).restore} "${item.displayName}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(AppLocalizations.of(context).cancel)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(AppLocalizations.of(context).restore)),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await _dio.put('/trash/$_selected/${item.id}/restore');
      if (mounted) {
        SuccessSnackBar.show(context, message: '"${item.displayName}" restored.');
        _load(reset: true);
      }
    } catch (e) {
      if (mounted) WarningSnackBar.show(context, message: 'Restore failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).trash,
      body: Column(
        children: [
          // entity-type selector
          Container(
            height: 52,
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: _entityTypes.map((t) {
                final selected = t.$1 == _selected;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      t.$2,
                      style: TextStyle(
                        color: selected ? Colors.white : Colors.black87,
                        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    selected: selected,
                    selectedColor: Theme.of(context).primaryColor,
                    backgroundColor: color.divider,
                    onSelected: (_) {
                      setState(() => _selected = t.$1);
                      _load(reset: true);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          // list
          Expanded(
            child: _items.isEmpty && !_loading
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.delete_sweep_outlined,
                            size: 64, color: color.textHint),
                        const SizedBox(height: 12),
                        Text(
                          AppLocalizations.of(context).noDeletedRecords,
                          style: TextStyle(
                            color: color.textMuted,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: _items.length + (_hasMore ? 1 : 0),
                    itemBuilder: (ctx, i) {
                      if (i == _items.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CustomCircularIndicator()),
                        );
                      }
                      final item = _items[i];
                      return Card(
                        elevation: 1.5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        margin: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 5),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 6),
                          leading: CircleAvatar(
                            backgroundColor: Colors.red.shade50,
                            child: Icon(
                              Icons.restore_from_trash_rounded,
                              color: Colors.red.shade700,
                              size: 22,
                            ),
                          ),
                          title: Text(
                            item.displayName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              'Deleted by ${item.deletedByName ?? "Admin"}'
                              '${item.deletedDate != null ? " • ${item.deletedDate}" : ""}',
                              style: TextStyle(
                                color: color.textMuted,
                                fontSize: 13,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          trailing: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).primaryColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            icon: const Icon(Icons.restore_rounded, size: 18),
                            label: Text(AppLocalizations.of(context).restore),
                            onPressed: () => _restore(item),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (_loading && _items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: CustomCircularIndicator(),
            ),
        ],
      ),
    );
  }
}
