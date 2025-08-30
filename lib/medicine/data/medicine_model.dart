class MedicineModel {
  String? message;
  List<Data>? data;
  Meta? meta;

  MedicineModel({this.message, this.data, this.meta});

  MedicineModel.fromJson(Map<String, dynamic> json) {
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
  String? name;
  String? titer;
  int? categoryId;
  int? companyId;
  String? unitPrice;
  int? supplierId;
  String? type;
  Category? category;
  Company? company;
  Supplier? supplier;

  Data(
      {this.id,
        this.name,
        this.titer,
        this.categoryId,
        this.companyId,
        this.unitPrice,
        this.supplierId,
        this.type,
        this.category,
        this.company,
        this.supplier});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    titer = json['titer'];
    categoryId = json['category_id'];
    companyId = json['company_id'];
    unitPrice = json['unit_price'];
    supplierId = json['supplier_id'];
    type = json['Type'];
    category = json['category'] != null
        ? new Category.fromJson(json['category'])
        : null;
    company =
    json['company'] != null ? new Company.fromJson(json['company']) : null;
    supplier = json['supplier'] != null
        ? new Supplier.fromJson(json['supplier'])
        : null;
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
    if (this.category != null) {
      data['category'] = this.category!.toJson();
    }
    if (this.company != null) {
      data['company'] = this.company!.toJson();
    }
    if (this.supplier != null) {
      data['supplier'] = this.supplier!.toJson();
    }
    return data;
  }
}

class Category {
  int? id;
  String? name;
  String? description;

  Category({this.id, this.name, this.description});

  Category.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    description = json['description'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['description'] = this.description;
    return data;
  }
}

class Company {
  int? id;
  String? name;
  String? contactPerson;
  String? phone;
  String? email;
  String? address;

  Company(
      {this.id,
        this.name,
        this.contactPerson,
        this.phone,
        this.email,
        this.address});

  Company.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    contactPerson = json['contact_person'];
    phone = json['phone'];
    email = json['email'];
    address = json['address'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['contact_person'] = this.contactPerson;
    data['phone'] = this.phone;
    data['email'] = this.email;
    data['address'] = this.address;
    return data;
  }
}

class Supplier {
  int? id;
  String? name;
  String? email;
  String? passwordHash;
  String? role;
  String? contactPerson;
  String? phone;
  String? address;
  int? warehouseId;

  Supplier(
      {this.id,
        this.name,
        this.email,
        this.passwordHash,
        this.role,
        this.contactPerson,
        this.phone,
        this.address,
        this.warehouseId});

  Supplier.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    email = json['email'];
    passwordHash = json['password_hash'];
    role = json['role'];
    contactPerson = json['contact_person'];
    phone = json['phone'];
    address = json['address'];
    warehouseId = json['warehouseId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['email'] = this.email;
    data['password_hash'] = this.passwordHash;
    data['role'] = this.role;
    data['contact_person'] = this.contactPerson;
    data['phone'] = this.phone;
    data['address'] = this.address;
    data['warehouseId'] = this.warehouseId;
    return data;
  }
}

class Meta {
  int? total;
  int? page;
  int? limit;

  Meta({this.total, this.page, this.limit});

  Meta.fromJson(Map<String, dynamic> json) {
    total = json['total'];
    page = json['page'];
    limit = json['limit'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['total'] = this.total;
    data['page'] = this.page;
    data['limit'] = this.limit;
    return data;
  }
}