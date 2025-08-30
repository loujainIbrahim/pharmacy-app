class SaleModel {
  List<Sales>? sales;
  Meta? meta;

  SaleModel({this.sales, this.meta});

  SaleModel.fromJson(Map<String, dynamic> json) {
    if (json['sales'] != null) {
      sales = <Sales>[];
      json['sales'].forEach((v) {
        sales!.add(new Sales.fromJson(v));
      });
    }
    meta = json['meta'] != null ? new Meta.fromJson(json['meta']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.sales != null) {
      data['sales'] = this.sales!.map((v) => v.toJson()).toList();
    }
    if (this.meta != null) {
      data['meta'] = this.meta!.toJson();
    }
    return data;
  }
}

class Sales {
  int? id;
  int? pharmacyId;
  String? customerName;
  String? saleDate;
  String? totalAmount;
  String? paymentMode;
  List<SaleItems>? saleItems;

  Sales(
      {this.id,
        this.pharmacyId,
        this.customerName,
        this.saleDate,
        this.totalAmount,
        this.paymentMode,
        this.saleItems});

  Sales.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    pharmacyId = json['pharmacy_id'];
    customerName = json['customer_name'];
    saleDate = json['sale_date'];
    totalAmount = json['total_amount'];
    paymentMode = json['payment_mode'];
    if (json['SaleItems'] != null) {
      saleItems = <SaleItems>[];
      json['SaleItems'].forEach((v) {
        saleItems!.add(new SaleItems.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['pharmacy_id'] = this.pharmacyId;
    data['customer_name'] = this.customerName;
    data['sale_date'] = this.saleDate;
    data['total_amount'] = this.totalAmount;
    data['payment_mode'] = this.paymentMode;
    if (this.saleItems != null) {
      data['SaleItems'] = this.saleItems!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class SaleItems {
  int? id;
  int? saleId;
  int? medicineId;
  int? quantity;
  String? unitPrice;
  String? costPrice;
  Medicine? medicine;

  SaleItems(
      {this.id,
        this.saleId,
        this.medicineId,
        this.quantity,
        this.unitPrice,
        this.costPrice,
        this.medicine});

  SaleItems.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    saleId = json['sale_id'];
    medicineId = json['medicine_id'];
    quantity = json['quantity'];
    unitPrice = json['unit_price'];
    costPrice = json['cost_price'];
    medicine = json['medicine'] != null
        ? new Medicine.fromJson(json['medicine'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['sale_id'] = this.saleId;
    data['medicine_id'] = this.medicineId;
    data['quantity'] = this.quantity;
    data['unit_price'] = this.unitPrice;
    data['cost_price'] = this.costPrice;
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