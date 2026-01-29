import 'package:flutter/foundation.dart';

import 'dart:io';
import 'package:eco/constants/app_colors.dart';
import 'package:eco/Services/auth_api_service.dart';
import 'package:eco/Services/address_api_service.dart';
import 'package:eco/widgets/safe_image.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  bool _isLoading = true;


  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

   String _displayName = '';
String _displayEmail = '';
String _displayPhone = '';
String _displayAddress = '';


  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _profileImage = File(picked.path);
      });
    }
  }

  Future<void> _loadProfile() async {
  try {
    final response = await AuthApiService.getProfile();
    final data = response['data'] ?? {};

    setState(() {
      _displayName = data['name'] ?? '';
      _displayEmail = data['email'] ?? '';
      _displayPhone = data['phone'] ?? '';
      _displayAddress = data['address'] ?? '';
      _isLoading = false;
    });

    // Fetch default address
    final defaultAddress = await AddressApiService.getDefaultAddress();
    if (defaultAddress != null) {
      setState(() {
        _displayAddress = defaultAddress.addressLine1;
      });
    }
  } catch (e) {
    debugPrint('Error loading profile or address: $e');
    setState(() {
      _isLoading = false;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load profile or address: $e')),
      );
    }
  }
}

@override
void initState() {
  super.initState();
  _loadProfile();
}



  void _showEditDialog() {
    _nameController.text = _displayName;
    _emailController.text = _displayEmail;
    _phoneController.text = _displayPhone;
    _addressController.text = _displayAddress;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          insetPadding: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 40,
                  offset: const Offset(0, 20),
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  /// Header with close button
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFFD4B5A0).withOpacity(0.95),
                          const Color(0xFFE5C9B3).withOpacity(0.95),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Edit Profile',
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(6),
                            child: Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  /// Form Content
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        /// Profile Picture Edit
                        Center(
                          child: Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.accent.withOpacity(0.3),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: CircleAvatar(
                                  radius: 50,
                                  backgroundColor: AppColors.accent,
                                  backgroundImage: _profileImage != null
                                      ? FileImage(_profileImage!)
                                      : null,
                                  child: _profileImage == null
                                      ? const Icon(
                                          Icons.person,
                                          size: 50,
                                          color: AppColors.white,
                                        )
                                      : null,
                                ),
                              ),
                              GestureDetector(
                                onTap: _pickImage,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFD4AF6A),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFD4AF6A)
                                            .withOpacity(0.5),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  padding: const EdgeInsets.all(8),
                                  child: const Icon(
                                    Icons.camera_alt,
                                    size: 16,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),

                        /// Name Field
                        _buildEditField(
                          label: 'Full Name',
                          controller: _nameController,
                          icon: Icons.person_outline,
                        ),
                        const SizedBox(height: 16),

                        /// Email Field
                        _buildEditField(
                          label: 'Email Address',
                          controller: _emailController,
                          icon: Icons.email_outlined,
                          keyboard: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 16),

                        /// Phone Field
                        _buildEditField(
                          label: 'Mobile Number',
                          controller: _phoneController,
                          icon: Icons.phone_outlined,
                          keyboard: TextInputType.phone,
                        ),
                        const SizedBox(height: 16),

                        /// Address Field
                        _buildEditField(
                          label: 'Address',
                          controller: _addressController,
                          icon: Icons.location_on_outlined,
                          maxLines: 3,
                        ),
                        const SizedBox(height: 28),

                        /// Action Buttons
                        Row(
                          children: [
                            /// Cancel Button
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.cream,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () => Navigator.pop(context),
                                    borderRadius: BorderRadius.circular(12),
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.symmetric(vertical: 14),
                                      child: Text(
                                        'Cancel',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textDark,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),

                            /// Save Button
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.accent.withOpacity(0.9),
                                      AppColors.accent,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.accent.withOpacity(0.3),
                                      blurRadius: 15,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () {
                                      setState(() {
                                        _displayName = _nameController.text;
                                        _displayEmail =
                                            _emailController.text;
                                        _displayPhone =
                                            _phoneController.text;
                                        _displayAddress =
                                            _addressController.text;
                                      });
                                      Navigator.pop(context);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Profile updated successfully',
                                            style: GoogleFonts.poppins(
                                              fontSize: 13,
                                            ),
                                          ),
                                          backgroundColor:
                                              Colors.green.shade600,
                                          duration:
                                              const Duration(seconds: 2),
                                          behavior:
                                              SnackBarBehavior.floating,
                                          margin: const EdgeInsets.all(16),
                                        ),
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(12),
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.symmetric(vertical: 14),
                                      child: Text(
                                        'Save Changes',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 360),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 30,
                  offset: const Offset(0, 15),
                ),
              ],
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// Delete Icon
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.delete_outline,
                    size: 36,
                    color: Colors.red.shade600,
                  ),
                ),
                const SizedBox(height: 20),

                /// Title
                Text(
                  'Delete Account?',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 10),

                /// Description
                Text(
                  'This action cannot be undone.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppColors.textLight,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),

                /// Buttons Row
                Row(
                  children: [
                    /// Cancel Button
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.cream,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => Navigator.pop(context),
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Text(
                                'Cancel',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textDark,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),

                    /// Delete Button
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.red.shade400,
                              Colors.red.shade600,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.red.withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _displayName = '';
                                _displayEmail = '';
                                _displayPhone = '';
                                _displayAddress = '';
                                _profileImage = null;
                              });
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Account deleted',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                    ),
                                  ),
                                  backgroundColor: Colors.red.shade600,
                                  duration: const Duration(seconds: 2),
                                  behavior: SnackBarBehavior.floating,
                                  margin: const EdgeInsets.all(16),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Text(
                                'Delete',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEditField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboard = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: AppColors.textDark,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: AppColors.accent.withOpacity(0.08),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboard,
            maxLines: maxLines,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.textDark,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.cream.withOpacity(0.6),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 10, right: 8),
                child: Icon(
                  icon,
                  size: 18,
                  color: AppColors.accent.withOpacity(0.7),
                ),
              ),
              prefixIconConstraints: const BoxConstraints(minWidth: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: AppColors.accent.withOpacity(0.15),
                  width: 1.5,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: AppColors.accent.withOpacity(0.15),
                  width: 1.5,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: AppColors.accent.withOpacity(0.5),
                  width: 2,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
Widget build(BuildContext context) {
  if (_isLoading) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }

  return Scaffold(

      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        title: Text(
          'My Profile',
          style: GoogleFonts.playfairDisplay(
            color: AppColors.textDark,
            fontWeight: FontWeight.w700,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  children: [
                    /// Profile Details Container
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          /// Header Background
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFFD4B5A0).withOpacity(0.95),
                                  const Color(0xFFE5C9B3).withOpacity(0.95),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(20),
                                topRight: Radius.circular(20),
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 20,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Profile Details',
                                  style: GoogleFonts.playfairDisplay(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                Row(
                                  children: [
                                    /// Edit Button
                                    GestureDetector(
                                      onTap: _showEditDialog,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFD4AF6A),
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFFD4AF6A)
                                                  .withOpacity(0.4),
                                              blurRadius: 10,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        padding: const EdgeInsets.all(10),
                                        child: Icon(
                                          Icons.edit_outlined,
                                          size: 18,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),

                                    /// Delete Button
                                    GestureDetector(
                                      onTap: _showDeleteConfirmation,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.red.withOpacity(0.2),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.red.withOpacity(0.3),
                                            width: 1.5,
                                          ),
                                        ),
                                        padding: const EdgeInsets.all(10),
                                        child: Icon(
                                          Icons.delete_outline,
                                          size: 18,
                                          color: Colors.red.shade400,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          /// Profile Content
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                /// Profile Picture
                                Center(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.accent.withOpacity(0.25),
                                          blurRadius: 20,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                                    ),
                                    child: CircleAvatar(
                                      radius: 55,
                                      backgroundColor: AppColors.accent,
                                      backgroundImage: _profileImage != null
                                          ? FileImage(_profileImage!)
                                          : null,
                                      child: _profileImage == null
                                          ? const Icon(
                                              Icons.person,
                                              size: 60,
                                              color: AppColors.white,
                                            )
                                          : null,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),

                                /// Name
                                Text(
                                  _displayName,
                                  style: GoogleFonts.playfairDisplay(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 20),

                                /// Detail Items
                                _buildDetailItem(
                                  icon: Icons.email_outlined,
                                  label: 'Email',
                                  value: _displayEmail,
                                ),
                                const SizedBox(height: 14),
                                _buildDetailItem(
                                  icon: Icons.phone_outlined,
                                  label: 'Phone',
                                  value: _displayPhone,
                                ),
                                const SizedBox(height: 14),
                                _buildDetailItem(
                                  icon: Icons.location_on_outlined,
                                  label: 'Address',
                                  value: _displayAddress,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cream.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.accent.withOpacity(0.1),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(8),
            child: Icon(
              icon,
              size: 18,
              color: AppColors.accent.withOpacity(0.7),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.textLight,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}



















// import 'package:flutter/foundation.dart';

// import 'dart:io';
// import 'package:eco/constants/app_colors.dart';
// import 'package:eco/Services/auth_api_service.dart';

// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:google_fonts/google_fonts.dart';

// class EditProfileScreen extends StatefulWidget {
//   const EditProfileScreen({super.key});

//   @override
//   State<EditProfileScreen> createState() => _EditProfileScreenState();
// }

// class _EditProfileScreenState extends State<EditProfileScreen> {
//   final _nameController = TextEditingController();
//   final _emailController = TextEditingController();
//   final _phoneController = TextEditingController();
//   final _addressController = TextEditingController();
//   bool _isLoading = true;


//   File? _profileImage;
//   final ImagePicker _picker = ImagePicker();

//    String _displayName = '';
// String _displayEmail = '';
// String _displayPhone = '';
// String _displayAddress = '';


//   Future<void> _pickImage() async {
//     final picked = await _picker.pickImage(source: ImageSource.gallery);
//     if (picked != null) {
//       setState(() {
//         _profileImage = File(picked.path);
//       });
//     }
//   }

//   Future<void> _loadProfile() async {
//   try {
//     final data = await AuthApiService.getProfile();

//     setState(() {
//       _displayName = data['name'] ?? '';
//       _displayEmail = data['email'] ?? '';
//       _displayPhone = data['phone'] ?? '';
//       _displayAddress = data['address'] ?? '';
//       _isLoading = false;
//     });
//   } catch (e) {
//     _isLoading = false;
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text('Failed to load profile')),
//     );
//   }
// }

// @override
// void initState() {
//   super.initState();
//   _loadProfile();
// }



//   void _showEditDialog() {
//     _nameController.text = _displayName;
//     _emailController.text = _displayEmail;
//     _phoneController.text = _displayPhone;
//     _addressController.text = _displayAddress;

//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return Dialog(
//           insetPadding: const EdgeInsets.all(16),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(24),
//           ),
//           child: Container(
//             constraints: const BoxConstraints(maxWidth: 500),
//             decoration: BoxDecoration(
//               color: AppColors.white,
//               borderRadius: BorderRadius.circular(24),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.15),
//                   blurRadius: 40,
//                   offset: const Offset(0, 20),
//                 ),
//               ],
//             ),
//             child: SingleChildScrollView(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   /// Header with close button
//                   Container(
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         colors: [
//                           const Color(0xFF8B9B7E).withOpacity(0.95),
//                           const Color(0xFF9BAD8E).withOpacity(0.95),
//                         ],
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                       ),
//                       borderRadius: const BorderRadius.only(
//                         topLeft: Radius.circular(24),
//                         topRight: Radius.circular(24),
//                       ),
//                     ),
//                     padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(
//                           'Edit Profile',
//                           style: GoogleFonts.playfairDisplay(
//                             fontSize: 22,
//                             fontWeight: FontWeight.w700,
//                             color: Colors.white,
//                           ),
//                         ),
//                         GestureDetector(
//                           onTap: () => Navigator.pop(context),
//                           child: Container(
//                             decoration: BoxDecoration(
//                               color: Colors.white.withOpacity(0.2),
//                               shape: BoxShape.circle,
//                             ),
//                             padding: const EdgeInsets.all(6),
//                             child: Icon(
//                               Icons.close,
//                               color: Colors.white,
//                               size: 20,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),

//                   /// Form Content
//                   Padding(
//                     padding: const EdgeInsets.all(24),
//                     child: Column(
//                       children: [
//                         /// Profile Picture Edit
//                         Center(
//                           child: Stack(
//                             alignment: Alignment.bottomRight,
//                             children: [
//                               Container(
//                                 decoration: BoxDecoration(
//                                   shape: BoxShape.circle,
//                                   boxShadow: [
//                                     BoxShadow(
//                                       color: AppColors.accent.withOpacity(0.3),
//                                       blurRadius: 20,
//                                       offset: const Offset(0, 8),
//                                     ),
//                                   ],
//                                 ),
//                                 child: CircleAvatar(
//                                   radius: 50,
//                                   backgroundColor: AppColors.accent,
//                                   backgroundImage: _profileImage != null
//                                       ? FileImage(_profileImage!)
//                                       : null,
//                                   child: _profileImage == null
//                                       ? const Icon(
//                                           Icons.person,
//                                           size: 50,
//                                           color: AppColors.white,
//                                         )
//                                       : null,
//                                 ),
//                               ),
//                               GestureDetector(
//                                 onTap: _pickImage,
//                                 child: Container(
//                                   decoration: BoxDecoration(
//                                     color: const Color(0xFFE8C547),
//                                     shape: BoxShape.circle,
//                                     boxShadow: [
//                                       BoxShadow(
//                                         color: const Color(0xFFE8C547)
//                                             .withOpacity(0.5),
//                                         blurRadius: 12,
//                                         offset: const Offset(0, 4),
//                                       ),
//                                     ],
//                                   ),
//                                   padding: const EdgeInsets.all(8),
//                                   child: const Icon(
//                                     Icons.camera_alt,
//                                     size: 16,
//                                     color: Colors.black,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         const SizedBox(height: 28),

//                         /// Name Field
//                         _buildEditField(
//                           label: 'Full Name',
//                           controller: _nameController,
//                           icon: Icons.person_outline,
//                         ),
//                         const SizedBox(height: 16),

//                         /// Email Field
//                         _buildEditField(
//                           label: 'Email Address',
//                           controller: _emailController,
//                           icon: Icons.email_outlined,
//                           keyboard: TextInputType.emailAddress,
//                         ),
//                         const SizedBox(height: 16),

//                         /// Phone Field
//                         _buildEditField(
//                           label: 'Mobile Number',
//                           controller: _phoneController,
//                           icon: Icons.phone_outlined,
//                           keyboard: TextInputType.phone,
//                         ),
//                         const SizedBox(height: 16),

//                         /// Address Field
//                         _buildEditField(
//                           label: 'Address',
//                           controller: _addressController,
//                           icon: Icons.location_on_outlined,
//                           maxLines: 3,
//                         ),
//                         const SizedBox(height: 28),

//                         /// Action Buttons
//                         Row(
//                           children: [
//                             /// Cancel Button
//                             Expanded(
//                               child: Container(
//                                 decoration: BoxDecoration(
//                                   color: AppColors.cream,
//                                   borderRadius: BorderRadius.circular(12),
//                                   boxShadow: [
//                                     BoxShadow(
//                                       color: Colors.black.withOpacity(0.05),
//                                       blurRadius: 10,
//                                       offset: const Offset(0, 4),
//                                     ),
//                                   ],
//                                 ),
//                                 child: Material(
//                                   color: Colors.transparent,
//                                   child: InkWell(
//                                     onTap: () => Navigator.pop(context),
//                                     borderRadius: BorderRadius.circular(12),
//                                     child: Padding(
//                                       padding:
//                                           const EdgeInsets.symmetric(vertical: 14),
//                                       child: Text(
//                                         'Cancel',
//                                         textAlign: TextAlign.center,
//                                         style: GoogleFonts.poppins(
//                                           fontSize: 14,
//                                           fontWeight: FontWeight.w600,
//                                           color: AppColors.textDark,
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                             const SizedBox(width: 12),

//                             /// Save Button
//                             Expanded(
//                               child: Container(
//                                 decoration: BoxDecoration(
//                                   gradient: LinearGradient(
//                                     colors: [
//                                       AppColors.accent.withOpacity(0.9),
//                                       AppColors.accent,
//                                     ],
//                                     begin: Alignment.topLeft,
//                                     end: Alignment.bottomRight,
//                                   ),
//                                   borderRadius: BorderRadius.circular(12),
//                                   boxShadow: [
//                                     BoxShadow(
//                                       color: AppColors.accent.withOpacity(0.3),
//                                       blurRadius: 15,
//                                       offset: const Offset(0, 6),
//                                     ),
//                                   ],
//                                 ),
//                                 child: Material(
//                                   color: Colors.transparent,
//                                   child: InkWell(
//                                     onTap: () {
//                                       setState(() {
//                                         _displayName = _nameController.text;
//                                         _displayEmail =
//                                             _emailController.text;
//                                         _displayPhone =
//                                             _phoneController.text;
//                                         _displayAddress =
//                                             _addressController.text;
//                                       });
//                                       Navigator.pop(context);
//                                       ScaffoldMessenger.of(context)
//                                           .showSnackBar(
//                                         SnackBar(
//                                           content: Text(
//                                             'Profile updated successfully',
//                                             style: GoogleFonts.poppins(
//                                               fontSize: 13,
//                                             ),
//                                           ),
//                                           backgroundColor:
//                                               Colors.green.shade600,
//                                           duration:
//                                               const Duration(seconds: 2),
//                                           behavior:
//                                               SnackBarBehavior.floating,
//                                           margin: const EdgeInsets.all(16),
//                                         ),
//                                       );
//                                     },
//                                     borderRadius: BorderRadius.circular(12),
//                                     child: Padding(
//                                       padding:
//                                           const EdgeInsets.symmetric(vertical: 14),
//                                       child: Text(
//                                         'Save Changes',
//                                         textAlign: TextAlign.center,
//                                         style: GoogleFonts.poppins(
//                                           fontSize: 14,
//                                           fontWeight: FontWeight.w600,
//                                           color: Colors.white,
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   void _showDeleteConfirmation() {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return Dialog(
//           insetPadding: const EdgeInsets.symmetric(horizontal: 24),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(20),
//           ),
//           child: Container(
//             constraints: const BoxConstraints(maxWidth: 360),
//             decoration: BoxDecoration(
//               color: AppColors.white,
//               borderRadius: BorderRadius.circular(20),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.15),
//                   blurRadius: 30,
//                   offset: const Offset(0, 15),
//                 ),
//               ],
//             ),
//             padding: const EdgeInsets.all(24),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 /// Delete Icon
//                 Container(
//                   width: 70,
//                   height: 70,
//                   decoration: BoxDecoration(
//                     color: Colors.red.shade50,
//                     shape: BoxShape.circle,
//                   ),
//                   child: Icon(
//                     Icons.delete_outline,
//                     size: 36,
//                     color: Colors.red.shade600,
//                   ),
//                 ),
//                 const SizedBox(height: 20),

//                 /// Title
//                 Text(
//                   'Delete Account?',
//                   style: GoogleFonts.playfairDisplay(
//                     fontSize: 20,
//                     fontWeight: FontWeight.w700,
//                     color: AppColors.textDark,
//                   ),
//                 ),
//                 const SizedBox(height: 10),

//                 /// Description
//                 Text(
//                   'This action cannot be undone.',
//                   textAlign: TextAlign.center,
//                   style: GoogleFonts.poppins(
//                     fontSize: 13,
//                     color: AppColors.textLight,
//                     height: 1.4,
//                   ),
//                 ),
//                 const SizedBox(height: 24),

//                 /// Buttons Row
//                 Row(
//                   children: [
//                     /// Cancel Button
//                     Expanded(
//                       child: Container(
//                         decoration: BoxDecoration(
//                           color: AppColors.cream,
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: Material(
//                           color: Colors.transparent,
//                           child: InkWell(
//                             onTap: () => Navigator.pop(context),
//                             borderRadius: BorderRadius.circular(12),
//                             child: Padding(
//                               padding: const EdgeInsets.symmetric(vertical: 12),
//                               child: Text(
//                                 'Cancel',
//                                 textAlign: TextAlign.center,
//                                 style: GoogleFonts.poppins(
//                                   fontSize: 13,
//                                   fontWeight: FontWeight.w600,
//                                   color: AppColors.textDark,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 10),

//                     /// Delete Button
//                     Expanded(
//                       child: Container(
//                         decoration: BoxDecoration(
//                           gradient: LinearGradient(
//                             colors: [
//                               Colors.red.shade400,
//                               Colors.red.shade600,
//                             ],
//                             begin: Alignment.topLeft,
//                             end: Alignment.bottomRight,
//                           ),
//                           borderRadius: BorderRadius.circular(12),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.red.withOpacity(0.3),
//                               blurRadius: 12,
//                               offset: const Offset(0, 4),
//                             ),
//                           ],
//                         ),
//                         child: Material(
//                           color: Colors.transparent,
//                           child: InkWell(
//                             onTap: () {
//                               setState(() {
//                                 _displayName = '';
//                                 _displayEmail = '';
//                                 _displayPhone = '';
//                                 _displayAddress = '';
//                                 _profileImage = null;
//                               });
//                               Navigator.pop(context);
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 SnackBar(
//                                   content: Text(
//                                     'Account deleted',
//                                     style: GoogleFonts.poppins(
//                                       fontSize: 13,
//                                     ),
//                                   ),
//                                   backgroundColor: Colors.red.shade600,
//                                   duration: const Duration(seconds: 2),
//                                   behavior: SnackBarBehavior.floating,
//                                   margin: const EdgeInsets.all(16),
//                                 ),
//                               );
//                             },
//                             borderRadius: BorderRadius.circular(12),
//                             child: Padding(
//                               padding: const EdgeInsets.symmetric(vertical: 12),
//                               child: Text(
//                                 'Delete',
//                                 textAlign: TextAlign.center,
//                                 style: GoogleFonts.poppins(
//                                   fontSize: 13,
//                                   fontWeight: FontWeight.w600,
//                                   color: Colors.white,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildEditField({
//     required String label,
//     required TextEditingController controller,
//     required IconData icon,
//     TextInputType keyboard = TextInputType.text,
//     int maxLines = 1,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: GoogleFonts.poppins(
//             fontSize: 12,
//             color: AppColors.textDark,
//             fontWeight: FontWeight.w600,
//             letterSpacing: 0.3,
//           ),
//         ),
//         const SizedBox(height: 6),
//         Container(
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(10),
//             boxShadow: [
//               BoxShadow(
//                 color: AppColors.accent.withOpacity(0.08),
//                 blurRadius: 8,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: TextField(
//             controller: controller,
//             keyboardType: keyboard,
//             maxLines: maxLines,
//             style: GoogleFonts.poppins(
//               fontSize: 13,
//               color: AppColors.textDark,
//             ),
//             decoration: InputDecoration(
//               filled: true,
//               fillColor: AppColors.cream.withOpacity(0.6),
//               contentPadding: const EdgeInsets.symmetric(
//                 horizontal: 12,
//                 vertical: 12,
//               ),
//               prefixIcon: Padding(
//                 padding: const EdgeInsets.only(left: 10, right: 8),
//                 child: Icon(
//                   icon,
//                   size: 18,
//                   color: AppColors.accent.withOpacity(0.7),
//                 ),
//               ),
//               prefixIconConstraints: const BoxConstraints(minWidth: 0),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: BorderSide(
//                   color: AppColors.accent.withOpacity(0.15),
//                   width: 1.5,
//                 ),
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: BorderSide(
//                   color: AppColors.accent.withOpacity(0.15),
//                   width: 1.5,
//                 ),
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: BorderSide(
//                   color: AppColors.accent.withOpacity(0.5),
//                   width: 2,
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   @override
// Widget build(BuildContext context) {
//   if (_isLoading) {
//     return const Scaffold(
//       body: Center(child: CircularProgressIndicator()),
//     );
//   }

//   return Scaffold(

//       backgroundColor: AppColors.background,
//       appBar: AppBar(
//         backgroundColor: AppColors.background,
//         elevation: 0,
//         iconTheme: const IconThemeData(color: AppColors.textDark),
//         title: Text(
//           'My Profile',
//           style: GoogleFonts.playfairDisplay(
//             color: AppColors.textDark,
//             fontWeight: FontWeight.w700,
//             fontSize: 24,
//           ),
//         ),
//         centerTitle: false,
//       ),
//       body: Center(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(20),
//           child: Container(
//             constraints: const BoxConstraints(maxWidth: 500),
//             child: Column(
//               children: [
//                 /// Profile Details Container
//                 Container(
//                   decoration: BoxDecoration(
//                     color: AppColors.white,
//                     borderRadius: BorderRadius.circular(20),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.08),
//                         blurRadius: 24,
//                         offset: const Offset(0, 8),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     children: [
//                       /// Header Background
//                       Container(
//                         decoration: BoxDecoration(
//                           gradient: LinearGradient(
//                             colors: [
//                               const Color(0xFF8B9B7E).withOpacity(0.95),
//                               const Color(0xFF9BAD8E).withOpacity(0.95),
//                             ],
//                             begin: Alignment.topLeft,
//                             end: Alignment.bottomRight,
//                           ),
//                           borderRadius: const BorderRadius.only(
//                             topLeft: Radius.circular(20),
//                             topRight: Radius.circular(20),
//                           ),
//                         ),
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 24,
//                           vertical: 20,
//                         ),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Text(
//                               'Profile Details',
//                               style: GoogleFonts.playfairDisplay(
//                                 fontSize: 20,
//                                 fontWeight: FontWeight.w700,
//                                 color: Colors.white,
//                               ),
//                             ),
//                             Row(
//                               children: [
//                                 /// Edit Button
//                                 GestureDetector(
//                                   onTap: _showEditDialog,
//                                   child: Container(
//                                     decoration: BoxDecoration(
//                                       color: const Color(0xFFE8C547),
//                                       shape: BoxShape.circle,
//                                       boxShadow: [
//                                         BoxShadow(
//                                           color: const Color(0xFFE8C547)
//                                               .withOpacity(0.4),
//                                           blurRadius: 10,
//                                           offset: const Offset(0, 4),
//                                         ),
//                                       ],
//                                     ),
//                                     padding: const EdgeInsets.all(10),
//                                     child: Icon(
//                                       Icons.edit_outlined,
//                                       size: 18,
//                                       color: Colors.black,
//                                     ),
//                                   ),
//                                 ),
//                                 const SizedBox(width: 10),

//                                 /// Delete Button
//                                 GestureDetector(
//                                   onTap: _showDeleteConfirmation,
//                                   child: Container(
//                                     decoration: BoxDecoration(
//                                       color: Colors.red.withOpacity(0.2),
//                                       shape: BoxShape.circle,
//                                       border: Border.all(
//                                         color: Colors.red.withOpacity(0.3),
//                                         width: 1.5,
//                                       ),
//                                     ),
//                                     padding: const EdgeInsets.all(10),
//                                     child: Icon(
//                                       Icons.delete_outline,
//                                       size: 18,
//                                       color: Colors.red.shade400,
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),

//                       /// Profile Content
//                       Padding(
//                         padding: const EdgeInsets.all(24),
//                         child: Column(
//                           children: [
//                             /// Profile Picture
//                             Center(
//                               child: Container(
//                                 decoration: BoxDecoration(
//                                   shape: BoxShape.circle,
//                                   boxShadow: [
//                                     BoxShadow(
//                                       color: AppColors.accent.withOpacity(0.25),
//                                       blurRadius: 20,
//                                       offset: const Offset(0, 8),
//                                     ),
//                                   ],
//                                 ),
//                                 child: CircleAvatar(
//                                   radius: 55,
//                                   backgroundColor: AppColors.accent,
//                                   backgroundImage: _profileImage != null
//                                       ? FileImage(_profileImage!)
//                                       : null,
//                                   child: _profileImage == null
//                                       ? const Icon(
//                                           Icons.person,
//                                           size: 60,
//                                           color: AppColors.white,
//                                         )
//                                       : null,
//                                 ),
//                               ),
//                             ),
//                             const SizedBox(height: 24),

//                             /// Name
//                             Text(
//                               _displayName,
//                               style: GoogleFonts.playfairDisplay(
//                                 fontSize: 24,
//                                 fontWeight: FontWeight.w700,
//                                 color: AppColors.textDark,
//                               ),
//                             ),
//                             const SizedBox(height: 20),

//                             /// Detail Items
//                             _buildDetailItem(
//                               icon: Icons.email_outlined,
//                               label: 'Email',
//                               value: _displayEmail,
//                             ),
//                             const SizedBox(height: 14),
//                             _buildDetailItem(
//                               icon: Icons.phone_outlined,
//                               label: 'Phone',
//                               value: _displayPhone,
//                             ),
//                             const SizedBox(height: 14),
//                             _buildDetailItem(
//                               icon: Icons.location_on_outlined,
//                               label: 'Address',
//                               value: _displayAddress,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildDetailItem({
//     required IconData icon,
//     required String label,
//     required String value,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         color: AppColors.cream.withOpacity(0.5),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(
//           color: AppColors.accent.withOpacity(0.1),
//           width: 1,
//         ),
//       ),
//       padding: const EdgeInsets.all(14),
//       child: Row(
//         children: [
//           Container(
//             decoration: BoxDecoration(
//               color: AppColors.accent.withOpacity(0.15),
//               shape: BoxShape.circle,
//             ),
//             padding: const EdgeInsets.all(8),
//             child: Icon(
//               icon,
//               size: 18,
//               color: AppColors.accent.withOpacity(0.7),
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   label,
//                   style: GoogleFonts.poppins(
//                     fontSize: 11,
//                     color: AppColors.textLight,
//                     fontWeight: FontWeight.w500,
//                     letterSpacing: 0.3,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   value,
//                   style: GoogleFonts.poppins(
//                     fontSize: 13,
//                     color: AppColors.textDark,
//                     fontWeight: FontWeight.w600,
//                   ),
//                   maxLines: 2,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }