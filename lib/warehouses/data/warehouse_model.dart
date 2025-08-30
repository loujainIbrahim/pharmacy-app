class WarehouseModel {
  int? id;
  String? name;
  String? address;
  int? ownerId;
  String? contactNumber;

  WarehouseModel(
      {this.id, this.name, this.address, this.ownerId, this.contactNumber});

  WarehouseModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    address = json['address'];
    ownerId = json['owner_id'];
    contactNumber = json['contact_number'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['address'] = this.address;
    data['owner_id'] = this.ownerId;
    data['contact_number'] = this.contactNumber;
    return data;
  }
}