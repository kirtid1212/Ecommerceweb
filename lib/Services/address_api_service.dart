import '../models/address_models.dart';
import '../core/api_constants.dart';
import 'base_api_service.dart';

class AddressApiService {
  static Future<List<AddressModel>> getAddresses() async {
    final response = await BaseApiService.get(ApiConstants.addresses);
    final List data = response['data'] ?? [];
    return data.map((e) => AddressModel.fromJson(e)).toList();
  }

  static Future<AddressModel> createAddress(AddressModel address) async {
    final response = await BaseApiService.post(ApiConstants.addresses, address.toJson());
    return AddressModel.fromJson(response['data']);
  }

  static Future<AddressModel> updateAddress(String id, AddressModel address) async {
    final response = await BaseApiService.patch('${ApiConstants.addresses}/$id', address.toJson());
    return AddressModel.fromJson(response['data']);
  }

  static Future<void> deleteAddress(String addressId) async {
    await BaseApiService.delete('${ApiConstants.addresses}/$addressId');
  }

  static Future<void> setDefaultAddress(String addressId) async {
    await BaseApiService.patch('${ApiConstants.addresses}/$addressId/default', null);
  }

  static Future<AddressModel?> getDefaultAddress() async {
    final addresses = await getAddresses();
    final defaultAddresses = addresses.where((address) => address.isDefault);
    return defaultAddresses.isNotEmpty ? defaultAddresses.first : null;
  }
}
