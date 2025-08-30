class LowStockMedicineModel {
  String? message;
  List<DataLow>? dataa;
  int? count;

  LowStockMedicineModel({this.message, this.dataa, this.count});

  LowStockMedicineModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    if (json['data'] != null) {
      dataa = <DataLow>[];
      json['data'].forEach((v) {
        dataa!.add(new DataLow.fromJson(v));
      });
    }
    count = json['count'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['message'] = this.message;
    if (this.dataa != null) {
      data['data'] = this.dataa!.map((v) => v.toJson()).toList();
    }
    data['count'] = this.count;
    return data;
  }
}

class DataLow {
  int? id;
  int? medicineId;
  String? locationType;
  int? quantity;
  String? costPrice;
  String? sellingPrice;
  String? expiryDate;
  String? lastUpdated;
  int? pharmacyId;
  int? warehouseId;
  Medicine? medicine;

  DataLow(
      {this.id,
        this.medicineId,
        this.locationType,
        this.quantity,
        this.costPrice,
        this.sellingPrice,
        this.expiryDate,
        this.lastUpdated,
        this.pharmacyId,
        this.warehouseId,
        this.medicine});

  DataLow.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    medicineId = json['medicine_id'];
    locationType = json['location_type'];
    quantity = json['quantity'];
    costPrice = json['cost_price'];
    sellingPrice = json['selling_price'];
    expiryDate = json['expiry_date'];
    lastUpdated = json['last_updated'];
    pharmacyId = json['pharmacy_id'];
    warehouseId = json['warehouse_id'];
    medicine = json['medicine'] != null
        ? new Medicine.fromJson(json['medicine'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['medicine_id'] = this.medicineId;
    data['location_type'] = this.locationType;
    data['quantity'] = this.quantity;
    data['cost_price'] = this.costPrice;
    data['selling_price'] = this.sellingPrice;
    data['expiry_date'] = this.expiryDate;
    data['last_updated'] = this.lastUpdated;
    data['pharmacy_id'] = this.pharmacyId;
    data['warehouse_id'] = this.warehouseId;
    if (this.medicine != null) {
      data['medicine'] = this.medicine!.toJson();
    }
    return data;
  }
}

class Medicine {
  int? id;
  String? name;
  String? titer;
  int? categoryId;
  int? companyId;
  String? unitPrice;
  int? supplierId;
  String? type;

  Medicine(
      {this.id,
        this.name,
        this.titer,
        this.categoryId,
        this.companyId,
        this.unitPrice,
        this.supplierId,
        this.type});

  Medicine.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    titer = json['titer'];
    categoryId = json['category_id'];
    companyId = json['company_id'];
    unitPrice = json['unit_price'];
    supplierId = json['supplier_id'];
    type = json['Type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['titer'] = this.titer;
    data['category_id'] = this.categoryId;
    data['company_id'] = this.companyId;
    data['unit_price'] = this.unitPrice;
    data['supplier_id'] = this.supplierId;
    data['Type'] = this.type;
    return data;
  }
}