import 'package:eco/models/address_models.dart';

class AddressDummyData {
  static List<AddressModel> addresses = [
    AddressModel(
      id: '1',
      fullName: 'Rahul Sharma',
      phone: '9876543210',
      addressLine1: '221B Baker Street',
      addressLine2: 'Near Park',
      city: 'Mumbai',
      state: 'Maharashtra',
      pincode: '400001',
      country: 'India',
      isDefault: true,
    ),
  ];
}