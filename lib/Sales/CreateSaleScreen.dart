import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';

import '../core/widgets/alert.dart';
import '../core/widgets/snake_bar_widget.dart';
import 'bloc/sales_cubit.dart';

class CreateSalesScreen extends StatefulWidget {
  @override
  _CreateSalesScreenState createState() => _CreateSalesScreenState();
}

class _CreateSalesScreenState extends State<CreateSalesScreen> {
  final TextEditingController customerNameController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String selectedPaymentMode = '';
  List<Map<String, dynamic>> items = [];

  @override
  void dispose() {
    customerNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SalesCubit()..loadMedicines(),
      child: Scaffold(
        appBar: AppBar(
          title: Text('Create Sales'),
          backgroundColor: Colors.teal,
        ),
        body: BlocConsumer<SalesCubit, SalesState>(
          listener: (context, state) {
            if (state is CreateSalesSuccessState) {
              ErrorSnackBar.show(context, "Successfully Added");
              _resetForm();
            } else if (state is CreateSalesErrorState) {
              showAlertDialog(context, state.error);
            }
          },
          builder: (context, state) {
            if (state is MedicineLoadingState) {
              return Center(child: CircularProgressIndicator());
            }

            if (state is MedicineErrorState) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Error loading medicines: ${state.error}'),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.read<SalesCubit>().loadMedicines(),
                      child: Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            return _buildForm(context, state);
          },
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context, SalesState state) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Customer Name', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            TextFormField(
              controller: customerNameController,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Enter customer name',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter customer name';
                }
                return null;
              },
            ),
            SizedBox(height: 16),
            Text('Payment Mode', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: selectedPaymentMode.isNotEmpty ? selectedPaymentMode : null,
              decoration: InputDecoration(border: OutlineInputBorder()),
              items: ['CASH', 'CREDIT'].map((mode) {
                return DropdownMenuItem(value: mode, child: Text(mode));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedPaymentMode = value!;
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select payment mode';
                }
                return null;
              },
              hint: Text('Select payment mode'),
            ),
            SizedBox(height: 24),
            Text(
              'Items',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),

            _buildItemsList(context, state),

            SizedBox(height: 16),
            Center(
              child: OutlinedButton.icon(
                icon: Icon(Icons.add),
                label: Text('Add Item'),
                onPressed: () {
                  setState(() {
                    items.add({
                      "medicine_id": null,
                      "quantity": '',
                      "unit_price": '',
                      "cost_price": '',
                    });
                  });
                },
              ),
            ),
            SizedBox(height: 24),
            _buildSubmitButton(context, state),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsList(BuildContext context, SalesState state) {
    if (items.isEmpty) {
      return Container(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Text(
            'No items added',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (context, index) {
        return _buildItemCard(context, state, index);
      },
    );
  }

  Widget _buildItemCard(BuildContext context, SalesState state, int index) {
    final currentItem = items[index];

    return Card(
      margin: EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            DropdownButtonFormField<int>(
              value: currentItem['medicine_id'],
              decoration: InputDecoration(
                labelText: 'Select Medicine',
                border: OutlineInputBorder(),
              ),
              items: (state is MedicineSuccessState)
                  ? state.medicines!.map((medicine) {
                return DropdownMenuItem<int>(
                  value: medicine!.id!,
                  child: Text(medicine!.medicine!.name ?? 'Unknown'),
                );
              }).toList()
                  : [],
              onChanged: (value) {
                setState(() {
                  items[index]['medicine_id'] = value;
                });
              },
              validator: (value) {
                if (value == null) {
                  return 'Please select a medicine';
                }
                return null;
              },
            ),
            SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    decoration: InputDecoration(
                      labelText: 'Quantity',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      items[index]['quantity'] = value;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter quantity';
                      }
                      if (int.tryParse(value) == null) {
                        return 'Please enter a valid number';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    decoration: InputDecoration(
                      labelText: 'Unit Price',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    onChanged: (value) {
                      items[index]['unit_price'] = value;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter unit price';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Please enter a valid number';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            TextFormField(
              decoration: InputDecoration(
                labelText: 'Cost Price',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              onChanged: (value) {
                items[index]['cost_price'] = value;
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter cost price';
                }
                if (double.tryParse(value) == null) {
                  return 'Please enter a valid number';
                }
                return null;
              },
            ),
            SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () {
                  setState(() {
                    items.removeAt(index);
                  });
                },
                icon: Icon(Icons.delete, color: Colors.red),
                label: Text(
                  'Remove',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton(BuildContext context, SalesState state) {
    return ConditionalBuilder(
      condition: state is! CreateSalesLoadingState,
      builder: (context) => SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () => _submitForm(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal,
            padding: EdgeInsets.symmetric(vertical: 16),
          ),
          child: Text('Submit', style: TextStyle(fontSize: 16)),
        ),
      ),
      fallback: (context) => Center(child: CircularProgressIndicator()),
    );
  }

  void _submitForm(BuildContext context) {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fix the errors in the form')),
      );
      return;
    }

    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please add at least one item')),
      );
      return;
    }

    // Validate all items have medicine selected
    for (var item in items) {
      if (item['medicine_id'] == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Please select medicine for all items')),
        );
        return;
      }
    }

    context.read<SalesCubit>().submitSalesData(
      customerNameController.text,
      selectedPaymentMode,
      items,
    );
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    customerNameController.clear();
    setState(() {
      selectedPaymentMode = '';
      items.clear();
    });
  }
}