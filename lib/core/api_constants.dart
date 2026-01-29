class ApiConstants {
  static const String baseUrl = 'https://backend-ta8c.onrender.com';

  // ===================== AUTH ENDPOINTS =====================
  static const String signup = '/api/v1/auth/signup';
  static const String login = '/api/v1/auth/login';
  static const String refresh = '/api/v1/auth/refresh';
  static const String logout = '/api/v1/auth/logout';
  static const String profile = '/api/v1/me';

  // ===================== CATALOG ENDPOINTS =====================
  // Categories
  static const String categories = '/api/v1/categories';
  static const String categoryDetails = '/api/v1/categories'; 
  
  // Products
  static const String products = '/api/v1/products';
  static const String productDetails = '/api/v1/products'; 
  static const String homeProducts = '/api/v1/products/home';
  static const String relatedProducts = '/api/v1/products'; 
  static const String productAvailability = '/api/v1/products'; 

  // ===================== CART ENDPOINTS =====================
  static const String cart = '/api/v1/cart';
  static const String cartItems = '/api/v1/cart/items';
  static const String cartItemUpdate = '/api/v1/cart/items'; 
  static const String cartItemDelete = '/api/v1/cart/items'; 
  static const String cartClear = '/api/v1/cart';

  // ===================== WISHLIST ENDPOINTS =====================
  static const String wishlist = '/api/v1/wishlist';
  static const String wishlistAdd = '/api/v1/wishlist/add';
  static const String wishlistRemove = '/api/v1/wishlist';
  static const String wishlistClear = '/api/v1/wishlist';

  // ===================== ADDRESS ENDPOINTS =====================
  static const String addresses = '/api/v1/addresses';
  static const String createAddress = '/api/v1/addresses';
  static const String updateAddress = '/api/v1/addresses'; 
  static const String deleteAddress = '/api/v1/addresses'; 
  static const String setDefaultAddress = '/api/v1/addresses'; 

  // ===================== CHECKOUT & ORDERS ENDPOINTS =====================
  // Checkout
  static const String checkoutBuyNow = '/api/v1/checkout/buy-now';
  static const String checkoutSession = '/api/v1/checkout/session';
  static const String checkoutSummary = '/api/v1/checkout/summary';

  // Orders
  static const String orders = '/api/v1/orders';
  static const String orderDetails = '/api/v1/orders'; 
  static const String orderTracking = '/api/v1/orders'; 
  static const String cancelOrder = '/api/v1/orders'; 



  // ===================== NOTIFICATION ENDPOINTS =====================
  static const String paymentSuccessNotification = '/api/notifications/payment-success';
  static const String orderDeliveredNotification = '/api/notifications/order-delivered';

  // ===================== ADMIN ENDPOINTS (NOT FOR USER APP) =====================
  // static const String adminLogin = '/api/v1/admin/auth/login';
  // static const String adminMe = '/api/v1/admin/me';
  // static const String adminCategories = '/api/v1/admin/categories';
  // static const String adminProducts = '/api/v1/admin/products';
  // static const String adminVariants = '/api/v1/admin/variants';
  // static const String adminOrders = '/api/v1/admin/orders';
}