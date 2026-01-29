import 'package:flutter/material.dart';
import 'package:eco/constants/app_colors.dart';
import '../../Services/order_api_service.dart';
import 'package:intl/intl.dart';

class TrackOrderScreen extends StatefulWidget {
  final String? orderId;
  
  const TrackOrderScreen({super.key, this.orderId});

  @override
  State<TrackOrderScreen> createState() => _TrackOrderScreenState();
}

class _TrackOrderScreenState extends State<TrackOrderScreen> {
  Map<String, dynamic>? _trackingData;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.orderId != null) {
      _loadTracking();
    }
  }

  Future<void> _loadTracking() async {
    setState(() => _isLoading = true);
    try {
      final data = await OrderApiService.trackOrder(widget.orderId!);
      setState(() {
        _trackingData = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load tracking: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 600;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          iconTheme: const IconThemeData(color: AppColors.textDark),
          title: const Text(
            'Track Order',
            style: TextStyle(
              color: AppColors.textDark,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          iconTheme: const IconThemeData(color: AppColors.textDark),
          title: const Text('Track Order'),
        ),
        body: Center(
          child: Text(_error!),
        ),
      );
    }

    final orderId = _trackingData?['orderId'] ?? widget.orderId ?? 'Unknown';
    final status = _trackingData?['status'] ?? 'pending';
    final createdDate = _trackingData?['createdAt'] ?? DateTime.now();
    final estimatedDelivery = _trackingData?['estimatedDelivery'] ?? 'Not available';
    final carrier = _trackingData?['carrier'] ?? 'Not shipped yet';
    final trackingNumber = _trackingData?['trackingNumber'] ?? '-';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        title: const Text(
          'Track Order',
          style: TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            width: isWide ? 520 : double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _orderHeader(orderId, createdDate),
                const SizedBox(height: 30),
                _buildTrackingSteps(status),
                const SizedBox(height: 30),
                _deliveryInfo(carrier, trackingNumber, estimatedDelivery),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _orderHeader(String orderId, dynamic createdDate) {
    final formattedDate = createdDate is String 
        ? createdDate 
        : DateFormat('d MMM yyyy').format(DateTime.parse(createdDate.toString()));
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Order #${orderId.length > 6 ? orderId.substring(orderId.length - 6).toUpperCase() : orderId}',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Placed on $formattedDate',
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textLight,
          ),
        ),
      ],
    );
  }

  Widget _buildTrackingSteps(String status) {
    final statuses = ['pending', 'processing', 'shipped', 'delivered', 'cancelled'];
    final currentIndex = statuses.indexOf(status.toLowerCase());

    final steps = [
      ('Order Placed', 'We have received your order'),
      ('Processing', 'Preparing your order'),
      ('Shipped', 'Your order is on the way'),
      ('Delivered', 'Package delivered'),
      ('Cancelled', 'Order was cancelled'),
    ];

    return Column(
      children: List.generate(steps.length, (index) {
        bool isCompleted = index < currentIndex || (currentIndex >= 0 && index <= currentIndex && status != 'cancelled');
        bool isCurrent = index == currentIndex;

        return Column(
          children: [
            _orderStep(
              title: steps[index].$1,
              subtitle: steps[index].$2,
              isCompleted: isCompleted,
              isCurrent: isCurrent,
            ),
            if (index < steps.length - 1) _divider(),
          ],
        );
      }),
    );
  }

  Widget _orderStep({
    required String title,
    required String subtitle,
    bool isCompleted = false,
    bool isCurrent = false,
  }) {
    Color circleColor = isCompleted
        ? AppColors.buttonGold
        : isCurrent
            ? AppColors.primary
            : AppColors.accent;

    IconData icon = isCompleted
        ? Icons.check
        : isCurrent
            ? Icons.local_shipping
            : Icons.circle_outlined;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: circleColor,
              child: Icon(
                icon,
                size: 18,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textLight,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _divider() {
    return Padding(
      padding: const EdgeInsets.only(left: 9, top: 6, bottom: 6),
      child: Container(
        height: 24,
        width: 2,
        color: AppColors.accent,
      ),
    );
  }

  Widget _deliveryInfo(String carrier, String trackingNumber, String estimatedDelivery) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (carrier != 'Not shipped yet') ...[
          Text(
            'Carrier: $carrier',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            'Tracking #: $trackingNumber',
            style: const TextStyle(fontSize: 14, color: AppColors.textLight),
          ),
          const SizedBox(height: 16),
        ],
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.cream,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(Icons.calendar_today, size: 18),
              const SizedBox(width: 10),
              Text(
                'Estimated Delivery: $estimatedDelivery',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
