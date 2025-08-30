class InventroyModel {
  String? message;
  List<Data>? data;
  Meta? meta;

  InventroyModel({this.message, this.data, this.meta});

  InventroyModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(new Data.fromJson(v));
      });
    }
    meta = json['meta'] != null ? new Meta.fromJson(json['meta']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    if (this.meta != null) {
      data['meta'] = this.meta!.toJson();
    }
    return data;
  }
}

class Data {
  int? id;
  int? medicineId;
  String? locationType;
  int? quantity;  // Changed from String to int
  String? costPrice;
  String? sellingPrice;
  String? expiryDate;
  String? lastUpdated;
  int? pharmacyId;
  Null? warehouseId;
  Medicine? medicine;

  Data(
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

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    medicineId = json['medicine_id'];
    locationType = json['location_type'];
    quantity = json['quantity'];  // Now accepts int directly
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

class Meta {
  int? total;
  int? page;
  int? limit;
  int? pages;

  Meta({this.total, this.page, this.limit, this.pages});

  Meta.fromJson(Map<String, dynamic> json) {
    total = json['total'];
    page = json['page'];
    limit = json['limit'];
    pages = json['pages'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['total'] = this.total;
    data['page'] = this.page;
    data['limit'] = this.limit;
    data['pages'] = this.pages;
    return data;
  }
}