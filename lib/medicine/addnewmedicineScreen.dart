import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';

import '../core/network/dioHelper.dart';
import '../core/widgets/alert.dart';
import '../core/widgets/snake_bar_widget.dart';
import 'bloc/medicine_cubit.dart';

class AddInventoryScreen extends StatefulWidget {
  @override
  _AddInventoryScreenState createState() => _AddInventoryScreenState();
}

class _AddInventoryScreenState extends State<AddInventoryScreen> {
  final _formKey = GlobalKey<FormState>();
  late MedicineCubit _medicineCubit;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _showMedicineList = false;

  int? medicineId;
  String? medicineName;
  String locationType = "PHARMACY";
  int quantity = 0;
  int costPrice = 0;
  int sellingPrice = 0;
  DateTime? expiryDate;

  @override
  void initState() {
    super.initState();
    DioHelper.init();
    _medicineCubit = MedicineCubit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _medicineCubit.loadMedicines();
    });

    _searchController.addListener(() {
      _medicineCubit.searchMedicines(_searchController.text);
    });

    _searchFocusNode.addListener(() {
      setState(() {
        _showMedicineList = _searchFocusNode.hasFocus;
      });
      if (_searchFocusNode.hasFocus && _searchController.text.isEmpty) {
        _medicineCubit.searchMedicines('');
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => _medicineCubit,
      child: Scaffold(
        appBar: AppBar(
          iconTheme: const IconThemeData(color: Colors.white),
          title: Text("Add to Inventory"),
          backgroundColor: Colors.teal,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: BlocConsumer<MedicineCubit,MedicineState>(builder:  (context, state) {
              return Column(
                children: [
                  // Medicine Search Field
                  TextFormField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    decoration: InputDecoration(
                      labelText: "Search medicine",
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.search),
                    ),
                    validator: (value) {
                      if (medicineId == null) {
                        return "Please select a medicine";
                      }
                      return null;
                    },
                  ),

                  // Medicine List
                  if (_showMedicineList)
                    Container(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.4,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: _buildMedicineList(context, state),
                    ),

                  if (!_showMedicineList) ...[
                    if (medicineName != null) ...[
                      SizedBox(height: 16),
                      Text(
                        "Selected medicine:$medicineName",
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            SizedBox(height: 16),
                            TextFormField(
                              validator: (val) {
                                if (val == null || val.isEmpty) return "Enter quantity";
                                final num = int.tryParse(val);
                                if (num == null) return "يجب أن يكون رقمًا صحيحًا";
                                if (num <= 0) return "يجب أن يكون الرقم موجبًا";
                                return null;
                              },
                              decoration: InputDecoration(
                                labelText: "Quantity",
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                              onChanged: (val) =>
                              quantity = int.tryParse(val) ?? 0,
                              // validator: (val) => val == null || val.isEmpty
                              //     ? "أدخل الكمية"
                              //     : null,
                            ),
                            SizedBox(height: 16),
                            TextFormField(
                              decoration: InputDecoration(
                                labelText: "Cost price",
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                              onChanged: (val) =>
                              costPrice = int.tryParse(val) ?? 0,
                              validator: (val) {
                                if (val == null || val.isEmpty)
                                  return "Enter cost price";
                                if (int.tryParse(val) == null)
                                  return "يجب أن يكون رقمًا صحيحًا";
                                return null;
                              },
                            ),
                            SizedBox(height: 16),
                            TextFormField(
                              decoration: InputDecoration(
                                labelText: "Selling price",
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                              onChanged: (val) =>
                              sellingPrice = int.tryParse(val) ?? 0,
                              validator: (val) {
                                if (val == null || val.isEmpty)
                                  return "Enter selling price";
                                if (int.tryParse(val) == null)
                                  return "يجب أن يكون رقمًا صحيحًا";
                                return null;
                              },
                            ),
                            SizedBox(height: 16),
                            ListTile(
                              shape: RoundedRectangleBorder(
                                side: BorderSide(color: Colors.grey.shade400),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              title: Text(expiryDate == null
                                  ? "Select expiry date"
                                  : "Expiry date: ${expiryDate!.toLocal().toString().split(' ')[0]}"),
                              trailing: Icon(Icons.calendar_today,
                                  color: Colors.teal),
                              onTap: () async {
                                DateTime? picked = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(2023),
                                  lastDate: DateTime(2035),
                                );
                                if (picked != null) {
                                  setState(() {
                                    expiryDate = picked;
                                  });
                                }
                              },
                            ),
                            SizedBox(height: 30),
                            SizedBox(
                              height: 50,
                              child: ConditionalBuilder(
                                condition: state is! AddMedicineLoadingState,
                                fallback: (context) => Center(
                                  child: CircularProgressIndicator(),
                                ),
                                builder: (context) => ElevatedButton(
                                  onPressed: () {
                                    if (_formKey.currentState!.validate()) {
                                      if (medicineId == null) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                              content:
                                              Text("Please enter medicine")),
                                        );
                                        return;
                                      }
                                      if (expiryDate == null) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                              content: Text(
                                                  "Please select expiry date")),
                                        );
                                        return;
                                      }
                                      if (expiryDate == null) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text("Please select an expiry date")),
                                        );
                                        return;
                                      }

                                      final formattedDate = formatExpiryDate(expiryDate!);
                                      print("Formatted date: $formattedDate");
                                      final payload = {
                                        "medicine_id": medicineId,
                                        "location_type": locationType,
                                        "quantity": quantity,
                                        "cost_price": costPrice,
                                        "selling_price": sellingPrice,
                                        "expiry_date":
                                        "${expiryDate!.toLocal().toIso8601String().substring(0, 23)}Z",
                                      };

                                      print("✅ Sending this data:");
                                      print(payload);

                                      // Use the cubit instance from the context, don't create a new one
                                      MedicineCubit.get(context)
                                          .AddMedicine(
                                        medicineId!,
                                        locationType,
                                        quantity,
                                        costPrice,
                                        sellingPrice,
                                        formatExpiryDate(expiryDate!),
                                      );
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.teal,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    textStyle: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  child: Text("Save"),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              );
            }, listener: (context,state){
              if(state is AddMedicineSuccessState){
                ErrorSnackBar.show(context, "successfully add");

              }
              else if(state is AddMedicineErrorState){
                showAlertDialog(context, state.error);

              }
            })
          ),
        ),
      ),
    );
  }

  Widget _buildMedicineList(BuildContext context, MedicineState state) {
    if (state is MedicineLoadingState) {
      return Center(child: CircularProgressIndicator());
    } else if (state is MedicineErrorState) {
      return Center(child: Text('Error: ${state.error}'));
    } else if (state is MedicineSuccessState) {
      final medicines = state.medicines;
      if (medicines!.isEmpty) {
        return Center(child: Text('No medicines found'));
      }

      return ListView.builder(
        shrinkWrap: true,
        itemCount: medicines!.length,
        itemBuilder: (context, index) {
          final medicine = medicines[index];
          return ListTile(
            title: Text(medicine.name ?? ''),
            subtitle: Text('Type: ${medicine.type}'),
            onTap: () {
              setState(() {
                medicineId = medicine.id;
                medicineName = medicine.name;
                _searchController.text = medicine.name ?? '';
                _showMedicineList = false;
                _searchFocusNode.unfocus();
              });
            },
          );
        },
      );
    }
    return Center(child: Text('Search for medicines'));
  }
}
String formatExpiryDate(DateTime date) {
  // Ensure the date is in UTC and format with milliseconds
  return date.toUtc().toIso8601String();
}
