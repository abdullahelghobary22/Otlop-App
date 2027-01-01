class AddressModel {
  const AddressModel({
    required this.firstName,
    required this.lastName,
    required this.street,
    required this.city,
    required this.country,
  });

  final String firstName;
  final String lastName;
  final String street;
  final String city;
  final String country;

  String get fullName => '$firstName $lastName'.trim();
  String get summary => [street, city, country]
      .where((part) => part.trim().isNotEmpty)
      .join(', ');
  bool get isComplete =>
      [firstName, lastName, street, city, country]
          .every((part) => part.trim().isNotEmpty);

  Map<String, dynamic> toJson() => {
    'firstName': firstName.trim(),
    'lastName': lastName.trim(),
    'street': street.trim(),
    'city': city.trim(),
    'country': country.trim(),
  };

  factory AddressModel.fromJson(dynamic json) {
    final map = json is Map ? json : const {};
    return AddressModel(
      firstName: map['firstName'] as String? ?? '',
      lastName: map['lastName'] as String? ?? '',
      street: map['street'] as String? ?? '',
      city: map['city'] as String? ?? '',
      country: map['country'] as String? ?? '',
    );
  }
}
