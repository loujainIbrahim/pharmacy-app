// filter_dialog.dart
import 'package:flutter/material.dart';
import 'package:phar_app/inventory/data/inventroy_model.dart';

class FilterDialog extends StatefulWidget {
  final Map<String, dynamic> currentFilters;

  const FilterDialog({Key? key, required this.currentFilters}) : super(key: key);

  @override
  _FilterDialogState createState() => _FilterDialogState();
}

class _FilterDialogState extends State<FilterDialog> {
  final _quantityController = TextEditingController();
  final _costPriceController = TextEditingController();
  final _sellingPriceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Pre-fill controllers with current filter values

    if (widget.currentFilters.containsKey('quantity')) {
      _quantityController.text = widget.currentFilters['quantity'].toString();
    }
    if (widget.currentFilters.containsKey('cost_price')) {
      _costPriceController.text = widget.currentFilters['cost_price'].toString();
    }
    if (widget.currentFilters.containsKey('selling_price')) {
      _sellingPriceController.text = widget.currentFilters['selling_price'].toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Filter Inventory'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            SizedBox(height: 12),
            TextField(
              controller: _quantityController,
              decoration: InputDecoration(
                labelText: 'Quantity',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 12),
            TextField(
              controller: _costPriceController,
              decoration: InputDecoration(
                labelText: 'Cost Price',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
            ),
            SizedBox(height: 12),
            TextField(
              controller: _sellingPriceController,
              decoration: InputDecoration(
                labelText: 'Selling Price',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(); // Close dialog
          },
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Map<String, dynamic> filters = {};


            if (_quantityController.text.isNotEmpty) {
              filters['quantity'] = int.parse(_quantityController.text);
            }
            if (_costPriceController.text.isNotEmpty) {
              filters['cost_price'] = double.parse(_costPriceController.text);
            }
            if (_sellingPriceController.text.isNotEmpty) {
              filters['selling_price'] = double.parse(_sellingPriceController.text);
            }

            Navigator.of(context).pop(filters);
          },
          child: Text('Apply Filters'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _costPriceController.dispose();
    _sellingPriceController.dispose();
    super.dispose();
  }
}