import 'package:eco/constants/app_colors.dart';
import 'package:eco/models/address_models.dart';
import 'package:eco/Services/address_api_service.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AddAddressScreen extends StatefulWidget {
  final AddressModel? editAddress;

  const AddAddressScreen({super.key, this.editAddress});

  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController fullName;
  late TextEditingController phone;
  late TextEditingController address1;
  late TextEditingController address2;
  late TextEditingController city;
  late TextEditingController state;
  late TextEditingController pincode;
  late TextEditingController country;

  bool isDefault = false;

  @override
  void initState() {
    super.initState();
    final a = widget.editAddress;

    fullName = TextEditingController(text: a?.fullName);
    phone = TextEditingController(text: a?.phone);
    address1 = TextEditingController(text: a?.addressLine1);
    address2 = TextEditingController(text: a?.addressLine2);
    city = TextEditingController(text: a?.city);
    state = TextEditingController(text: a?.state);
    pincode = TextEditingController(text: a?.pincode);
    country = TextEditingController(text: a?.country);
    isDefault = a?.isDefault ?? false;
  }

  void save() async {
    if (!_formKey.currentState!.validate()) return;

    final addressData = AddressModel(
      id: widget.editAddress?.id ?? '',
      fullName: fullName.text,
      phone: phone.text,
      addressLine1: address1.text,
      addressLine2: address2.text,
      city: city.text,
      state: state.text,
      pincode: pincode.text,
      country: country.text,
      isDefault: isDefault,
    );

    try {
      if (widget.editAddress != null) {
        await AddressApiService.updateAddress(widget.editAddress!.id, addressData);
      } else {
        await AddressApiService.createAddress(addressData);
      }
      
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.editAddress != null
                  ? 'Address updated successfully'
                  : 'Address added successfully',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save address: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.editAddress != null ? 'Edit Address' : 'Add Address'),
        backgroundColor: AppColors.secondary,
        elevation: 0,
      ),
      body: Center(
        child: Container(
          width: MediaQuery.of(context).size.width > 700 ? 600 : double.infinity,
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: _boxDecoration(),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                _field(fullName, 'Full Name'),
                _field(phone, 'Phone'),
                _field(address1, 'Address Line 1'),
                _field(address2, 'Address Line 2'),
                _field(city, 'City'),
                _field(state, 'State'),
                _field(pincode, 'Pincode'),
                _field(country, 'Country'),
                SwitchListTile(
                  value: isDefault,
                  onChanged: (v) => setState(() => isDefault = v),
                  title: const Text('Set as default address'),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonGold,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    widget.editAddress != null
                        ? 'UPDATE ADDRESS'
                        : 'SAVE ADDRESS',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        validator: (v) => v!.isEmpty ? 'Required' : null,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: AppColors.cream,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  BoxDecoration _boxDecoration() {
    return BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.08),
          blurRadius: 14,
          spreadRadius: 3,
        ),
      ],
    );
  }
}