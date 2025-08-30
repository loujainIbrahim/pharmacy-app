
class SupplierOrderModel {
  int? id;
  int? supplierId;
  int? pharmacyId;
  String? orderDate;
  String? deliveryDate;
  String? status;
  List<PurchaseOrderItems>? purchaseOrderItems;
  Pharmacy? pharmacy;

  SupplierOrderModel(
      {this.id,
        this.supplierId,
        this.pharmacyId,
        this.orderDate,
        this.deliveryDate,
        this.status,
        this.purchaseOrderItems,
        this.pharmacy});

  SupplierOrderModel.fromJson(Map<String, dynamic> json) {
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
    pharmacy = json['pharmacy'] != null
        ? new Pharmacy.fromJson(json['pharmacy'])
        : null;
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
    if (this.pharmacy != null) {
      data['pharmacy'] = this.pharmacy!.toJson();
    }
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

class Pharmacy {
  int? id;
  String? name;
  String? address;
  String? contactNumber;
  int? ownerId;

  Pharmacy(
      {this.id, this.name, this.address, this.contactNumber, this.ownerId});

  Pharmacy.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    address = json['address'];
    contactNumber = json['contact_number'];
    ownerId = json['owner_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['address'] = this.address;
    data['contact_number'] = this.contactNumber;
    data['owner_id'] = this.ownerId;
    return data;
  }
}