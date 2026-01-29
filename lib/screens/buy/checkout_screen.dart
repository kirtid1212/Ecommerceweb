import 'package:eco/constants/app_colors.dart';
import 'package:eco/models/address_models.dart';
import 'package:eco/models/cart_models.dart';
import 'package:eco/models/order_models.dart';
import 'package:eco/Services/address_api_service.dart';
import 'package:eco/Services/order_api_service.dart';
import 'package:eco/managers/cart_manager.dart';
import 'package:eco/screens/buy/orderplacedscreen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';

class CheckoutScreen extends StatefulWidget {
  final List<CartItem>? cartItems;
  final OrderItem? directItem;

  const CheckoutScreen({
    super.key,
    this.cartItems,
    this.directItem,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  List<AddressModel> addresses = [];
  AddressModel? selectedAddress;
  String selectedPaymentMethod = 'COD';
  bool isLoading = true;
  bool isPlacingOrder = false;

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    setState(() => isLoading = true);
    try {
      final data = await AddressApiService.getAddresses();
      setState(() {
        addresses = data;
        selectedAddress = data.where((a) => a.isDefault).firstOrNull ?? (data.isNotEmpty ? data.first : null);
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  double get subtotal {
    if (widget.directItem != null) {
      return widget.directItem!.price * widget.directItem!.qty;
    }
    return widget.cartItems?.fold(0.0, (sum, item) => sum! + (item.price * item.quantity)) ?? 0.0;
  }

  double get shipping => subtotal > 999 || subtotal == 0 ? 0 : 99;
  double get tax => subtotal * 0.18;
  double get total => subtotal + shipping + tax;

  Future<void> _placeOrder() async {
    if (selectedAddress == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a shipping address')),
      );
      return;
    }

    setState(() => isPlacingOrder = true);
    try {
      String? sessionId;
      String mode = widget.cartItems != null ? 'cart' : 'direct';

      if (widget.directItem != null) {
        sessionId = await OrderApiService.createBuyNowSession(
          productId: widget.directItem!.productId,
          variantId: widget.directItem!.variantId,
          qty: widget.directItem!.qty,
        );
      }

      await OrderApiService.placeOrder(
        mode: mode,
        addressId: selectedAddress!.id,
        paymentMethod: selectedPaymentMethod,
        sessionId: sessionId,
      );

      if (widget.cartItems != null) {
        CartManager().loadCart();
      }

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const OrderPlacedScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      setState(() => isPlacingOrder = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to place order: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Checkout', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w600)),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('Shipping Address'),
                  const SizedBox(height: 10),
                  _buildAddressSection(),
                  const SizedBox(height: 30),
                  _sectionTitle('Payment Method'),
                  const SizedBox(height: 10),
                  _buildPaymentSection(),
                  const SizedBox(height: 30),
                  _sectionTitle('Order Summary'),
                  const SizedBox(height: 10),
                  _buildOrderSummary(),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isPlacingOrder ? null : _placeOrder,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.buttonGold,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: isPlacingOrder
                          ? const CircularProgressIndicator(color: Colors.black)
                          : Text(
                              'PLACE ORDER',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                                color: Colors.black,
                                letterSpacing: 1.2,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.textDark,
      ),
    );
  }

  void _showAddAddressDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return _AddAddressDialog(
          onAddressAdded: (address) {
            _loadAddresses();
            setState(() {
              selectedAddress = address;
            });
          },
        );
      },
    );
  }

  Widget _buildAddressSection() {
    if (addresses.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            const Text('No addresses found'),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: () {
                _showAddAddressDialog();
              },
              icon: const Icon(Icons.add),
              label: const Text('Add New Address'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.buttonGold,
                foregroundColor: Colors.black,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        ...addresses.map((address) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selectedAddress?.id == address.id ? AppColors.primary : Colors.transparent,
              width: 2,
            ),
          ),
          child: RadioListTile<String>(
            value: address.id,
            groupValue: selectedAddress?.id,
            onChanged: (val) {
              setState(() {
                selectedAddress = addresses.firstWhere((a) => a.id == val);
              });
            },
            title: Text(address.fullName, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            subtitle: Text('${address.addressLine1}, ${address.city}', style: GoogleFonts.poppins(fontSize: 12)),
          ),
        )).toList(),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              _showAddAddressDialog();
            },
            icon: const Icon(Icons.add),
            label: const Text('Add New Address'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.buttonGold,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          RadioListTile<String>(
            value: 'COD',
            groupValue: selectedPaymentMethod,
            onChanged: (val) => setState(() => selectedPaymentMethod = val!),
            title: const Text('Cash on Delivery (COD)'),
            secondary: const Icon(Icons.money),
          ),
          RadioListTile<String>(
            value: 'Stripe',
            groupValue: selectedPaymentMethod,
            onChanged: (val) => setState(() => selectedPaymentMethod = val!),
            title: const Text('Credit/Debit Card (Stripe)'),
            secondary: const Icon(Icons.credit_card),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummary() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _summaryRow('Subtotal', subtotal),
          const SizedBox(height: 10),
          _summaryRow('Shipping', shipping),
          const SizedBox(height: 10),
          _summaryRow('Tax', tax),
          const Divider(height: 30),
          _summaryRow('Total', total, isTotal: true),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, double amount, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
        Text(
          '₹${amount.toStringAsFixed(2)}',
          style: GoogleFonts.poppins(
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w600,
            color: isTotal ? AppColors.primary : AppColors.textDark,
          ),
        ),
      ],
    );
  }
}

class _AddAddressDialog extends StatefulWidget {
  final Function(AddressModel) onAddressAdded;

