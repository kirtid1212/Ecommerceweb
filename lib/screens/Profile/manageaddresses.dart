import 'package:eco/constants/app_colors.dart';
import 'package:eco/models/address_models.dart';
import 'package:eco/screens/Profile/add_address.dart';
import 'package:eco/Services/address_api_service.dart';
import 'package:eco/widgets/safe_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ManageAddressesScreen extends StatefulWidget {
  const ManageAddressesScreen({super.key});

  @override
  State<ManageAddressesScreen> createState() => _ManageAddressesScreenState();
}

class _ManageAddressesScreenState extends State<ManageAddressesScreen> {
  List<AddressModel> addresses = [];
  bool isLoading = true;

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
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load addresses: $e')),
      );
    }
  }

  void setDefault(String id) async {
    try {
      await AddressApiService.setDefaultAddress(id);
      _loadAddresses();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to set default address: $e')),
      );
    }
  }

  void deleteAddress(String id) async {
    try {
      await AddressApiService.deleteAddress(id);
      _loadAddresses();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete address: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Manage Addresses',
          style: GoogleFonts.playfairDisplay(
            color: AppColors.textDark,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.secondary,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
      ),
      body: Stack(
        children: [
          /// BACKGROUND LAYER WITH IMAGES
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFD4B5A0),
                  const Color(0xFFE5C9B3),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                /// Decorative floral image - top right
                Positioned(
                  top: -40,
                  right: -50,
                  child: Opacity(
                    opacity: 0.2,
                    child: ClipOval(
                      child: SafeImage(
                        url: 'https://images.unsplash.com/photo-1518895949257-7621c3c786d7?w=500',
                        width: 350,
                        height: 350,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),

                /// Decorative floral image - bottom left
                Positioned(
                  bottom: -60,
                  left: -80,
                  child: Opacity(
                    opacity: 0.15,
                    child: ClipOval(
                      child: SafeImage(
                        url: 'https://res.cloudinary.com/duxyyzeyj/image/upload/v1769578471/1000_F_479297497_QXkdHe1TWnMXSNBd0iorZVqTMadxBt5y_khfyxy.jpg',
                        width: 380,
                        height: 380,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),

                /// Decorative leaf pattern - right middle
                Positioned(
                  top: 200,
                  right: 0,
                  child: Opacity(
                    opacity: 0.12,
                    // child: Image.network(
                    //   'https://images.unsplash.com/photo-1520763185298-1b434c919eba?w=300',
                    //   width: 300,
                    //   height: 300,
                    //   fit: BoxFit.cover,
                    // ),
                  ),
                ),
              ],
            ),
          ),

          /// CONTENT OVERLAY
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width > 700 ? 600 : double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: _containerDecoration(),
              child: Column(
                children: [
                  Expanded(
                    child: isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : addresses.isEmpty
                            ? const Center(child: Text('No addresses found'))
                            : ListView.builder(
                                itemCount: addresses.length,
                                itemBuilder: (_, i) => _addressCard(addresses[i]),
                              ),
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddAddressScreen(),
                        ),
                      );
                      _loadAddresses();
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('ADD NEW ADDRESS'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.buttonGold,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      minimumSize: const Size(double.infinity, 48),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _addressCard(AddressModel address) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  address.fullName,
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
              ),
              if (address.isDefault)
                const Chip(
                  label: Text('DEFAULT'),
                  backgroundColor: AppColors.accent,
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${address.addressLine1}, ${address.city}, ${address.state}',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.textLight,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.edit, size: 16),
                label: const Text('EDIT'),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddAddressScreen(editAddress: address),
                    ),
                  );
                  setState(() {});
                },
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                icon:
                    const Icon(Icons.delete, size: 16, color: Colors.red),
                label: const Text(
                  'DELETE',
                  style: TextStyle(color: Colors.red),
                ),
                onPressed: () => deleteAddress(address.id),
              ),
              const Spacer(),
              if (!address.isDefault)
                TextButton(
                  onPressed: () => setDefault(address.id),
                  child: const Text('SET DEFAULT'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  BoxDecoration _containerDecoration() {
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



















// import 'package:eco/constants/app_colors.dart';
// import 'package:eco/models/address_models.dart';
// import 'package:eco/screens/Profile/add_address.dart';
// import 'package:eco/Services/address_api_service.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';

// class ManageAddressesScreen extends StatefulWidget {
//   const ManageAddressesScreen({super.key});

//   @override
//   State<ManageAddressesScreen> createState() => _ManageAddressesScreenState();
// }

// class _ManageAddressesScreenState extends State<ManageAddressesScreen> {
//   List<AddressModel> addresses = [];
//   bool isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     _loadAddresses();
//   }

//   Future<void> _loadAddresses() async {
//     setState(() => isLoading = true);
//     try {
//       final data = await AddressApiService.getAddresses();
//       setState(() {
//         addresses = data;
//         isLoading = false;
//       });
//     } catch (e) {
//       setState(() => isLoading = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to load addresses: $e')),
//       );
//     }
//   }

//   void setDefault(String id) async {
//     try {
//       await AddressApiService.setDefaultAddress(id);
//       _loadAddresses();
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to set default address: $e')),
//       );
//     }
//   }

//   void deleteAddress(String id) async {
//     try {
//       await AddressApiService.deleteAddress(id);
//       _loadAddresses();
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to delete address: $e')),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       appBar: AppBar(
//         title: Text(
//           'Manage Addresses',
//           style: GoogleFonts.playfairDisplay(
//             color: AppColors.textDark,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         backgroundColor: AppColors.secondary,
//         elevation: 0,
//         iconTheme: const IconThemeData(color: AppColors.textDark),
//       ),
//       body: Center(
//         child: Container(
//           width: MediaQuery.of(context).size.width > 700 ? 600 : double.infinity,
//           margin: const EdgeInsets.all(16),
//           padding: const EdgeInsets.all(16),
//           decoration: _containerDecoration(),
//           child: Column(
//             children: [
//               Expanded(
//                 child: isLoading
//                     ? const Center(child: CircularProgressIndicator())
//                     : addresses.isEmpty
//                         ? const Center(child: Text('No addresses found'))
//                         : ListView.builder(
//                             itemCount: addresses.length,
//                             itemBuilder: (_, i) => _addressCard(addresses[i]),
//                           ),
//               ),
//               const SizedBox(height: 15),
//               ElevatedButton.icon(
//                 onPressed: () async {
//                   await Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) => const AddAddressScreen(),
//                     ),
//                   );
//                   _loadAddresses();
//                 },
//                 icon: const Icon(Icons.add),
//                 label: const Text('ADD NEW ADDRESS'),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: AppColors.buttonGold,
//                   padding: const EdgeInsets.symmetric(vertical: 14),
//                   minimumSize: const Size(double.infinity, 48),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _addressCard(AddressModel address) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 14),
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: AppColors.cream,
//         borderRadius: BorderRadius.circular(10),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Expanded(
//                 child: Text(
//                   address.fullName,
//                   style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
//                 ),
//               ),
//               if (address.isDefault)
//                 const Chip(
//                   label: Text('DEFAULT'),
//                   backgroundColor: AppColors.accent,
//                 ),
//             ],
//           ),
//           const SizedBox(height: 6),
//           Text(
//             '${address.addressLine1}, ${address.city}, ${address.state}',
//             style: GoogleFonts.poppins(
//               fontSize: 13,
//               color: AppColors.textLight,
//             ),
//           ),
//           const SizedBox(height: 12),
//           Row(
//             children: [
//               OutlinedButton.icon(
//                 icon: const Icon(Icons.edit, size: 16),
//                 label: const Text('EDIT'),
//                 onPressed: () async {
//                   await Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) => AddAddressScreen(editAddress: address),
//                     ),
//                   );
//                   setState(() {});
//                 },
//               ),
//               const SizedBox(width: 10),
//               OutlinedButton.icon(
//                 icon:
//                     const Icon(Icons.delete, size: 16, color: Colors.red),
//                 label: const Text(
//                   'DELETE',
//                   style: TextStyle(color: Colors.red),
//                 ),
//                 onPressed: () => deleteAddress(address.id),
//               ),
//               const Spacer(),
//               if (!address.isDefault)
//                 TextButton(
//                   onPressed: () => setDefault(address.id),
//                   child: const Text('SET DEFAULT'),
//                 ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   BoxDecoration _containerDecoration() {
//     return BoxDecoration(
//       color: AppColors.white,
//       borderRadius: BorderRadius.circular(12),
//       boxShadow: [
//         BoxShadow(
//           color: Colors.black.withOpacity(0.08),
//           blurRadius: 14,
//           spreadRadius: 3,
//         ),
//       ],
//     );
//   }
// }
