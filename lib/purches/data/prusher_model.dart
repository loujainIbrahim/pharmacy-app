class PrusherModel {
  List<Orders>? orders;
  Meta? meta;

  PrusherModel({this.orders, this.meta});

  PrusherModel.fromJson(Map<String, dynamic> json) {
    if (json['orders'] != null) {
      orders = <Orders>[];
      json['orders'].forEach((v) {
        orders!.add(new Orders.fromJson(v));
      });
    }
    meta = json['meta'] != null ? new Meta.fromJson(json['meta']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.orders != null) {
      data['orders'] = this.orders!.map((v) => v.toJson()).toList();
    }
    if (this.meta != null) {
      data['meta'] = this.meta!.toJson();
    }
    return data;
  }
}

class Orders {
  int? id;
  int? supplierId;
  int? pharmacyId;
  String? orderDate;
  String? deliveryDate;
  String? status;
  List<PurchaseOrderItems>? purchaseOrderItems;
  String? invoice;

  Orders(
      {this.id,
        this.supplierId,
        this.pharmacyId,
        this.orderDate,
        this.deliveryDate,
        this.status,
        this.purchaseOrderItems,
        this.invoice});

  Orders.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    supplierId = json['supplier_id'];
    pharmacyId = json['pharmacy_id'];
    orderDate = json['order_date'];
    deliveryDate = json['delivery_date'];
    status = json['status'];
    if (json['PurchaseOrderItems'] != null) {
      purchaseOrderItems = <PurchaseOrderItems>[];
      json['PurchaseOrderItems'].forEach((v) {
        purchaseOrderItems!.add(new PurchaseOrderItems.fromJson(v));
      });
    }
    invoice = json['Invoice'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['supplier_id'] = this.supplierId;
    data['pharmacy_id'] = this.pharmacyId;
    data['order_date'] = this.orderDate;
    data['delivery_date'] = this.deliveryDate;
    data['status'] = this.status;
    if (this.purchaseOrderItems != null) {
      data['PurchaseOrderItems'] =
          this.purchaseOrderItems!.map((v) => v.toJson()).toList();
    }
    data['Invoice'] = this.invoice;
    return data;
  }
}

class PurchaseOrderItems {
  int? id;
  int? orderId;
  int? medicineId;
  int? quantity;
  String? unitPrice;

  PurchaseOrderItems(
      {this.id, this.orderId, this.medicineId, this.quantity, this.unitPrice});

  PurchaseOrderItems.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    orderId = json['order_id'];
    medicineId = json['medicine_id'];
    quantity = json['quantity'];
    unitPrice = json['unit_price'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['order_id'] = this.orderId;
    data['medicine_id'] = this.medicineId;
    data['quantity'] = this.quantity;
    data['unit_price'] = this.unitPrice;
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