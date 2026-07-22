import re
import sys

def update_file(path, is_purchase=False, is_update=False):
    with open(path, 'r') as f:
        content = f.read()

    # Imports
    imports = """import '../../Bloc/TaxRate/TaxRateBloc.dart';
import '../../Bloc/TaxRate/TaxRateEvent.dart';
import '../../Bloc/TaxRate/TaxRateState.dart';
"""
    if "TaxRateBloc" not in content:
        content = re.sub(r'(import .*;\n)+', lambda m: m.group(0) + imports, content, count=1)

    # Cart discount controllers in state
    cart_controllers = """  final TextEditingController _cartDiscountPercentController = TextEditingController();
  final TextEditingController _cartDiscountAmountController = TextEditingController();

"""
    if "_cartDiscountPercentController" not in content:
        content = re.sub(r'(final TextEditingController _referenceController = TextEditingController\(\);)',
                         r'\1\n' + cart_controllers, content)

    # Dispose controllers
    dispose_controllers = """    _cartDiscountPercentController.dispose();
    _cartDiscountAmountController.dispose();
"""
    if "_cartDiscountPercentController.dispose()" not in content:
        content = re.sub(r'(_referenceController\.dispose\(\);)',
                         r'\1\n' + dispose_controllers, content)

    # Load TaxRates in initState
    if "LoadTaxRates" not in content:
        content = re.sub(r'(context\.read<PaymentTypeBloc>\(\)\.add\(LoadPaymentTypes\(\)\);)',
                         r'\1\n    context.read<TaxRateBloc>().add(LoadTaxRates());', content)

    # Pre-fill cart discount on Update Screen
    if is_update:
        if is_purchase:
            prefill = """
    _cartDiscountPercentController.text = widget.purchase.totalDiscountPercent?.toString() ?? '';
    _cartDiscountAmountController.text = widget.purchase.totalDiscountAmount?.toString() ?? '';
"""
            content = re.sub(r'(_referenceController\.text = widget\.purchase\.reference;)',
                             r'\1' + prefill, content)
        else:
            prefill = """
    _cartDiscountPercentController.text = widget.sale.totalDiscountPercent?.toString() ?? '';
    _cartDiscountAmountController.text = widget.sale.totalDiscountAmount?.toString() ?? '';
"""
            content = re.sub(r'(_referenceController\.text = widget\.sale\.reference;)',
                             r'\1' + prefill, content)

    # Calculate Total Amount
    price_key = "purchasePrice" if is_purchase else "salePrice"
    
    calc_total = """  double _calculateTotalAmount() {
    double itemsTotal = %sItems.fold(0.0, (sum, item) {
      return sum + (double.tryParse(item['itemTotal']?.toString() ?? '0') ?? 0.0);
    });
    
    double cartDiscountPercent = double.tryParse(_cartDiscountPercentController.text) ?? 0.0;
    double cartDiscountAmount = double.tryParse(_cartDiscountAmountController.text) ?? 0.0;
    
    double discount = 0.0;
    if (cartDiscountPercent > 0) {
      discount = (itemsTotal * cartDiscountPercent / 100 * 100).roundToDouble() / 100;
    } else if (cartDiscountAmount > 0) {
      discount = cartDiscountAmount;
    }
    
    if (discount > itemsTotal) {
      discount = itemsTotal;
    }
    
    return itemsTotal - discount;
  }
""" % ("purchase" if is_purchase else "sale")
    
    if "double cartDiscountPercent =" not in content:
        content = re.sub(r'  double _calculateTotalAmount\(\) \{[\s\S]*?\}\n', calc_total, content)

    # Item card updates
    item_card_repl = r"""    final quantity = item['quantity'] ?? 0.0;
    final price = item['\1'] ?? 0.0;
    final discountPercent = item['discountPercent'] ?? 0.0;
    final discountAmount = item['discountAmount'] ?? 0.0;
    final taxPercent = item['taxPercent'] ?? 0.0;
    final taxAmount = item['taxAmount'] ?? 0.0;
    final total = (item['itemTotal'] ?? (quantity * price)).toDouble();"""
    content = re.sub(r"    final quantity = item\['quantity'\] \?\? 0\.0;\n    final price = item\['(purchasePrice|salePrice)'\] \?\? 0\.0;\n    final total = (.*?);\n", item_card_repl + "\n", content)

    wrap_repl = r"""            Wrap(
              spacing: 16,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Quantity: $quantity $unit',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                Text(
                  'Price: \$${price.toStringAsFixed(2)}',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                if (discountPercent > 0 || discountAmount > 0)
                  Text(
                    'Disc: ${discountPercent > 0 ? '$discountPercent%' : '\$$discountAmount'}',
                    style: TextStyle(color: Colors.orange.shade700),
                  ),
                if (taxPercent > 0 || taxAmount > 0)
                  Text(
                    'Tax: ${taxPercent > 0 ? '$taxPercent%' : '\$$taxAmount'}',
                    style: TextStyle(color: Colors.red.shade700),
                  ),
                Text(
                  'Total: \$${total.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),"""
    content = re.sub(r"            Wrap\([\s\S]*?\]\,\n            \),", wrap_repl, content)

    # Cart Discount Fields and Totals UI
    totals_ui = r"""
                // Cart Discount UI
                if (%sItems.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextInputField(
                          controller: _cartDiscountPercentController,
                          label: 'Cart Discount %',
                          keyboardType: TextInputType.number,
                          onChanged: (v) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextInputField(
                          controller: _cartDiscountAmountController,
                          label: 'Cart Discount \$',
                          keyboardType: TextInputType.number,
                          onChanged: (v) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Card(
                    color: Colors.green.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Total Items:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green.shade800)),
                          Text(%sItems.length.toString(), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.green.shade800)),
                        ],
                      ),
                    ),
                  ),
                  Card(
                    color: Colors.orange.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Sub Total:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange.shade800)),
                          Text("\$${(%sItems.fold(0.0, (sum, item) => sum + (double.tryParse(item['itemTotal']?.toString() ?? '0') ?? 0.0))).toStringAsFixed(2)}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.orange.shade800)),
                        ],
                      ),
                    ),
                  ),
                  Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Total Amount:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade800)),
                          Text("\$${_calculateTotalAmount().toStringAsFixed(2)}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blue.shade800)),
                        ],
                      ),
                    ),
                  ),
                ],
""" % ("purchase" if is_purchase else "sale", "purchase" if is_purchase else "sale", "purchase" if is_purchase else "sale")
    
    if "Cart Discount UI" not in content:
        content = re.sub(r'                // Display total[\s\S]*?const SizedBox\(height: 30\),', totals_ui + '                const SizedBox(height: 30),', content)

    # Update submit method
    submit_additions = """      totalDiscountPercent: double.tryParse(_cartDiscountPercentController.text),
      totalDiscountAmount: double.tryParse(_cartDiscountAmountController.text),
      totalAmount: _calculateTotalAmount(),
"""
    if "totalDiscountPercent:" not in content:
        content = re.sub(r'(      (saleItems|purchaseItems): (saleItems|purchaseItems),)', r'\1\n' + submit_additions, content)

    # Product Dialog State
    dialog_state = r"""  double quantity = 1;
  double price = 0;
  double discountPercent = 0;
  double discountAmount = 0;
  double taxPercent = 0;
  double taxAmount = 0;
  String? selectedTaxRateId;

  double _round2(double v) => (v * 100).roundToDouble() / 100;

  double _computeItemTotal() {
    final subtotal = price * quantity;
    double discount = discountPercent > 0
        ? _round2(subtotal * discountPercent / 100)
        : (discountAmount > 0 ? discountAmount : 0);
    if (discount > subtotal) discount = subtotal;
    final afterDiscount = subtotal - discount;
    final tax = taxPercent > 0
        ? _round2(afterDiscount * taxPercent / 100)
        : (taxAmount > 0 ? taxAmount : 0);
    return afterDiscount + tax;
  }
"""
    if "double discountPercent = 0;" not in content:
        content = re.sub(r'  double quantity = 1;\n  double price = 0;', dialog_state, content)

    dialog_init = r"""      quantity = (widget.existingItem!['quantity'] as num).toDouble();
      price = (widget.existingItem!['%s'] as num).toDouble();
      discountPercent = (widget.existingItem!['discountPercent'] as num?)?.toDouble() ?? 0.0;
      discountAmount = (widget.existingItem!['discountAmount'] as num?)?.toDouble() ?? 0.0;
      taxPercent = (widget.existingItem!['taxPercent'] as num?)?.toDouble() ?? 0.0;
      taxAmount = (widget.existingItem!['taxAmount'] as num?)?.toDouble() ?? 0.0;
""" % price_key
    if "discountPercent = (widget.existingItem!" not in content:
        content = re.sub(r"      quantity = \(widget\.existingItem!\['quantity'\] as num\)\.toDouble\(\);\n      price = \(widget\.existingItem!\['(purchasePrice|salePrice)'\] as num\)\.toDouble\(\);\n", dialog_init, content)

    dialog_ui = r"""                  TextInputField(
                    label: "Price *",
                    keyboardType: TextInputType.number,
                    hintText: price.toString(),
                    onChanged: (v) {
                      final parsed = double.tryParse(v) ?? 0.0;
                      if (parsed >= 0) {
                        setState(() => price = parsed);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  TextInputField(
                    label: "Discount %",
                    keyboardType: TextInputType.number,
                    hintText: discountPercent.toString(),
                    onChanged: (v) {
                      final parsed = double.tryParse(v) ?? 0.0;
                      setState(() => discountPercent = parsed >= 0 ? parsed : 0.0);
                    },
                  ),
                  const SizedBox(height: 16),
                  TextInputField(
                    label: "Discount Amount",
                    keyboardType: TextInputType.number,
                    hintText: discountAmount.toString(),
                    onChanged: (v) {
                      final parsed = double.tryParse(v) ?? 0.0;
                      setState(() => discountAmount = parsed >= 0 ? parsed : 0.0);
                    },
                  ),
                  const SizedBox(height: 16),
                  BlocBuilder<TaxRateBloc, TaxRateState>(
                    builder: (context, state) {
                      if (state is TaxRateLoaded) {
                        return DropDownInputField<String>(
                          label: "Tax Rate",
                          value: selectedTaxRateId,
                          items: [
                            const DropdownMenuItem<String>(value: "", child: Text("None / Manual")),
                            ...state.taxRates.where((t) => !t.deleted).map((t) => DropdownMenuItem<String>(
                              value: t.id,
                              child: Text("${t.name} (${t.rate}%)"),
                            )).toList()
                          ],
                          onChanged: (v) {
                            setState(() {
                              selectedTaxRateId = v == "" ? null : v;
                              if (selectedTaxRateId != null) {
                                final selected = state.taxRates.firstWhere((t) => t.id == v);
                                taxPercent = selected.rate;
                              } else {
                                taxPercent = 0.0;
                              }
                            });
                          },
                        );
                      } else if (state is TaxRateLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                  const SizedBox(height: 16),
                  TextInputField(
                    label: "Tax % (manual)",
                    keyboardType: TextInputType.number,
                    hintText: taxPercent.toString(),
                    onChanged: (v) {
                      final parsed = double.tryParse(v) ?? 0.0;
                      setState(() {
                        taxPercent = parsed >= 0 ? parsed : 0.0;
                        selectedTaxRateId = null; // Clear dropdown selection
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  TextInputField(
                    label: "Tax Amount",
                    keyboardType: TextInputType.number,
                    hintText: taxAmount.toString(),
                    onChanged: (v) {
                      final parsed = double.tryParse(v) ?? 0.0;
                      setState(() => taxAmount = parsed >= 0 ? parsed : 0.0);
                    },
                  ),
                  const SizedBox(height: 16),
                  Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Item Total:", style: TextStyle(fontWeight: FontWeight.bold)),
                          Text("\$${_computeItemTotal().toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                    ),
                  ),
"""
    if "label: \"Discount %\"" not in content:
        content = re.sub(r'                  TextInputField\([\s\S]*?label: "Price \*"[\s\S]*?\},[\s\S]*?\),', dialog_ui, content)

    dialog_save = r"""                  widget.onSave({
                    'productId': productId!,
                    'productName': productName ?? 'Unknown Product',
                    'productCode': productCode,
                    'productUnit': productUnit,
                    'quantity': quantity,
                    '%s': price,
                    'discountPercent': discountPercent,
                    'discountAmount': discountAmount,
                    'taxPercent': taxPercent,
                    'taxAmount': taxAmount,
                    'itemTotal': _computeItemTotal(),
                  });""" % price_key
    if "discountPercent: discountPercent" not in content:
        content = re.sub(r"                  widget\.onSave\(\{[\s\S]*?'itemTotal'.*?\n                  \}\);", dialog_save, content)

    with open(path, 'w') as f:
        f.write(content)
        
    print(f"Updated {path}")

# Run for all four screens
base_dir = "/home/evan/Desktop/Evan/Flutter Apps/deep_manage_app/lib/View/"
update_file(base_dir + "Sale/AddSaleScreen.dart", is_purchase=False, is_update=False)
update_file(base_dir + "Purchase/AddPurchaseScreen.dart", is_purchase=True, is_update=False)
update_file(base_dir + "Sale/UpdateSaleScreen.dart", is_purchase=False, is_update=True)
update_file(base_dir + "Purchase/UpdatePurchaseScreen.dart", is_purchase=True, is_update=True)

