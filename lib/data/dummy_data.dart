import '../models/product.dart';
import '../models/category.dart';

class DummyData {
  static List<Category> categories = [
    Category(
      id: 'c1',
      name: 'SAREES',
      imageUrl:
          'https://res.cloudinary.com/duxyyzeyj/image/upload/v1768545685/Purple-Chiffon-Plain-Saree-With-Designer-Blouse-29015-A13082024_s0fjgc.webp',
      subtitle: 'SHOP',
    ),
    Category(
      id: 'c2',
      name: 'LEHENGA',
      imageUrl:
          'https://res.cloudinary.com/duxyyzeyj/image/upload/v1768545948/Maroon-Silk-Bridal-Lehenga-Choli-2923-C14102025_unineo.jpg',
      subtitle: 'SHOP',
    ),
    Category(
      id: 'c3',
      name: 'KURTIS',
      imageUrl:
          'https://res.cloudinary.com/duxyyzeyj/image/upload/v1768546219/l-008-rajasthani-kurtii-original-imagm4ehdycg4cey_cmpemh.jpg',
      subtitle: 'SHOP',
    ),
    Category(
      id: 'c4',
      name: 'JEWELLERY',
      imageUrl:
          'https://res.cloudinary.com/duxyyzeyj/image/upload/v1768546325/3d-jewellary-animation-service_mxvjqv.png',
      subtitle: 'SHOP',
    ),
  ];

  static List<Product> featuredProducts = [
    Product(
      id: 'p1',
      name: 'Banarasi Silk Saree',
      description: 'Traditional Banarasi silk saree with golden zari work',
      price: 4999.00,
      imageUrl: 'https://res.cloudinary.com/duxyyzeyj/image/upload/v1768550327/3990S156_1_wf1j7o.jpg',
      category: 'Sarees',
      sizes: ['Free Size'],
      colors: ['Red', 'Maroon', 'Golden'],
    ),
    Product(
      id: 'p2',
      name: 'Bridal Lehenga Choli',
      description: 'Stunning bridal lehenga with intricate embroidery',
      price: 15999.00,
      imageUrl: 'https://res.cloudinary.com/duxyyzeyj/image/upload/v1768547143/img-20231224-wa0011-500x500_tremyc.jpg',
      category: 'Lehenga',
      sizes: ['S', 'M', 'L', 'XL', 'XXL'],
      colors: ['Red', 'Pink', 'Maroon'],
    ),
    Product(
      id: 'p3',
      name: 'Designer Anarkali Kurti',
      description: 'Elegant designer anarkali kurti for festive occasions',
      price: 2499.00,
      imageUrl: 'https://res.cloudinary.com/duxyyzeyj/image/upload/v1768547248/2_17a2f8cc-0003-46dd-9078-f9bfbfc3702d_mpqdey.jpg',
      category: 'Kurtis',
      sizes: ['S', 'M', 'L', 'XL', 'XXL'],
      colors: ['Blue', 'Green', 'Pink'],
    ),
    Product(
      id: 'p4',
      name: 'Kundan Necklace Set',
      description: 'Traditional kundan necklace with earrings',
      price: 3499.00,
      imageUrl: 'https://res.cloudinary.com/duxyyzeyj/image/upload/v1768550176/IMG_20240216_152829_253_2_v1wqma.jpg',
      category: 'Jewellery',
      sizes: ['One Size'],
      colors: ['Gold'],
    ),
  ];

  static List<Product> newArrivals = [
    Product(
      id: 'p5',
      name: 'Chanderi Cotton Saree',
      description: 'Lightweight chanderi cotton saree perfect for summer',
      price: 1999.00,
      imageUrl: 'https://res.cloudinary.com/duxyyzeyj/image/upload/v1768550552/PINK-682x1024_wfxyfu.jpg',
      category: 'Sarees',
      sizes: ['Free Size'],
      colors: ['Blue', 'Green', 'Pink'],
    ),
    Product(
      id: 'p6',
      name: 'Party Wear Lehenga',
      description: 'Designer party wear lehenga with mirror work',
      price: 8999.00,
      imageUrl: 'https://res.cloudinary.com/duxyyzeyj/image/upload/v1768550660/1010297_purple-1-Copy-600x840_fcyjbh.jpg',
      category: 'Lehenga',
      sizes: ['S', 'M', 'L', 'XL'],
      colors: ['Navy Blue', 'Wine', 'Emerald'],
    ),
    Product(
      id: 'p7',
      name: 'Straight Cut Kurti',
      description: 'Comfortable straight cut kurti for daily wear',
      price: 899.00,
      imageUrl: 'https://res.cloudinary.com/duxyyzeyj/image/upload/v1768550789/A1467664_1_8eb4d737-08e2-4eb5-9dcf-fce089eee6ab_miamwi.jpg',
      category: 'Kurtis',
      sizes: ['S', 'M', 'L', 'XL', 'XXL'],
      colors: ['White', 'Black', 'Beige'],
    ),
    Product(
      id: 'p8',
      name: 'Temple Jewellery Set',
      description: 'South Indian temple jewellery set',
      price: 2999.00,
      imageUrl: 'https://res.cloudinary.com/duxyyzeyj/image/upload/v1768550928/GoldenNirmalaBridalTempleJewellerySet-NewArrival_1_ikerga.jpg',
      category: 'Jewellery',
      sizes: ['One Size'],
      colors: ['Gold'],
    ),
  ];

