import re
import sys

def fix_file(path, price_key):
    with open(path, 'r') as f:
        content = f.read()
    
    # We want to find the exact broken piece at the end.
    broken_str = """                  Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Item Total:", style: TextStyle(fontWeight: FontWeight.bold)),
                          Text("\\$${_computeItemTotal().toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                    ),
                  ),

              ),
            ],
          );"""
          
    fixed_str = f"""                  Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Item Total:", style: TextStyle(fontWeight: FontWeight.bold)),
                          Text("\\${{_computeItemTotal().toStringAsFixed(2)}}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
              ElevatedButton(
                onPressed: () {{
                  if (productId == null) return;
                  widget.onSave({{
                    'productId': productId!,
                    'productName': productName ?? 'Unknown Product',
                    'productCode': productCode,
                    'productUnit': productUnit,
                    'quantity': quantity,
                    '{price_key}': price,
                    'discountPercent': discountPercent,
                    'discountAmount': discountAmount,
                    'taxPercent': taxPercent,
                    'taxAmount': taxAmount,
                    'itemTotal': _computeItemTotal(),
                  }});
                  Navigator.pop(context);
                }},
                child: const Text("Save"),
              ),
            ],
          );"""

    new_content = content.replace(broken_str, fixed_str)
    
    if new_content != content:
        with open(path, 'w') as f:
            f.write(new_content)
        print(f"Fixed {path}")
    else:
        print(f"Could not find broken string in {path}")

base_dir = "/home/evan/Desktop/Evan/Flutter Apps/deep_manage_app/lib/View/"
fix_file(base_dir + "Sale/AddSaleScreen.dart", "salePrice")
fix_file(base_dir + "Purchase/AddPurchaseScreen.dart", "purchasePrice")
fix_file(base_dir + "Sale/UpdateSaleScreen.dart", "salePrice")
fix_file(base_dir + "Purchase/UpdatePurchaseScreen.dart", "purchasePrice")
