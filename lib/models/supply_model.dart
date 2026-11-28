class SupplierModel {
  final int id;
  final String firstName;
  final String lastName;
  final String email;

  SupplierModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
  });

  
  String get fullName => '$firstName $lastName';

  factory SupplierModel.fromJson(Map<String, dynamic> json) {
    return SupplierModel(
      id: json['id'] ?? 0,
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
    );
  }
}