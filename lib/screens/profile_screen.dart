import 'package:eco/screens/Profile/editprofile.dart';
import 'package:eco/screens/Profile/feedback.dart';
import 'package:eco/screens/Profile/help_center.dart';
import 'package:eco/screens/Profile/manageaddresses.dart';
import 'package:eco/screens/Profile/myorder.dart';
import 'package:eco/screens/Profile/payment_methods.dart';
import 'package:eco/screens/Profile/privacy_policy.dart';
import 'package:eco/screens/Profile/return_refund.dart';
import 'package:eco/screens/Profile/terms_condition.dart';
//import 'package:eco/screens/Profile/track_order.dart';
import 'package:eco/utils/nav_utils.dart';
import 'package:eco/widgets/login.dart';
import 'package:eco/widgets/safe_image.dart';
import 'package:eco/widgets/shared_drawer.dart';
import 'package:eco/widgets/custom_app_bar.dart';
import 'package:eco/widgets/signup.dart';
import 'package:eco/Services/auth_api_service.dart';
import 'package:eco/Services/token_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../constants/app_colors.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with TickerProviderStateMixin {
  Map<String, dynamic>? _userProfile;
  bool _isLoggedIn = false;
  bool _isLoading = true;
  late AnimationController _fadeController;
  File? _profileImage;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _checkAuthStatus();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh profile data when returning to this screen
    if (_isLoggedIn) {
      _checkAuthStatus();
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _checkAuthStatus() async {
    setState(() => _isLoading = true);
    try {
      final token = await TokenStorage.getAccessToken();
      if (token != null) {
        final profile = await AuthApiService.getProfile();
        setState(() {
          _userProfile = profile['data'];
          _isLoggedIn = true;
        });
      } else {
        setState(() => _isLoggedIn = false);
      }
    } catch (e) {
      debugPrint('Error checking auth: $e');
      setState(() => _isLoggedIn = false);
    } finally {
      setState(() => _isLoading = false);
      _fadeController.forward();
    }
  }

  Future<void> _logout() async {
    try {
      await AuthApiService.logout();
      setState(() {
        _isLoggedIn = false;
        _userProfile = null;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Logged out successfully')),
        );
      }
    } catch (e) {
      debugPrint('Logout error: $e');
    }
  }

  Future<void> _pickProfileImage() async {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Pick Profile Picture',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: Text(
                  'Take a Photo',
                  style: GoogleFonts.poppins(),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  try {
                    final image = await _imagePicker.pickImage(
                      source: ImageSource.camera,
                      imageQuality: 80,
                    );
                    if (image != null) {
                      setState(() {
                        _profileImage = File(image.path);
                      });
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Profile picture updated',
                              style: GoogleFonts.poppins(),
                            ),
                            backgroundColor: Colors.green,
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    }
                  } catch (e) {
                    debugPrint('Error picking camera image: $e');
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Error accessing camera: $e',
                            style: GoogleFonts.poppins(),
                          ),
                          backgroundColor: Colors.red,
                          duration: const Duration(seconds: 3),
                        ),
                      );
                    }
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.image),
                title: Text(
                  'Choose from Gallery',
                  style: GoogleFonts.poppins(),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  try {
                    final image = await _imagePicker.pickImage(
                      source: ImageSource.gallery,
                      imageQuality: 80,
                    );
                    if (image != null) {
                      setState(() {
                        _profileImage = File(image.path);
                      });
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Profile picture updated',
                              style: GoogleFonts.poppins(),
                            ),
                            backgroundColor: Colors.green,
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    }
                  } catch (e) {
                    debugPrint('Error picking gallery image: $e');
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Error accessing gallery: $e',
                            style: GoogleFonts.poppins(),
                          ),
                          backgroundColor: Colors.red,
                          duration: const Duration(seconds: 3),
                        ),
                      );
                    }
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.close),
                title: Text(
                  'Cancel',
                  style: GoogleFonts.poppins(),
                ),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: const SharedDrawer(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  CustomAppBar(
                    onNavTap: (category) => NavUtils.onNavTap(context, category),
                  ),

                  /// HERO SECTION WITH FULL BACKGROUND
                  FadeTransition(
                    opacity: _fadeController,
                    child: Stack(
                      children: [
                        /// BACKGROUND LAYER
                        Container(
                          width: double.infinity,
                          height: 520,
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
                        Positioned.fill(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              /// PROFILE AVATAR
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  /// Outer decorative circle
                                  Container(
                                    height: 180,
                                    width: 180,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.12),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white.withOpacity(0.3),

                                        width: 2,
                                      ),
                                    ),
                                  ),

                                  /// Avatar circle
                                  GestureDetector(
                                    onTap: _isLoggedIn ? _pickProfileImage : null,
                                    child: Container(
                                      height: 130,
                                      width: 130,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.25),
                                            blurRadius: 25,
                                            offset: const Offset(0, 12),
                                          ),
                                        ],
                                      ),
                                      child: _profileImage != null
                                          ? ClipOval(
                                              child: Image.file(
                                                _profileImage!,
                                                fit: BoxFit.cover,
                                              ),
                                            )
                                          : Icon(
                                              _isLoggedIn
                                                  ? Icons.person
                                                  : Icons.person_outline,
                                              size: 65,
                                              color: const Color.fromARGB(255, 245, 205, 205),
                                            ),
                                    ),
                                  ),

                                  /// Camera icon button
                                  if (_isLoggedIn)
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: GestureDetector(
                                        onTap: _pickProfileImage,
                                        child: Container(
                                          height: 40,
                                          width: 40,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFD4AF6A),
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(0.25),
                                                blurRadius: 8,
                                              ),
                                            ],
                                          ),
                                          child: const Icon(
                                            Icons.camera_alt,
                                            size: 20,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),

                                  /// Decorative accent dots
                                  Positioned(
                                    top: 5,
                                    right: 5,
                                    child: Container(
                                      height: 18,
                                      width: 18,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.2),
                                            blurRadius: 8,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  Positioned(
                                    bottom: 12,
                                    right: 8,
                                    child: Container(
                                      height: 14,
                                      width: 14,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFD4AF6A),
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.15),
                                            blurRadius: 6,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 30),

                              /// USER INFO OR LOGIN BUTTONS
                              if (_isLoggedIn) ...[
                                Text(
                                  _userProfile?['name'] ?? 'User Name',
                                  style: GoogleFonts.playfairDisplay(
                                    fontSize: 32,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  _userProfile?['email'] ?? 'user@example.com',
                                  style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    color: Colors.white.withOpacity(0.9),
                                    fontWeight: FontWeight.w400,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ] else ...[
                                          
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 550,
                                  ),
                                  child: Column(
                                    children: [
                                      SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 15,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                            elevation: 8,
                                          ),
                                          onPressed: () async {
                                            await Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const LoginScreen(),
                                              ),
                                            );
                                            _checkAuthStatus();
                                          },
                                          child: Text(
                                            'Login',
                                            style: GoogleFonts.poppins(
                                              color: const Color.fromARGB(255, 8, 8, 8),
                                              fontWeight: FontWeight.w700,
                                              fontSize: 16,
                                              letterSpacing: 0.5,
                                              
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      SizedBox(
                                        width: double.infinity,
                                        child: OutlinedButton(
                                          style: OutlinedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 15,
                                            ),
                                            side: const BorderSide(
                                              color: Colors.white,
                                              width: 2.5,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                          ),
                                          onPressed: () async {
                                            await Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const SignupScreen(),
                                              ),
                                            );
                                            _checkAuthStatus();
                                          },
                                          child: Text(
                                            'Sign Up',
                                            style: GoogleFonts.poppins(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 16,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),



                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  /// ACCOUNT SETTINGS SECTION
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 40, 24, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Account Settings',
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        GridView.count(
                          crossAxisCount: 1,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 15,
                          mainAxisSpacing: 15,
                          childAspectRatio: 10,
                          children: [
                            _buildMenuCard(
                              Icons.person_outline,
                              'Edit Profile',
                              const Color(0xFFF8E8DD),
                              () => _go(context, const EditProfileScreen()),
                            ),
                            _buildMenuCard(
                              Icons.location_on_outlined,
                              'Manage Addresses',
                              const Color(0xFFE5C9B3),
                              () => _go(context, const ManageAddressesScreen()),
                            ),
                            _buildMenuCard(
                              Icons.payment,
                              'Payment Methods',
                              const Color(0xFFF5E6DC),
                              () => _go(context, const PaymentMethodScreen()),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  /// ORDERS SECTION
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 15, 24, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Orders',
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        GridView.count(
                          crossAxisCount: 1,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 15,
                          mainAxisSpacing: 15,
                          childAspectRatio: 10,
                          children: [
                            _buildMenuCard(
                              Icons.shopping_bag_outlined,
                              'My Orders',
                              const Color(0xFFF5E6DC),
                              () => _go(context, const MyOrdersScreen()),
                            ),
                            // _buildMenuCard(
                            //   Icons.local_shipping_outlined,
                            //   'Track Order',
                            //   const Color(0xFFF8E8D4),
                            //   () => _go(context, const TrackOrderScreen()),
                            // ),
                            _buildMenuCard(
                              Icons.swap_horiz,
                              'Returns & Refunds',
                              const Color(0xFFE5C9B3),
                              () => _go(context, const ReturnsRefundsScreen()),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  /// SUPPORT SECTION
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 15, 24, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Support & Help',
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        GridView.count(
                          crossAxisCount: 1,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 10,
                          children: [
                            _buildMenuCard(
                              Icons.help_outline,
                              'Help Center',
                              const Color(0xFFF8E8DD),
                              () => _go(context, const HelpCenterScreen()),
                            ),
                            _buildMenuCard(
                              Icons.feedback_outlined,
                              'Feedback',
                              const Color(0xFFE5C9B3),
                              () => _go(context, const FeedbackScreen()),
                            ),
                            _buildMenuCard(
                              Icons.privacy_tip_outlined,
                              'Privacy Policy',
                              const Color(0xFFF5E6DC),
                              () => _go(context, const PrivacyPolicyScreen()),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        SizedBox(
                          width: double.infinity,
                          child: _buildMenuCardWide(
                            Icons.description_outlined,
                            'Terms & Conditions',
                            const Color(0xFFE5C9B3),
                            () => _go(context, const TermsConditionsScreen()),
                          ),
                        ),
                      ],
                    ),
                  ),

                  /// LOGOUT BUTTON
                  if (_isLoggedIn)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 35,
                      ),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.red.shade300,
                              Colors.red.shade500,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.red.withOpacity(0.35),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _logout,
                            borderRadius: BorderRadius.circular(16),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              child: Text(
                                'Logout',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 17,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: 50),
                ],
              ),
            ),
    );
  }

  void _go(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  Widget _buildMenuCard(
    IconData icon,
    String title,
    Color bgColor,
    VoidCallback onTap,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        splashColor: Colors.black.withOpacity(0.08),
        highlightColor: Colors.black.withOpacity(0.05),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.09),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 20),
                child: Container(
                  height: 55,
                  width: 55,
                  decoration: BoxDecoration(
                    color: bgColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: bgColor.withOpacity(0.45),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Icon(
                    icon,
                    size: 28,
                    color: Colors.black.withOpacity(0.68),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    title,
                    textAlign: TextAlign.left,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                      height: 1.3,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCardWide(
    IconData icon,
    String title,
    Color bgColor,
    VoidCallback onTap,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        splashColor: Colors.black.withOpacity(0.08),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.09),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 65,
                width: 65,
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: bgColor.withOpacity(0.45),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  size: 32,
                  color: Colors.black.withOpacity(0.68),
                ),
              ),
              const SizedBox(width: 16),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}




















