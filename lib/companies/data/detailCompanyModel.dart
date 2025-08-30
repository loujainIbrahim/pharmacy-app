class CompanyResponse {
  final String message;
  final CompanyData data;

  CompanyResponse({
    required this.message,
    required this.data,
  });

  factory CompanyResponse.fromJson(Map<String, dynamic> json) {
    return CompanyResponse(
      message: json['message'],
      data: CompanyData.fromJson(json['data']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'data': data.toJson(),
    };
  }
}

class CompanyData {
  final int id;
  final String name;
  final String? contactPerson;
  final String phone;
  final String email;
  final String address;

  CompanyData({
    required this.id,
    required this.name,
    this.contactPerson,
    required this.phone,
    required this.email,
    required this.address,
  });

  factory CompanyData.fromJson(Map<String, dynamic> json) {
    return CompanyData(
      id: json['id'],
      name: json['name'],
      contactPerson: json['contact_person'],
      phone: json['phone'],
      email: json['email'],
      address: json['address'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'contact_person': contactPerson,
      'phone': phone,
      'email': email,
      'address': address,
    };
  }
}