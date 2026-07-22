import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/StockLedger/StockLedgerBloc.dart';
import '../../Bloc/StockLedger/StockLedgerEvent.dart';
import '../../Bloc/StockLedger/StockLedgerState.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Model/StockLedger/StockLedgerModel.dart';
import 'package:intl/intl.dart';

class StockLedgerScreen extends StatefulWidget {
  const StockLedgerScreen({super.key});

  @override
  State<StockLedgerScreen> createState() => _StockLedgerScreenState();
}

class _StockLedgerScreenState extends State<StockLedgerScreen> {
  final _fromDateController = TextEditingController();
  final _toDateController = TextEditingController();
  
  int _currentPage = 0;
  final int _pageSize = 20;

  @override
  void initState() {
    super.initState();
    _loadLedger();
  }

  @override
  void dispose() {
    _fromDateController.dispose();
    _toDateController.dispose();
    super.dispose();
  }

  void _loadLedger() {
    context.read<StockLedgerBloc>().add(LoadStockLedger(
      fromDate: _fromDateController.text.isNotEmpty ? _fromDateController.text : null,
      toDate: _toDateController.text.isNotEmpty ? _toDateController.text : null,
      page: _currentPage,
      size: _pageSize,
    ));
  }

  Future<void> _selectDate(BuildContext context, TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        controller.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).stockLedgerReport,
      body: Column(
        children: [
          _buildFilterSection(),
          Expanded(
            child: BlocBuilder<StockLedgerBloc, StockLedgerState>(
              builder: (context, state) {
                if (state is StockLedgerLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is StockLedgerLoaded) {
                  final entries = state.ledgerEntries;
                  if (entries.isEmpty) {
                    return Center(child: Text(AppLocalizations.of(context).noStockLedgerEntriesFound));
                  }
                  return _buildLedgerTable(entries, state.totalPages);
                } else if (state is StockLedgerError) {
                  return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
                }
                return Center(child: Text(AppLocalizations.of(context).enterFiltersToViewLedger));
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection() {
    return Card(
      margin: const EdgeInsets.all(16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Wrap(
          spacing: 16,
          runSpacing: 16,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            SizedBox(
              width: 200,
              child: TextFormField(
                controller: _fromDateController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).fromDate,
                  prefixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                readOnly: true,
                onTap: () => _selectDate(context, _fromDateController),
              ),
            ),
            SizedBox(
              width: 200,
              child: TextFormField(
                controller: _toDateController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).toDate,
                  prefixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                readOnly: true,
                onTap: () => _selectDate(context, _toDateController),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () {
                _currentPage = 0;
                _loadLedger();
              },
              icon: const Icon(Icons.search),
              label: Text(AppLocalizations.of(context).filter),
            ),
            OutlinedButton.icon(
              onPressed: () {
                _fromDateController.clear();
                _toDateController.clear();
                _currentPage = 0;
                _loadLedger();
              },
              icon: const Icon(Icons.clear),
              label: Text(AppLocalizations.of(context).clear),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLedgerTable(List<StockLedgerModel> entries, int totalPages) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SingleChildScrollView(
              child: DataTable(
                headingRowColor: MaterialStateProperty.all(Theme.of(context).primaryColor.withOpacity(0.1)),
                columns:  [
                  DataColumn(label: Text(AppLocalizations.of(context).date, style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text(AppLocalizations.of(context).reference, style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text(AppLocalizations.of(context).type, style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text(AppLocalizations.of(context).product, style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text(AppLocalizations.of(context).location, style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text(AppLocalizations.of(context).qtyIn, style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text(AppLocalizations.of(context).qtyOut, style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text(AppLocalizations.of(context).balance, style: TextStyle(fontWeight: FontWeight.bold))),
                ],
                rows: entries.map((e) => DataRow(
                  cells: [
                    DataCell(Text(e.transactionDate ?? '-')),
                    DataCell(Text(e.reference ?? '-')),
                    DataCell(Text(e.transactionType ?? '-')),
                    DataCell(Text(e.productName ?? '-')),
                    DataCell(Text(e.warehouseName ?? e.outletName ?? '-')),
                    DataCell(Text(e.quantityIn?.toStringAsFixed(2) ?? '0.00', style: const TextStyle(color: Colors.green))),
                    DataCell(Text(e.quantityOut?.toStringAsFixed(2) ?? '0.00', style: const TextStyle(color: Colors.red))),
                    DataCell(Text(e.balanceAfter?.toStringAsFixed(2) ?? '0.00', style: const TextStyle(fontWeight: FontWeight.bold))),
                  ],
                )).toList(),
              ),
            ),
          ),
        ),
        _buildPagination(totalPages),
      ],
    );
  }

  Widget _buildPagination(int totalPages) {
    if (totalPages <= 1) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: _currentPage > 0
                ? () {
                    setState(() => _currentPage--);
                    _loadLedger();
                  }
                : null,
          ),
          Text("Page ${_currentPage + 1} of $totalPages"),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: _currentPage < totalPages - 1
                ? () {
                    setState(() => _currentPage++);
                    _loadLedger();
                  }
                : null,
          ),
        ],
      ),
    );
  }
}