  static List<Product> bestSellers = [
    Product(
      id: 'p9',
      name: 'Kanjivaram Silk Saree',
      description: 'Pure kanjivaram silk saree with traditional motifs',
      price: 12999.00,
      imageUrl:
          'https://www.houseofmasaba.com/cdn/shop/files/Masaba100410copy.jpg?v=1720173528',
      category: 'Sarees',
      sizes: ['Free Size'],
      colors: ['Purple', 'Green', 'Red'],
    ),
    Product(
      id: 'p10',
      name: 'Sangeet Lehenga',
      description: 'Heavy embroidered lehenga for sangeet ceremony',
      price: 18999.00,
      imageUrl: 'https://images.unsplash.com/photo-1600180758890-6b94519a8ba6',
      category: 'Lehenga',
      sizes: ['S', 'M', 'L', 'XL'],
      colors: ['Pink', 'Peach', 'Mint'],
    ),
    Product(
      id: 'p11',
      name: 'A-Line Kurti with Palazzo',
      description: 'Trendy A-line kurti with matching palazzo',
      price: 1599.00,
      imageUrl: 'https://images.unsplash.com/photo-1618354691373-9db97b9c2c5e',
      category: 'Kurtis',
      sizes: ['S', 'M', 'L', 'XL'],
      colors: ['Yellow', 'Pink', 'Blue'],
    ),
    Product(
      id: 'p12',
      name: 'Polki Diamond Necklace',
      description: 'Elegant polki diamond necklace for weddings',
      price: 25999.00,
      imageUrl: 'https://images.unsplash.com/photo-1606760227091-3dd870d97f1d',
      category: 'Jewellery',
      sizes: ['One Size'],
      colors: ['Gold', 'Rose Gold'],
    ),
  ];

  static List<String> navItems = [
    'HOME',
    'SAREES',
    'LEHENGA',
    'KURTIS',
    'JEWELLERY',
  ];

  static List<Map<String, dynamic>> bannerOffers = [
    {
      'title': 'Festive Sale',
      'subtitle': 'Flat 50% OFF on Sarees',
      'image': 'https://res.cloudinary.com/duxyyzeyj/image/upload/v1768551450/WhatsApp_Image_2025-10-22_at_11.41.04_AM_bab7hf.jpg',
    },
    {
      'title': 'Wedding Collection',
      'subtitle': 'New Bridal Lehenga Arrivals',
      'image': 'https://res.cloudinary.com/duxyyzeyj/image/upload/v1768551615/0010216_gulzeb_800_nhxx6w.jpg',
    },
    {
      'title': 'Designer Kurtis',
      'subtitle': 'Starting at ₹799',
      'image': 'https://res.cloudinary.com/duxyyzeyj/image/upload/v1768552022/2041_grande_xjymi8.jpg',
    },
  ];

  static List<Map<String, String>> testimonials = [
    {
      'name': 'Priya Sharma',
      'review': 'Amazing collection! The saree quality is outstanding.',
      'rating': '5',
    },
    {
      'name': 'Anjali Verma',
      'review': 'Beautiful lehenga for my wedding. Highly recommended!',
      'rating': '5',
    },
    {
      'name': 'Neha Patel',
      'review': 'Great variety of kurtis at affordable prices.',
      'rating': '4',
    },
  ];

  static List<Product> springCollection = [
    Product(
      id: 'p13',
      name: 'Floral Spring Dress',
      description: 'Delicate floral pattern perfect for spring',
      price: 89.99,
      imageUrl:
          'https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=300&h=400&fit=crop',
      category: 'Dresses',
      sizes: ['XS', 'S', 'M', 'L', 'XL'],
      colors: ['Cream', 'Pink', 'Green'],
    ),
    Product(
      id: 'p14',
      name: 'Emerald Wrap Dress',
      description: 'Sophisticated emerald wrap dress',
      price: 129.99,
      imageUrl:
          'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=300&h=400&fit=crop',
      category: 'Dresses',
      sizes: ['XS', 'S', 'M', 'L'],
      colors: ['Emerald'],
    ),
    Product(
      id: 'p15',
      name: 'Pink Floral Midi',
      description: 'Elegant pink floral midi dress',
      price: 99.99,
      imageUrl:
          'https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=300&h=400&fit=crop',
      category: 'Dresses',
      sizes: ['S', 'M', 'L', 'XL'],
      colors: ['Pink'],
    ),
    Product(
      id: 'p16',
      name: 'Classic Red Dress',
      description: 'Timeless red fit and flare dress',
      price: 119.99,
      imageUrl:
          'https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=300&h=400&fit=crop',
      category: 'Dresses',
      sizes: ['XS', 'S', 'M', 'L', 'XL'],
      colors: ['Red'],
    ),
    Product(
      id: 'p17',
      name: 'Yellow Blazer Set',
      description: 'Professional yellow blazer ensemble',
      price: 159.99,
      imageUrl:
          'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=300&h=400&fit=crop',
      category: 'Formal',
      sizes: ['S', 'M', 'L'],
      colors: ['Yellow'],
    ),
  ];
  static List<Map<String, dynamic>> bannerOffer = [
  {
    'title': 'Elegant Sarees',
    'subtitle': 'Festive Collection',
    'image': 'https://example.com/saree.jpg',
    'productId': 'p1', // 🔥 ADD THIS
  },
  {
    'title': 'Designer Lehenga',
    'subtitle': 'Wedding Special',
    'image': 'https://example.com/lehenga.jpg',
    'productId': 'p2',
  },
];
}



















