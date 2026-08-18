class AddressModel {
  final String id;
  final String fullName;
  final String mobileNumber;
  final String email;
  final String addressLine1;
  final String addressLine2;
  final String city;
  final String state;
  final String pincode;
  final String country;
  final bool isDefault;

  const AddressModel({
    required this.id,
    required this.fullName,
    required this.mobileNumber,
    required this.email,
    required this.addressLine1,
    this.addressLine2 = '',
    required this.city,
    required this.state,
    required this.pincode,
    this.country = 'India',
    this.isDefault = false,
  });

  String get formattedAddress =>
      '$addressLine1${addressLine2.isNotEmpty ? ', $addressLine2' : ''}, $city, $state - $pincode, $country';

  factory AddressModel.fromMap(Map<String, dynamic> map) {
    return AddressModel(
      id: map['id'] as String,
      fullName: map['fullName'] as String,
      mobileNumber: map['mobileNumber'] as String,
      email: map['email'] as String,
      addressLine1: map['addressLine1'] as String,
      addressLine2: map['addressLine2'] as String? ?? '',
      city: map['city'] as String,
      state: map['state'] as String,
      pincode: map['pincode'] as String,
      country: map['country'] as String? ?? 'India',
      isDefault: map['isDefault'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullName': fullName,
      'mobileNumber': mobileNumber,
      'email': email,
      'addressLine1': addressLine1,
      'addressLine2': addressLine2,
      'city': city,
      'state': state,
      'pincode': pincode,
      'country': country,
      'isDefault': isDefault,
    };
  }
}
