class CompanyModel {
  String? message;
  List<Data>? data;
  Meta? meta;

  CompanyModel({this.message, this.data, this.meta});

  factory CompanyModel.fromJson(Map<String, dynamic> json) {
    return CompanyModel(
      message: json['message'],
      data: json['data'] != null
          ? (json['data'] as List).map((v) => Data.fromJson(v)).toList()
          : null,
      meta: json['meta'] != null ? Meta.fromJson(json['meta']) : null,
    );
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
    String? contactPerson; // Changed from Null to String?
    String? phone;
    String? email;
    String? address;

    Data({
      this.id,
      this.name,
      this.contactPerson,
      this.phone,
      this.email,
      this.address,
    });

    Data.fromJson(Map<String, dynamic> json) {
      id = json['id'];
      name = json['name'];
      contactPerson = json['contact_person']; // Can be null or String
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