  const _AddAddressDialog({required this.onAddressAdded});

  @override
  State<_AddAddressDialog> createState() => _AddAddressDialogState();
}

class _AddAddressDialogState extends State<_AddAddressDialog> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressLine1Controller = TextEditingController();
  final TextEditingController addressLine2Controller = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController pincodeController = TextEditingController();
  final TextEditingController countryController = TextEditingController();

  String? liveLocation;
  bool isLoadingLocation = false;
  bool isSubmitting = false;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressLine1Controller.dispose();
    addressLine2Controller.dispose();
    cityController.dispose();
    stateController.dispose();
    pincodeController.dispose();
    countryController.dispose();
    super.dispose();
  }

  Future<void> _getLocationSimulation() async {
    setState(() => isLoadingLocation = true);
    try {
      await Future.delayed(const Duration(seconds: 2));
      setState(() {
        liveLocation = "GPS: 28.6139° N, 77.2090° E (Delhi)";
        isLoadingLocation = false;
      });
    } catch (e) {
      setState(() => isLoadingLocation = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error getting location: $e')),
        );
      }
    }
  }

  Future<void> _submitAddress() async {
    if (nameController.text.isEmpty ||
        phoneController.text.isEmpty ||
        addressLine1Controller.text.isEmpty ||
        cityController.text.isEmpty ||
        stateController.text.isEmpty ||
        pincodeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    setState(() => isSubmitting = true);
    try {
      final newAddress = AddressModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        fullName: nameController.text,
        phone: phoneController.text,
        addressLine1: addressLine1Controller.text,
        addressLine2: addressLine2Controller.text.isNotEmpty ? addressLine2Controller.text : null,
        city: cityController.text,
        state: stateController.text,
        pincode: pincodeController.text,
        country: countryController.text.isNotEmpty ? countryController.text : 'India',
        isDefault: false,
      );

      await AddressApiService.createAddress(newAddress);

      setState(() => isSubmitting = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Address added successfully!')),
        );
        Navigator.pop(context);
        widget.onAddressAdded(newAddress);
      }
    } catch (e) {
      setState(() => isSubmitting = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.buttonGold,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Add New Address',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.close, color: Colors.black),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLocationSection(),
                    const SizedBox(height: 20),
                    _buildTextField('Full Name', nameController, Icons.person),
                    const SizedBox(height: 12),
                    _buildTextField('Phone Number', phoneController, Icons.phone, inputType: TextInputType.phone),
                    const SizedBox(height: 12),
                    _buildTextField('Address Line 1', addressLine1Controller, Icons.location_on),
                    const SizedBox(height: 12),
                    _buildTextField('Address Line 2 (Optional)', addressLine2Controller, Icons.location_on, isOptional: true),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField('City', cityController, Icons.location_city),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTextField('State', stateController, Icons.map),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField('Pincode', pincodeController, Icons.confirmation_number),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTextField('Country', countryController, Icons.public),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isSubmitting ? null : _submitAddress,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.buttonGold,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: isSubmitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(
                                'SET ADDRESS',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: Colors.black,
                                  letterSpacing: 1,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Current Location',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  liveLocation ?? 'No location detected',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: liveLocation != null ? Colors.green : Colors.grey,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              if (isLoadingLocation)
                const SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                GestureDetector(
                  onTap: _getLocationSimulation,
                  child: Icon(
                    Icons.my_location,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Tap the location icon to get your current location',
          style: GoogleFonts.poppins(
            fontSize: 10,
            color: Colors.grey,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon, {
    TextInputType inputType = TextInputType.text,
    bool isOptional = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isOptional ? '$label (Optional)' : label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: inputType,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: AppColors.primary, size: 18),
            hintText: 'Enter $label',
            hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppColors.primary, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          ),
          style: GoogleFonts.poppins(fontSize: 12),
        ),
      ],
    );
  }
}