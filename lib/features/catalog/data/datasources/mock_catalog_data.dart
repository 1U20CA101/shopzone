import 'package:material_ui/material_ui.dart';

import '../../domain/models/product.dart';
import '../../domain/models/product_category.dart';
import '../../domain/models/product_review.dart';

/// Reference date used to derive product creation dates in the mock dataset.
final DateTime _mockReferenceDate = DateTime.utc(2026, 12, 27);

String _img(String id, [int width = 900]) =>
    'https://images.unsplash.com/photo-$id'
    '?auto=format&fit=crop&w=$width&q=75';

/// Shop departments served by the mock catalog.
final List<ProductCategory> mockCatalogCategories = <ProductCategory>[
  ProductCategory(
    id: 'electronics',
    name: 'Electronics',
    tagline: 'Headphones, speakers, cameras and streaming gear',
    icon: Icons.devices_outlined,
    imageUrl: _img('1505740420928-5e560c06d30e', 1200),
  ),
  ProductCategory(
    id: 'computers',
    name: 'Computers',
    tagline: 'Laptops, monitors, keyboards and accessories',
    icon: Icons.computer_outlined,
    imageUrl: _img('1496181133206-80ce9b88a853', 1200),
  ),
  ProductCategory(
    id: 'mobiles',
    name: 'Mobiles',
    tagline: 'Smartphones, smartwatches, chargers and cases',
    icon: Icons.smartphone_outlined,
    imageUrl: _img('1511707171634-5f897ff02aa9', 1200),
  ),
  ProductCategory(
    id: 'fashion',
    name: 'Fashion',
    tagline: 'Shoes, apparel, bags and accessories',
    icon: Icons.checkroom_outlined,
    imageUrl: _img('1542291026-7eec264c27ff', 1200),
  ),
  ProductCategory(
    id: 'home-kitchen',
    name: 'Home & Kitchen',
    tagline: 'Coffee, cookware, lighting and bedding',
    icon: Icons.weekend_outlined,
    imageUrl: _img('1616486338812-3dadae4b4ace', 1200),
  ),
  ProductCategory(
    id: 'beauty',
    name: 'Beauty & Care',
    tagline: 'Skincare, makeup, fragrance and bath',
    icon: Icons.spa_outlined,
    imageUrl: _img('1541643600914-78b084683601', 1200),
  ),
  ProductCategory(
    id: 'sports',
    name: 'Sports & Outdoors',
    tagline: 'Fitness, yoga, cycling and hydration',
    icon: Icons.sports_basketball_outlined,
    imageUrl: _img('1601925260368-ae2f83cf8b7f', 1200),
  ),
  ProductCategory(
    id: 'toys',
    name: 'Toys & Games',
    tagline: 'Building sets, puzzles, board games and plush',
    icon: Icons.toys_outlined,
    imageUrl: _img('1587654780291-39c9404d746b', 1200),
  ),
  ProductCategory(
    id: 'books',
    name: 'Books',
    tagline: 'Fiction, cookbooks, design and self-care',
    icon: Icons.menu_book_outlined,
    imageUrl: _img('1512820790803-83ca734da794', 1200),
  ),
  ProductCategory(
    id: 'grocery',
    name: 'Grocery',
    tagline: 'Coffee, pantry staples, tea and fresh produce',
    icon: Icons.local_grocery_store_outlined,
    imageUrl: _img('1542838132-92c53300491e', 1200),
  ),
];

const List<String> _authors = <String>[
  'Priya S.',
  'Daniel K.',
  'Mei L.',
  'Jordan T.',
  'Aisha R.',
  'Lucas M.',
  'Sofia G.',
  'Ethan W.',
  'Nadia H.',
  'Owen B.',
];

const List<String> _reviewTitles = <String>[
  'Exceeded my expectations',
  'Great value for the price',
  'Solid everyday pick',
  'Would buy again',
  'Impressed so far',
  'Does exactly what it promises',
];

const List<String> _reviewBodies = <String>[
  'Arrived quickly and well packaged. The quality feels a step above what I '
      'expected at this price.',
  'I have been using it daily for a few weeks and it has held up great. Easy '
      'to recommend.',
  'Does what the listing says. Setup was simple and the finish looks premium '
      'in person.',
  'Bought it during a sale and it was worth every cent. Already thinking about '
      'a second one as a gift.',
  'Really happy with this purchase. Shipping was fast and the product matches '
      'the photos.',
];

int _seedOf(String value) {
  int hash = 11;
  for (final int unit in value.codeUnits) {
    hash = (hash * 33 + unit) & 0x7fffffff;
  }
  return hash;
}

List<ProductReview> _reviewsFor(Product product, int rating) {
  final int seed = _seedOf(product.id);
  final int count = 2 + seed % 2;
  return <ProductReview>[
    for (int i = 0; i < count; i++)
      ProductReview(
        id: '${product.id}-r${i + 1}',
        author: _authors[(seed + i * 3) % _authors.length],
        rating: i == 0
            ? rating.clamp(3, 5)
            : (rating.round() - (i == 2 ? 1 : 0)).clamp(3, 5),
        title: _reviewTitles[(seed + i * 5) % _reviewTitles.length],
        body: _reviewBodies[(seed + i * 2) % _reviewBodies.length],
        date: DateTime.utc(
          2025,
          4,
          1,
        ).add(Duration(days: (seed + i * 47) % 560)),
      ),
  ];
}

Product _product({
  required String id,
  required String title,
  required String brand,
  required String category,
  required String categoryName,
  required String subcategory,
  required String imageIds,
  required double price,
  double? listPrice,
  required double rating,
  required int reviews,
  required int stock,
  required int sold,
  required int daysAgo,
  required List<String> tags,
  required String description,
  List<String>? features,
  Map<String, String>? specs,
}) {
  final Product product = Product(
    id: id,
    title: title,
    brand: brand,
    categoryId: category,
    subcategory: subcategory,
    description: description,
    features:
        features ??
        <String>[
          'Premium $subcategory from $brand, designed for everyday use.',
          'Backed by independent lab testing for consistent quality.',
          'Includes a 2-year limited warranty and friendly support.',
          'Ships in recyclable packaging with no plastic fillers.',
        ],
    price: price,
    listPrice: listPrice,
    rating: rating,
    reviewCount: reviews,
    imageUrls: imageIds
        .split(',')
        .map((String imageId) => _img(imageId.trim()))
        .toList(growable: false),
    stock: stock,
    createdAt: _mockReferenceDate.subtract(Duration(days: daysAgo)),
    soldCount: sold,
    tags: tags,
    specs:
        specs ??
        <String, String>{
          'Brand': brand,
          'Department': categoryName,
          'Category': subcategory,
          'Model': id.toUpperCase(),
          'Warranty': '2-year limited',
          'Ships from': 'ShopZone fulfillment center',
        },
  );
  return Product(
    id: product.id,
    title: product.title,
    brand: product.brand,
    categoryId: product.categoryId,
    subcategory: product.subcategory,
    description: product.description,
    features: product.features,
    price: product.price,
    listPrice: product.listPrice,
    rating: product.rating,
    reviewCount: product.reviewCount,
    imageUrls: product.imageUrls,
    stock: product.stock,
    createdAt: product.createdAt,
    soldCount: product.soldCount,
    tags: product.tags,
    specs: product.specs,
    reviews: _reviewsFor(product, (product.rating * 2).round()),
  );
}

/// Full mock product catalog: 60 products across the ten departments.
final List<Product> mockCatalogProducts = <Product>[
  // ---------------------------------------------------------------- Electronics
  _product(
    id: 'sonicwave-h700-headphones',
    title: 'SonicWave H700 Active Noise Cancelling Wireless Headphones',
    brand: 'SonicWave',
    category: 'electronics',
    categoryName: 'Electronics',
    subcategory: 'Headphones',
    imageIds:
        '1505740420928-5e560c06d30e, 1484704849700-f032a568e944, '
        '1583394838336-acd977736f90',
    price: 149.99,
    listPrice: 229.99,
    rating: 4.7,
    reviews: 2841,
    stock: 38,
    sold: 5200,
    daysAgo: 12,
    tags: <String>['over-ear', 'bluetooth', 'anc', 'travel', 'wireless'],
    description:
        'Silence the commute with adaptive noise cancellation, 40-hour battery '
        'life and memory-foam earcups tuned for long listening sessions.',
    features: <String>[
      'Adaptive hybrid ANC blocks up to 95% of ambient noise.',
      '40-hour battery with 10-minute quick charge for 5 hours of playback.',
      'Multipoint Bluetooth 5.3 pairs two devices at once.',
      'Memory-foam earcups with breathable knit covers.',
      'Folds flat into the included travel case.',
    ],
    specs: <String, String>{
      'Brand': 'SonicWave',
      'Model': 'H700',
      'Type': 'Over-ear wireless',
      'Battery life': 'Up to 40 hours',
      'Noise cancellation': 'Hybrid active',
      'Connectivity': 'Bluetooth 5.3, USB-C, 3.5 mm',
      'Weight': '254 g',
    },
  ),
  _product(
    id: 'sonicwave-buds-air-2',
    title: 'SonicWave Buds Air 2 True Wireless Earbuds with Charging Case',
    brand: 'SonicWave',
    category: 'electronics',
    categoryName: 'Electronics',
    subcategory: 'Earbuds',
    imageIds:
        '1590658268037-6bf12165a8df, 1606220588913-b3aacb4d2f46, '
        '1505740420928-5e560c06d30e',
    price: 59.99,
    listPrice: 89.99,
    rating: 4.5,
    reviews: 4120,
    stock: 120,
    sold: 9800,
    daysAgo: 3,
    tags: <String>[
      'earbuds',
      'bluetooth',
      'wireless',
      'sport',
      'charging case',
    ],
    description:
        'Pocket-sized earbuds with punchy sound, IPX5 sweat resistance and a '
        'compact case that adds three extra charges.',
    features: <String>[
      '8 hours of playback per charge, 32 hours with the case.',
      'IPX5 water resistance for workouts and rainy days.',
      'Touch controls for music, calls and voice assistant.',
    ],
  ),
  _product(
    id: 'lumen-stream-4k-stick',
    title: 'Lumen Stream 4K Streaming Stick with Voice Remote',
    brand: 'Lumen',
    category: 'electronics',
    categoryName: 'Electronics',
    subcategory: 'Streaming Devices',
    imageIds:
        '1593359677879-a4bb92f829d1, 1461151304267-38535e780c79, '
        '1546435770-a3e426bf472b',
    price: 34.99,
    listPrice: 49.99,
    rating: 4.4,
    reviews: 1890,
    stock: 200,
    sold: 7600,
    daysAgo: 20,
    tags: <String>['tv', '4k', 'streaming', 'hdmi', 'remote'],
    description:
        'Turn any TV with an HDMI port into a 4K streaming hub with voice '
        'search across your favourite apps.',
    features: <String>[
      'Streams in 4K HDR at up to 60 frames per second.',
      'Voice remote with dedicated app shortcuts and TV controls.',
      'Dual-band Wi-Fi 6 for fewer buffering pauses.',
    ],
  ),
  _product(
    id: 'vertex-m24-camera-kit',
    title: 'Vertex M24 24MP Mirrorless Camera with 15-45mm Lens Kit',
    brand: 'Vertex',
    category: 'electronics',
    categoryName: 'Electronics',
    subcategory: 'Cameras',
    imageIds:
        '1516035069371-29a1b244cc32, 1502920917128-1aa500764cbd, '
        '1523275335684-37898b6baf30',
    price: 649.00,
    listPrice: 799.00,
    rating: 4.8,
    reviews: 642,
    stock: 4,
    sold: 910,
    daysAgo: 35,
    tags: <String>['camera', 'mirrorless', '4k video', 'photography', 'lens'],
    description:
        'A lightweight mirrorless body with a 24MP sensor, 4K video and '
        'in-body stabilisation for sharp handheld shots.',
    features: <String>[
      '24.2MP APS-C sensor with 425-point hybrid autofocus.',
      '4K/30p video with a flip-out touchscreen.',
      '5-axis in-body image stabilisation.',
      'Includes 15-45mm kit lens, battery and strap.',
    ],
  ),
  _product(
    id: 'orbit-mini-speaker',
    title: 'Orbit Mini Portable Bluetooth Speaker, Waterproof IP67',
    brand: 'Orbit',
    category: 'electronics',
    categoryName: 'Electronics',
    subcategory: 'Speakers',
    imageIds:
        '1608043152269-423dbba4e7e1, 1545454675-3531b543be5d, '
        '1484704849700-f032a568e944',
    price: 39.99,
    listPrice: 59.99,
    rating: 4.3,
    reviews: 2310,
    stock: 75,
    sold: 6100,
    daysAgo: 40,
    tags: <String>['speaker', 'bluetooth', 'portable', 'waterproof', 'party'],
    description:
        'Big room-filling sound from a speaker that clips onto a backpack and '
        'shrugs off rain, dust and pool splashes.',
    features: <String>[
      '360-degree driver with passive bass radiator.',
      'IP67 dust and waterproof rating with a floating shell.',
      '14-hour battery and stereo pairing with a second Orbit speaker.',
    ],
  ),
  _product(
    id: 'vertex-action-cam-5k',
    title: 'Vertex Action Cam 5K with Dual Displays and Stabilisation',
    brand: 'Vertex',
    category: 'electronics',
    categoryName: 'Electronics',
    subcategory: 'Cameras',
    imageIds:
        '1502920917128-1aa500764cbd, 1516035069371-29a1b244cc32, '
        '1505740420928-5e560c06d30e',
    price: 129.99,
    listPrice: 179.99,
    rating: 4.2,
    reviews: 388,
    stock: 0,
    sold: 420,
    daysAgo: 55,
    tags: <String>['action camera', '5k', 'underwater', 'vlogging', 'sports'],
    description:
        'A rugged action camera with horizon levelling, a front selfie screen '
        'and a 40-metre waterproof case for every adventure.',
    features: <String>[
      '5K/30fps and 4K/60fps video with electronic stabilisation.',
      'Waterproof to 40 m with the included housing.',
      'Removable 1,350mAh battery and dual microSD support.',
    ],
  ),
  // ------------------------------------------------------------------ Computers
  _product(
    id: 'aerobook-14-ultrabook',
    title: 'AeroBook 14 Ultrabook, 16GB RAM, 512GB SSD, 14" 2.2K Display',
    brand: 'AeroBook',
    category: 'computers',
    categoryName: 'Computers',
    subcategory: 'Laptops',
    imageIds:
        '1496181133206-80ce9b88a853, 1517336714731-489689fd1ca8, '
        '1498050108023-c5249f4df085',
    price: 899.00,
    listPrice: 1099.00,
    rating: 4.6,
    reviews: 1284,
    stock: 22,
    sold: 2100,
    daysAgo: 8,
    tags: <String>['laptop', 'ultrabook', 'ssd', 'work from home', 'students'],
    description:
        'A thin aluminium laptop that lasts a full workday, with a bright 2.2K '
        'display and a comfortable backlit keyboard.',
    features: <String>[
      '14-inch 2.2K IPS display with 100% sRGB coverage.',
      '16GB LPDDR5 memory and 512GB NVMe solid-state drive.',
      'Up to 14 hours of battery life with 65W USB-C fast charging.',
      'Weight starts at 1.29 kg with an aluminium chassis.',
      'Wi-Fi 6E, Bluetooth 5.2, two USB-C ports and HDMI 2.1.',
    ],
    specs: <String, String>{
      'Brand': 'AeroBook',
      'Series': 'Aero 14',
      'Display': '14" 2.2K IPS, 300 nits',
      'Processor': '8-core, 4.8 GHz turbo',
      'Memory': '16 GB LPDDR5',
      'Storage': '512 GB NVMe SSD',
      'Battery': 'Up to 14 hours',
      'Weight': '1.29 kg',
    },
  ),
  _product(
    id: 'aerobook-pro-16',
    title: 'AeroBook Pro 16 Creator Laptop, 32GB RAM, 1TB SSD, RTX Graphics',
    brand: 'AeroBook',
    category: 'computers',
    categoryName: 'Computers',
    subcategory: 'Laptops',
    imageIds:
        '1498050108023-c5249f4df085, 1517336714731-489689fd1ca8, '
        '1496181133206-80ce9b88a853',
    price: 1449.00,
    listPrice: 1699.00,
    rating: 4.8,
    reviews: 531,
    stock: 9,
    sold: 780,
    daysAgo: 18,
    tags: <String>['laptop', 'creator', 'video editing', 'gaming', '16 inch'],
    description:
        'A desktop-class workhorse for editing, rendering and development, '
        'with a colour-calibrated 16-inch mini-LED screen.',
    features: <String>[
      '16-inch 3K mini-LED display at 165 Hz, factory colour calibrated.',
      '32GB dual-channel memory and 1TB PCIe 4.0 SSD.',
      'Discrete graphics with 8GB of dedicated video memory.',
      'Dual-fan vapour chamber cooling keeps sustained performance high.',
    ],
  ),
  _product(
    id: 'keyforge-k87-keyboard',
    title: 'KeyForge K87 Hot-Swappable Mechanical Keyboard, Tactile Switches',
    brand: 'KeyForge',
    category: 'computers',
    categoryName: 'Computers',
    subcategory: 'Keyboards',
    imageIds:
        '1587829741301-dc798b83add3, 1541140532154-b024d705b90a, '
        '1587202372775-e229f172b9d7',
    price: 89.99,
    listPrice: 119.99,
    rating: 4.7,
    reviews: 3410,
    stock: 64,
    sold: 8900,
    daysAgo: 25,
    tags: <String>['keyboard', 'mechanical', 'rgb', 'wireless', 'hot swap'],
    description:
        'An 87-key tenkeyless board with pre-lubed tactile switches, sound '
        'dampening foam and tri-mode connectivity.',
    features: <String>[
      'Hot-swappable sockets for 3- and 5-pin switches.',
      'Bluetooth, 2.4 GHz wireless and USB-C wired modes.',
      'Double-shot PBT keycaps and south-facing RGB lighting.',
    ],
  ),
  _product(
    id: 'glide-g3-mouse',
    title: 'Glide G3 Wireless Ergonomic Mouse, 26K DPI Sensor',
    brand: 'Glide',
    category: 'computers',
    categoryName: 'Computers',
    subcategory: 'Mice',
    imageIds:
        '1527814050087-3793815479db, 1615663245857-ac93bb7c39e7, '
        '1587829741301-dc798b83add3',
    price: 29.99,
    listPrice: 39.99,
    rating: 4.5,
    reviews: 2150,
    stock: 150,
    sold: 7300,
    daysAgo: 33,
    tags: <String>['mouse', 'wireless', 'ergonomic', 'gaming', 'usb-c'],
    description:
        'A sculpted right-handed mouse with silent switches, a 70-day battery '
        'and a sensor that tracks smoothly on glass.',
    features: <String>[
      '26,000 DPI optical sensor with on-the-fly sensitivity presets.',
      'Rechargeable battery lasts up to 70 days per charge.',
      'Whisper-quiet switches rated for 50 million clicks.',
    ],
  ),
  _product(
    id: 'pixelview-27-monitor',
    title: 'PixelView 27" QHD IPS Monitor, 165Hz, 1ms, Height Adjustable',
    brand: 'PixelView',
    category: 'computers',
    categoryName: 'Computers',
    subcategory: 'Monitors',
    imageIds:
        '1527443224154-c4a3942d3acf, 1593640408182-31c70c8268f5, '
        '1585790050230-5dd28404ccb9',
    price: 279.99,
    rating: 4.6,
    reviews: 912,
    stock: 17,
    sold: 1900,
    daysAgo: 14,
    tags: <String>['monitor', 'qhd', '165hz', 'ips', 'gaming', '27 inch'],
    description:
        'A fast QHD IPS panel that balances work and play, with slim bezels, '
        'eye-care modes and a fully adjustable stand.',
    features: <String>[
      '27-inch 2560 x 1440 IPS panel at 165 Hz with 1ms response.',
      '98% DCI-P3 colour coverage with factory calibration.',
      'DisplayPort 1.4 and dual HDMI 2.0 inputs.',
      'Height, tilt, swivel and pivot adjustment with VESA mount.',
    ],
  ),
  _product(
    id: 'aeropad-11-tablet',
    title:
        'AeroPad 11 Tablet, 128GB Wi-Fi, 11" 120Hz Display with Stylus Support',
    brand: 'AeroBook',
    category: 'computers',
    categoryName: 'Computers',
    subcategory: 'Tablets',
    imageIds:
        '1544244015-0df4b3ffc6b0, 1585790050230-5dd28404ccb9, '
        '1541877944-ac82a091518a',
    price: 329.00,
    listPrice: 399.00,
    rating: 4.4,
    reviews: 1760,
    stock: 45,
    sold: 3300,
    daysAgo: 48,
    tags: <String>['tablet', 'android', 'stylus', '120hz', 'streaming'],
    description:
        'A thin all-metal tablet with quad speakers and a 120Hz screen made for '
        'streaming, reading and sketching.',
    features: <String>[
      '11-inch 2.5K 120 Hz display with stylus support.',
      '128 GB storage expandable up to 1 TB with microSD.',
      '10,000 mAh battery with up to 12 hours of video playback.',
    ],
  ),
  // --------------------------------------------------------------------- Mobiles
  _product(
    id: 'nimbus-x9-5g',
    title: 'Nimbus X9 5G Smartphone, 256GB, 6.7" 120Hz AMOLED, Triple Camera',
    brand: 'Nimbus',
    category: 'mobiles',
    categoryName: 'Mobiles',
    subcategory: 'Smartphones',
    imageIds:
        '1511707171634-5f897ff02aa9, 1592750475338-74b7b21085ab, '
        '1580910051074-3eb694886505',
    price: 699.99,
    listPrice: 849.99,
    rating: 4.7,
    reviews: 3020,
    stock: 31,
    sold: 4700,
    daysAgo: 6,
    tags: <String>['smartphone', '5g', 'android', 'amoled', 'camera'],
    description:
        'A flagship-class phone with a 50MP main camera, all-day battery and '
        'blazing-fast 5G in a slim matte frame.',
    features: <String>[
      '6.7-inch 120 Hz AMOLED display, 2,600 nits peak brightness.',
      '50 MP main, 12 MP ultrawide and 8 MP telephoto cameras.',
      '5,000 mAh battery with 67W fast charging.',
      '256 GB storage and 12 GB memory; IP68 water resistance.',
    ],
    specs: <String, String>{
      'Brand': 'Nimbus',
      'Model': 'X9 5G',
      'Display': '6.7" AMOLED, 120 Hz',
      'Storage': '256 GB',
      'Memory': '12 GB',
      'Battery': '5,000 mAh, 67W charging',
      'Camera': '50 MP triple rear, 16 MP front',
      'Network': '5G dual SIM',
    },
  ),
  _product(
    id: 'nimbus-x9-lite-5g',
    title: 'Nimbus X9 Lite 5G Smartphone, 128GB, 6.6" 90Hz Display',
    brand: 'Nimbus',
    category: 'mobiles',
    categoryName: 'Mobiles',
    subcategory: 'Smartphones',
    imageIds:
        '1592750475338-74b7b21085ab, 1567581935884-3349723552ca, '
        '1511707171634-5f897ff02aa9',
    price: 399.99,
    listPrice: 479.99,
    rating: 4.5,
    reviews: 1140,
    stock: 58,
    sold: 2400,
    daysAgo: 27,
    tags: <String>['smartphone', '5g', 'budget', 'android', 'big battery'],
    description:
        'The essentials done well: a smooth 90Hz screen, a two-day battery and '
        '5G speeds without the flagship price.',
    features: <String>[
      '6.6-inch 90 Hz display with 1,000 nits peak brightness.',
      '5,500 mAh battery with 33W fast charging.',
      '128 GB storage expandable with microSD.',
    ],
  ),
  _product(
    id: 'volt-20000-power-bank',
    title: 'Volt 20,000mAh Fast-Charge Power Bank with 65W USB-C Output',
    brand: 'Volt',
    category: 'mobiles',
    categoryName: 'Mobiles',
    subcategory: 'Power Banks',
    imageIds:
        '1601784551446-20c9e07cdbdb, 1541877944-ac82a091518a, '
        '1580910051074-3eb694886505',
    price: 35.99,
    listPrice: 49.99,
    rating: 4.6,
    reviews: 5230,
    stock: 240,
    sold: 12400,
    daysAgo: 16,
    tags: <String>['power bank', 'portable charger', 'usb-c', '65w', 'travel'],
    description:
        'Charge a laptop, tablet and phone at once from a pocketable battery '
        'with a clear digital power display.',
    features: <String>[
      '20,000 mAh capacity charges most phones four to five times.',
      '65W USB-C Power Delivery output charges laptops at full speed.',
      'Three ports and a digital display showing remaining charge.',
    ],
  ),
  _product(
    id: 'volt-65w-gan-charger',
    title: 'Volt 65W GaN 3-Port Wall Charger, Foldable Plug',
    brand: 'Volt',
    category: 'mobiles',
    categoryName: 'Mobiles',
    subcategory: 'Chargers',
    imageIds:
        '1580910051074-3eb694886505, 1511707171634-5f897ff02aa9, '
        '1601784551446-20c9e07cdbdb',
    price: 27.99,
    rating: 4.7,
    reviews: 2810,
    stock: 180,
    sold: 6800,
    daysAgo: 22,
    tags: <String>['charger', 'gan', 'usb-c', '65w', 'travel'],
    description:
        'One compact charger for phone, tablet and laptop, built with '
        'cool-running gallium nitride technology.',
    features: <String>[
      '65W total output across two USB-C ports and one USB-A port.',
      'GaN design is 40% smaller than standard laptop chargers.',
      'Foldable prongs and over-current protection.',
    ],
  ),
  _product(
    id: 'nimbus-shield-case',
    title: 'Nimbus Shield Magnetic Phone Case with Stand, Shockproof',
    brand: 'Nimbus',
    category: 'mobiles',
    categoryName: 'Mobiles',
    subcategory: 'Cases',
    imageIds:
        '1541877944-ac82a091518a, 1601784551446-20c9e07cdbdb, '
        '1567581935884-3349723552ca',
    price: 19.99,
    listPrice: 29.99,
    rating: 4.3,
    reviews: 890,
    stock: 310,
    sold: 3900,
    daysAgo: 38,
    tags: <String>[
      'phone case',
      'magnetic',
      'stand',
      'protective',
      'accessory',
    ],
    description:
        'A slim protective case with a fold-out stand and a magnet array that '
        'aligns with wireless chargers and mounts.',
    features: <String>[
      'Passes 2-metre drop tests with reinforced air corners.',
      'Built-in magnetic ring for chargers, wallets and car mounts.',
      'Adjustable kickstand doubles as a finger grip.',
    ],
  ),
  _product(
    id: 'nimbus-watch-s2',
    title: 'Nimbus Watch S2 Smartwatch with GPS, AMOLED Display, 5ATM',
    brand: 'Nimbus',
    category: 'mobiles',
    categoryName: 'Mobiles',
    subcategory: 'Smartwatches',
    imageIds:
        '1523275335684-37898b6baf30, 1508685096489-7aacd43bd3b1, '
        '1546868871-7041f2a55e12',
    price: 179.99,
    listPrice: 229.99,
    rating: 4.4,
    reviews: 1450,
    stock: 12,
    sold: 1600,
    daysAgo: 44,
    tags: <String>['smartwatch', 'fitness', 'gps', 'heart rate', 'waterproof'],
    description:
        'Track runs, sleep and recovery with a bright AMOLED watch that lasts '
        'up to ten days between charges.',
    features: <String>[
      'Built-in dual-band GPS for accurate route tracking.',
      '24/7 heart-rate, blood-oxygen and sleep monitoring.',
      '5ATM water resistance and 100+ workout modes.',
      'Up to 10 days of battery life in typical use.',
    ],
  ),
  // --------------------------------------------------------------------- Fashion
  _product(
    id: 'kestrel-everywhere-running-shoes',
    title: 'Kestrel Everywhere Running Shoes with Responsive Cushioning',
    brand: 'Kestrel',
    category: 'fashion',
    categoryName: 'Fashion',
    subcategory: 'Shoes',
    imageIds:
        '1542291026-7eec264c27ff, 1549298916-b41d501d3772, '
        '1461896836934-ffe607ba8211',
    price: 74.99,
    listPrice: 109.99,
    rating: 4.6,
    reviews: 4320,
    stock: 82,
    sold: 9200,
    daysAgo: 5,
    tags: <String>['shoes', 'running', 'sneakers', 'sport', 'lightweight'],
    description:
        'A daily trainer that balances soft landings with a snappy toe-off, '
        'built on a breathable engineered mesh upper.',
    features: <String>[
      'Responsive foam midsole absorbs impact on hard roads.',
      'Engineered mesh upper keeps feet cool on long runs.',
      'High-abrasion rubber outsole for grip in wet weather.',
      'Removable cushioned insole; standard and wide fits.',
    ],
  ),
  _product(
    id: 'kestrel-court-classic-sneakers',
    title: 'Kestrel Court Classic Sneakers, Everyday Low-Top Trainers',
    brand: 'Kestrel',
    category: 'fashion',
    categoryName: 'Fashion',
    subcategory: 'Shoes',
    imageIds:
        '1549298916-b41d501d3772, 1542291026-7eec264c27ff, '
        '1521572163474-6864f9cf17ab',
    price: 59.99,
    listPrice: 79.99,
    rating: 4.4,
    reviews: 1890,
    stock: 110,
    sold: 4100,
    daysAgo: 21,
    tags: <String>['sneakers', 'casual', 'shoes', 'white', 'court'],
    description:
        'Clean, minimal trainers that pair with anything, made from durable '
        'faux leather with a cushioned collar.',
    features: <String>[
      'Durable wipe-clean upper with stitched overlays.',
      'Padded tongue and collar for all-day comfort.',
      'Vulcanised rubber sole with classic herringbone tread.',
    ],
  ),
  _product(
    id: 'loom-cotton-tee-3pack',
    title: 'Loom & Co. Everyday Cotton Crew Tee, 3-Pack, Regular Fit',
    brand: 'Loom & Co.',
    category: 'fashion',
    categoryName: 'Fashion',
    subcategory: 'Tops',
    imageIds:
        '1521572163474-6864f9cf17ab, 1596755094514-f87e34085b2c, '
        '1542272604-787c3835535d',
    price: 24.99,
    listPrice: 34.99,
    rating: 4.3,
    reviews: 2650,
    stock: 400,
    sold: 8100,
    daysAgo: 10,
    tags: <String>['t-shirt', 'tee', 'cotton', 'basics', 'multi-pack'],
    description:
        'Soft combed-cotton tees with a relaxed fit and reinforced collars '
        'that keep their shape wash after wash.',
    features: <String>[
      '100% combed ring-spun cotton, 180 gsm.',
      'Pre-shrunk fabric with taped neck and shoulders.',
      'Three colours: black, white and heather grey.',
    ],
  ),
  _product(
    id: 'northline-trail-backpack',
    title: 'Northline Trail 22L Everyday Backpack with Padded Laptop Sleeve',
    brand: 'Northline',
    category: 'fashion',
    categoryName: 'Fashion',
    subcategory: 'Bags',
    imageIds:
        '1553062407-98eeb64c6a62, 1548036328-c9fa89d128fa, '
        '1551028719-00167b16eac5',
    price: 44.99,
    rating: 4.5,
    reviews: 1720,
    stock: 96,
    sold: 3600,
    daysAgo: 15,
    tags: <String>['backpack', 'bag', 'laptop', 'travel', 'water resistant'],
    description:
        'A go-anywhere daypack with a dedicated 16-inch laptop sleeve, quick '
        'access pockets and a water-repellent finish.',
    features: <String>[
      'Fits laptops up to 16 inches in a padded suspended sleeve.',
      'Water-repellent recycled fabric with YKK zippers.',
      'Side bottle pockets and a hidden anti-theft back pocket.',
    ],
  ),
  _product(
    id: 'northline-windbreaker',
    title: 'Northline Hooded Windbreaker Jacket, Packable, Water Resistant',
    brand: 'Northline',
    category: 'fashion',
    categoryName: 'Fashion',
    subcategory: 'Outerwear',
    imageIds:
        '1551028719-00167b16eac5, 1542272604-787c3835535d, '
        '1596755094514-f87e34085b2c',
    price: 89.99,
    listPrice: 129.99,
    rating: 4.7,
    reviews: 1120,
    stock: 36,
    sold: 2500,
    daysAgo: 13,
    tags: <String>['jacket', 'windbreaker', 'hooded', 'rain', 'outdoor'],
    description:
        'A featherweight shell that blocks wind and light rain, then packs '
        'into its own pocket for travel days.',
    features: <String>[
      'Wind-resistant ripstop shell with DWR water-repellent coating.',
      'Adjustable hood, hem and cuffs seal out the weather.',
      'Packs into the zippered chest pocket.',
    ],
  ),
  _product(
    id: 'harbor-polarized-sunglasses',
    title: 'Harbor Polarized Aviator Sunglasses with UV400 Protection',
    brand: 'Harbor',
    category: 'fashion',
    categoryName: 'Fashion',
    subcategory: 'Accessories',
    imageIds:
        '1572635196237-14b3f281503f, 1511499767150-a48a237f0083, '
        '1524592094714-0f0654e20314',
    price: 29.99,
    listPrice: 49.99,
    rating: 4.4,
    reviews: 1970,
    stock: 140,
    sold: 4400,
    daysAgo: 32,
    tags: <String>['sunglasses', 'polarized', 'aviator', 'uv400', 'summer'],
    description:
        'Classic aviators with glare-cutting polarized lenses and a lightweight '
        'metal frame that stays comfortable all day.',
    features: <String>[
      'Polarized lenses block 100% of UVA and UVB rays.',
      'Lightweight alloy frame with adjustable silicone nose pads.',
      'Includes hard case, microfiber cloth and pouch.',
    ],
  ),
  // -------------------------------------------------------------- Home & Kitchen
  _product(
    id: 'brewcraft-pour-over-set',
    title: 'BrewCraft Pour-Over Coffee Maker Set with Borosilicate Carafe',
    brand: 'BrewCraft',
    category: 'home-kitchen',
    categoryName: 'Home & Kitchen',
    subcategory: 'Coffee',
    imageIds:
        '1495474472287-4d71bcdd2085, 1517668808822-9ebb02f2a0e6, '
        '1447933601403-0c6688de566e',
    price: 39.99,
    listPrice: 54.99,
    rating: 4.7,
    reviews: 3210,
    stock: 90,
    sold: 7200,
    daysAgo: 9,
    tags: <String>['coffee', 'pour over', 'brewer', 'carafe', 'kitchen'],
    description:
        'Brew café-quality filter coffee at home with a reusable stainless '
        'filter, glass carafe and walnut collar.',
    features: <String>[
      '600 ml borosilicate glass carafe with heat-safe collar.',
      'Reusable laser-etched stainless steel filter saves paper.',
      'Dripper, carafe and scoop are dishwasher safe.',
    ],
  ),
  _product(
    id: 'brewcraft-espresso-machine',
    title: 'BrewCraft Countertop Espresso Machine with Milk Frother, 15 Bar',
    brand: 'BrewCraft',
    category: 'home-kitchen',
    categoryName: 'Home & Kitchen',
    subcategory: 'Coffee',
    imageIds:
        '1517668808822-9ebb02f2a0e6, 1495474472287-4d71bcdd2085, '
        '1556910103-1c02745aae4d',
    price: 249.00,
    listPrice: 329.00,
    rating: 4.5,
    reviews: 870,
    stock: 14,
    sold: 1300,
    daysAgo: 24,
    tags: <String>[
      'espresso',
      'coffee machine',
      'latte',
      'cappuccino',
      'milk frother',
    ],
    description:
        'Pull rich espresso shots and steam silky microfoam with a compact '
        'machine that heats up in under 40 seconds.',
    features: <String>[
      '15-bar Italian pump with thermoblock fast heating.',
      'Professional steam wand for latte and cappuccino.',
      'Removable 1.5 L water tank and cup warmer tray.',
    ],
  ),
  _product(
    id: 'blendpro-countertop-blender',
    title: 'BlendPro 1000W Countertop Blender with 1.8L Tritan Jar',
    brand: 'BlendPro',
    category: 'home-kitchen',
    categoryName: 'Home & Kitchen',
    subcategory: 'Appliances',
    imageIds:
        '1570222094114-d054a817e56b, 1556910103-1c02745aae4d, '
        '1585515320310-259814833e62',
    price: 79.99,
    listPrice: 109.99,
    rating: 4.4,
    reviews: 2150,
    stock: 42,
    sold: 5100,
    daysAgo: 17,
    tags: <String>['blender', 'smoothie', 'kitchen', 'appliance', 'ice crush'],
    description:
        'Crush ice, blend smoothies and purée soups in seconds with a '
        'shatter-resistant jar and six stainless steel blades.',
    features: <String>[
      '1000W motor with pulse and three speed settings.',
      '1.8 L BPA-free Tritan jar with pouring spout.',
      'Blades and jar are dishwasher safe.',
    ],
  ),
  _product(
    id: 'hearth-ceramic-table-lamp',
    title: 'Hearth Glow Ceramic Table Lamp with Linen Shade, Warm LED Bulb',
    brand: 'Hearth',
    category: 'home-kitchen',
    categoryName: 'Home & Kitchen',
    subcategory: 'Lighting',
    imageIds:
        '1507473885765-e6ed057f782c, 1513506003901-1e6a229e2d15, '
        '1524758631624-e2822e304c36',
    price: 49.99,
    rating: 4.6,
    reviews: 690,
    stock: 60,
    sold: 1400,
    daysAgo: 30,
    tags: <String>['lamp', 'lighting', 'bedside', 'living room', 'ceramic'],
    description:
        'A hand-glazed ceramic lamp that casts a soft, warm glow on bedside '
        'tables, consoles and reading nooks.',
    features: <String>[
      'Hand-glazed ceramic base with natural linen shade.',
      'Includes a dimmable warm-white LED bulb.',
      'Inline rocker switch on a 1.6 m braided cord.',
    ],
  ),
  _product(
    id: 'cloudrest-sheet-set',
    title: 'CloudRest Microfiber Sheet Set, Queen, Deep Pocket, 4 Pieces',
    brand: 'CloudRest',
    category: 'home-kitchen',
    categoryName: 'Home & Kitchen',
    subcategory: 'Bedding',
    imageIds:
        '1522771739844-6a9f6d5f14af, 1616486338812-3dadae4b4ace, '
        '1524758631624-e2822e304c36',
    price: 34.99,
    listPrice: 49.99,
    rating: 4.5,
    reviews: 4380,
    stock: 130,
    sold: 9600,
    daysAgo: 11,
    tags: <String>['sheets', 'bedding', 'queen', 'bed', 'soft'],
    description:
        'Brushed microfiber sheets that feel like cotton, resist wrinkles and '
        'fit mattresses up to 40 cm deep.',
    features: <String>[
      'Includes flat sheet, fitted sheet and two pillowcases.',
      'Brushed for softness and fade-resistant after 50 washes.',
      'Deep pockets with all-around elastic for a snug fit.',
    ],
  ),
  _product(
    id: 'chefline-cookware-set',
    title: 'ChefLine Nonstick Cookware 8-Piece Set, Induction Compatible',
    brand: 'ChefLine',
    category: 'home-kitchen',
    categoryName: 'Home & Kitchen',
    subcategory: 'Cookware',
    imageIds:
        '1556910103-1c02745aae4d, 1584990347449-a2d4c2c9b1e5, '
        '1570222094114-d054a817e56b',
    price: 129.99,
    listPrice: 179.99,
    rating: 4.3,
    reviews: 1540,
    stock: 20,
    sold: 2900,
    daysAgo: 37,
    tags: <String>['cookware', 'pots', 'pans', 'kitchen', 'induction'],
    description:
        'A complete everyday set with a ceramic nonstick coating, riveted '
        'stay-cool handles and tempered glass lids.',
    features: <String>[
      'Fry pans, saucepans and stockpot with three glass lids.',
      'PFAS-free ceramic coating releases food with little oil.',
      'Works on induction, gas, electric and ceramic hobs.',
    ],
  ),
  // ---------------------------------------------------------------------- Beauty
  _product(
    id: 'bloom-eau-de-parfum',
    title: 'Bloom Eau de Parfum 50ml, Bergamot, Jasmine and Warm Amber',
    brand: 'Bloom',
    category: 'beauty',
    categoryName: 'Beauty & Care',
    subcategory: 'Fragrance',
    imageIds:
        '1541643600914-78b084683601, 1596462502278-27bfdc403348, '
        '1522335789203-aabd1fc54bc9',
    price: 68.00,
    listPrice: 92.00,
    rating: 4.7,
    reviews: 1890,
    stock: 48,
    sold: 3600,
    daysAgo: 15,
    tags: <String>['perfume', 'fragrance', 'eau de parfum', 'floral', 'gift'],
    description:
        'A long-lasting floral amber scent that opens bright and settles '
        'warm and softly spiced.',
    features: <String>[
      'Top notes of bergamot and pink pepper.',
      'Heart of jasmine and peony, base of amber and cedar.',
      'Eight-hour wear in a recyclable glass bottle.',
    ],
  ),
  _product(
    id: 'velvet-matte-lip-trio',
    title: 'Velvet Matte Lipstick Trio, Long-Wear Shades, Cruelty Free',
    brand: 'Velvet',
    category: 'beauty',
    categoryName: 'Beauty & Care',
    subcategory: 'Makeup',
    imageIds:
        '1586495777744-4413f21062fa, 1522335789203-aabd1fc54bc9, '
        '1596462502278-27bfdc403348',
    price: 24.99,
    listPrice: 34.99,
    rating: 4.4,
    reviews: 2670,
    stock: 210,
    sold: 7900,
    daysAgo: 7,
    tags: <String>['lipstick', 'makeup', 'matte', 'lip', 'gift set'],
    description:
        'Three velvety shades that glide on creamy and set to a weightless '
        'matte finish that lasts through coffee breaks.',
    features: <String>[
      'Shades: Rosewood, Terracotta and Classic Red.',
      'Enriched with vitamin E and jojoba oil.',
      'Cruelty free and packaged without plastic windows.',
    ],
  ),
  _product(
    id: 'pure-ritual-vitamin-c-serum',
    title:
        'Pure Ritual Vitamin C Brightening Serum, 30ml, with Hyaluronic Acid',
    brand: 'Pure Ritual',
    category: 'beauty',
    categoryName: 'Beauty & Care',
    subcategory: 'Skincare',
    imageIds:
        '1620916566398-39f1143ab7be, 1556228720-195a672e8a03, '
        '1608248543803-ba4f8c70ae0b',
    price: 32.99,
    listPrice: 44.99,
    rating: 4.6,
    reviews: 3890,
    stock: 160,
    sold: 10200,
    daysAgo: 4,
    tags: <String>['serum', 'skincare', 'vitamin c', 'brightening', 'face'],
    description:
        'A lightweight daily serum that targets dullness and dark spots while '
        'hyaluronic acid keeps skin plump and hydrated.',
    features: <String>[
      '10% stabilised vitamin C with 1% hyaluronic acid.',
      'Fragrance-free, silicone-free and non-comedogenic.',
      'Dropper bottle protects the formula from light and air.',
    ],
  ),
  _product(
    id: 'pure-ritual-day-cream',
    title: 'Pure Ritual Hydrating Day Cream with Ceramides, 50ml',
    brand: 'Pure Ritual',
    category: 'beauty',
    categoryName: 'Beauty & Care',
    subcategory: 'Skincare',
    imageIds:
        '1556228720-195a672e8a03, 1571781926291-c477ebfd024b, '
        '1620916566398-39f1143ab7be',
    price: 27.99,
    rating: 4.5,
    reviews: 1240,
    stock: 86,
    sold: 2500,
    daysAgo: 26,
    tags: <String>['moisturizer', 'cream', 'skincare', 'dry skin', 'day cream'],
    description:
        'A cushiony moisturiser with ceramides and squalane that strengthens '
        'the skin barrier and sits well under makeup.',
    features: <String>[
      '72-hour hydration with ceramides and squalane.',
      'Lightweight texture absorbs without a greasy finish.',
      'Dermatologist tested and suitable for sensitive skin.',
    ],
  ),
  _product(
    id: 'glow-studio-eyeshadow-palette',
    title: 'Glow Studio 12-Shade Eyeshadow Palette, Matte and Shimmer Finishes',
    brand: 'Glow Studio',
    category: 'beauty',
    categoryName: 'Beauty & Care',
    subcategory: 'Makeup',
    imageIds:
        '1596462502278-27bfdc403348, 1522335789203-aabd1fc54bc9, '
        '1586495777744-4413f21062fa',
    price: 22.99,
    listPrice: 29.99,
    rating: 4.3,
    reviews: 910,
    stock: 74,
    sold: 2100,
    daysAgo: 42,
    tags: <String>['eyeshadow', 'palette', 'makeup', 'neutral', 'shimmer'],
    description:
        'Twelve blendable neutrals, warm bronzes and cool taupes in buttery '
        'matte and foil-like shimmer finishes.',
    features: <String>[
      'Highly pigmented talc-free formula with minimal fallout.',
      'Mirror included in a slim magnetic palette.',
      'Vegan and cruelty free.',
    ],
  ),
  _product(
    id: 'bloom-body-mist-duo',
    title: 'Bloom Body Mist Duo, Vanilla Orchid and Sea Salt, 2 x 236ml',
    brand: 'Bloom',
    category: 'beauty',
    categoryName: 'Beauty & Care',
    subcategory: 'Bath & Body',
    imageIds:
        '1608248543803-ba4f8c70ae0b, 1571781926291-c477ebfd024b, '
        '1541643600914-78b084683601',
    price: 19.99,
    listPrice: 26.00,
    rating: 4.2,
    reviews: 530,
    stock: 190,
    sold: 1200,
    daysAgo: 52,
    tags: <String>['body mist', 'fragrance', 'body spray', 'gift set', 'bath'],
    description:
        'Two light, layerable body mists that refresh skin after a shower or '
        'the gym without overwhelming the senses.',
    features: <String>[
      'Vanilla Orchid is warm and sweet; Sea Salt is crisp and clean.',
      'Aloe and glycerin leave skin feeling soft.',
      'Fine mist spray in recyclable aluminium bottles.',
    ],
  ),
  // ---------------------------------------------------------------------- Sports
  _product(
    id: 'peakform-pro-yoga-mat',
    title: 'PeakForm Pro Yoga Mat 6mm, Non-Slip, with Carrying Strap',
    brand: 'PeakForm',
    category: 'sports',
    categoryName: 'Sports & Outdoors',
    subcategory: 'Yoga',
    imageIds:
        '1601925260368-ae2f83cf8b7f, 1544367567-0f2fcb009e0b, '
        '1571019613454-1cb2f99b2d8b',
    price: 34.99,
    listPrice: 49.99,
    rating: 4.6,
    reviews: 2140,
    stock: 105,
    sold: 5200,
    daysAgo: 9,
    tags: <String>['yoga mat', 'yoga', 'pilates', 'fitness', 'non slip'],
    description:
        'A cushioned, grippy mat that stays put during hot yoga and floor '
        'workouts, with alignment lines to perfect your form.',
    features: <String>[
      '6 mm high-density cushion protects knees and wrists.',
      'Moisture-wicking top layer grips better as you sweat.',
      'Alignment lines and free carrying strap included.',
    ],
  ),
  _product(
    id: 'peakform-adjustable-dumbbells',
    title: 'PeakForm Adjustable Dumbbell Set (Pair), 2.5 to 24kg Each',
    brand: 'PeakForm',
    category: 'sports',
    categoryName: 'Sports & Outdoors',
    subcategory: 'Strength',
    imageIds:
        '1517836357463-d25dfeac3438, 1571019613454-1cb2f99b2d8b, '
        '1570222094114-d054a817e56b',
    price: 119.99,
    listPrice: 159.99,
    rating: 4.7,
    reviews: 1620,
    stock: 18,
    sold: 2700,
    daysAgo: 19,
    tags: <String>[
      'dumbbells',
      'weights',
      'strength',
      'home gym',
      'adjustable',
    ],
    description:
        'Replace fifteen pairs of dumbbells with one quick-turn dial that '
        'adjusts each weight from 2.5 to 24 kg.',
    features: <String>[
      'Twelve weight settings per dumbbell with a secure locking dial.',
      'Compact tray stores neatly under a bench or desk.',
      'Knurled steel handles with comfortable grip.',
    ],
  ),
  _product(
    id: 'hydropeak-bottle-32oz',
    title: 'HydroPeak Insulated Water Bottle 32oz, Stainless Steel, Leakproof',
    brand: 'HydroPeak',
    category: 'sports',
    categoryName: 'Sports & Outdoors',
    subcategory: 'Hydration',
    imageIds:
        '1602143407151-7111542de6e8, 1517836357463-d25dfeac3438, '
        '1544367567-0f2fcb009e0b',
    price: 21.99,
    listPrice: 29.99,
    rating: 4.5,
    reviews: 5410,
    stock: 260,
    sold: 11800,
    daysAgo: 6,
    tags: <String>[
      'water bottle',
      'insulated',
      'hydration',
      'gym',
      'stainless steel',
    ],
    description:
        'Double-wall vacuum insulation keeps drinks cold for 24 hours or hot '
        'for 12, with a leakproof chug lid.',
    features: <String>[
      'Keeps drinks cold for 24 hours and hot for 12 hours.',
      'Food-grade 18/8 stainless steel with powder-coated finish.',
      'Leakproof lid with carry loop; fits standard cup holders.',
    ],
  ),
  _product(
    id: 'stride-running-socks-6pack',
    title:
        'Stride Performance Running Socks, 6-Pack, Cushioned, Moisture Wicking',
    brand: 'Stride',
    category: 'sports',
    categoryName: 'Sports & Outdoors',
    subcategory: 'Apparel',
    imageIds:
        '1461896836934-ffe607ba8211, 1542291026-7eec264c27ff, '
        '1549298916-b41d501d3772',
    price: 16.99,
    listPrice: 22.99,
    rating: 4.4,
    reviews: 1320,
    stock: 340,
    sold: 4600,
    daysAgo: 28,
    tags: <String>['socks', 'running', 'sport', 'cushioned', 'multi-pack'],
    description:
        'Cushioned, breathable socks with arch compression that stay put '
        'through long runs and gym sessions.',
    features: <String>[
      'Targeted cushioning under the heel and forefoot.',
      'Moisture-wicking blend with mesh ventilation zones.',
      'Seamless toe and reinforced heel for blister-free wear.',
    ],
  ),
  _product(
    id: 'aerospin-cycling-helmet',
    title: 'AeroSpin Cycling Helmet with Rear Light, Adjustable Fit, 18 Vents',
    brand: 'AeroSpin',
    category: 'sports',
    categoryName: 'Sports & Outdoors',
    subcategory: 'Cycling',
    imageIds:
        '1517649763962-0c623066013b, 1530541930197-16ac917b0b0e, '
        '1461896836934-ffe607ba8211',
    price: 54.99,
    listPrice: 74.99,
    rating: 4.3,
    reviews: 640,
    stock: 33,
    sold: 980,
    daysAgo: 34,
    tags: <String>['helmet', 'cycling', 'bike', 'safety', 'light'],
    description:
        'A lightweight in-mould helmet with deep airflow channels and an '
        'integrated rear light for evening rides.',
    features: <String>[
      '18 wind-tunnel-tuned vents keep your head cool.',
      'Integrated USB-rechargeable rear light with three modes.',
      'Dial retention system adjusts to any head shape.',
    ],
  ),
  _product(
    id: 'peakform-resistance-bands',
    title:
        'PeakForm Resistance Bands Set (5-Pack) with Door Anchor and Handles',
    brand: 'PeakForm',
    category: 'sports',
    categoryName: 'Sports & Outdoors',
    subcategory: 'Strength',
    imageIds:
        '1571019613454-1cb2f99b2d8b, 1544367567-0f2fcb009e0b, '
        '1517836357463-d25dfeac3438',
    price: 18.99,
    listPrice: 27.99,
    rating: 4.5,
    reviews: 2890,
    stock: 220,
    sold: 6400,
    daysAgo: 41,
    tags: <String>[
      'resistance bands',
      'home gym',
      'workout',
      'strength',
      'travel',
    ],
    description:
        'Five colour-coded bands from light to extra heavy, packed with handles '
        'and a door anchor for a full-body workout anywhere.',
    features: <String>[
      'Snap-resistant natural latex in five resistance levels.',
      'Foam handles, ankle straps, door anchor and carry bag included.',
      'Free online workout guide with 30 exercises.',
    ],
  ),
  // ------------------------------------------------------------------------ Toys
  _product(
    id: 'playloop-building-blocks-500',
    title: 'PlayLoop 500-Piece Building Blocks Creative Set, Ages 4+',
    brand: 'PlayLoop',
    category: 'toys',
    categoryName: 'Toys & Games',
    subcategory: 'Building Sets',
    imageIds:
        '1587654780291-39c9404d746b, 1558060370-d644479cb6f7, '
        '1596461404969-9ae70f2830c1',
    price: 39.99,
    listPrice: 54.99,
    rating: 4.8,
    reviews: 3120,
    stock: 120,
    sold: 8100,
    daysAgo: 8,
    tags: <String>[
      'building blocks',
      'lego compatible',
      'stem',
      'kids',
      'creative',
    ],
    description:
        'An open-ended tub of bricks, wheels, windows and figures that sparks '
        'hours of screen-free building for ages four and up.',
    features: <String>[
      '500 pieces in 12 colours, compatible with major brick brands.',
      'Sturdy storage tub with sorting tray and idea booklet.',
      'Made from BPA-free, phthalate-free plastic.',
    ],
  ),
  _product(
    id: 'playloop-wooden-world-map',
    title: 'PlayLoop Wooden World Map Puzzle, 60 Pieces, Ages 3+',
    brand: 'PlayLoop',
    category: 'toys',
    categoryName: 'Toys & Games',
    subcategory: 'Puzzles',
    imageIds:
        '1558060370-d644479cb6f7, 1596461404969-9ae70f2830c1, '
        '1566576912321-d58ddd7a6088',
    price: 24.99,
    listPrice: 32.99,
    rating: 4.5,
    reviews: 870,
    stock: 85,
    sold: 1900,
    daysAgo: 23,
    tags: <String>['puzzle', 'wooden', 'world map', 'kids', 'geography'],
    description:
        'Chunky wooden puzzle pieces shaped like countries help little ones '
        'learn continents and landmarks by name.',
    features: <String>[
      '60 chunky pieces sized for small hands.',
      'Non-toxic water-based paint on sustainable rubberwood.',
      'Printed continent guide on the board for early learning.',
    ],
  ),
  _product(
    id: 'brightmind-coding-robot',
    title: 'BrightMind Junior Coding Robot Kit with App and 12 Missions',
    brand: 'BrightMind',
    category: 'toys',
    categoryName: 'Toys & Games',
    subcategory: 'STEM Toys',
    imageIds:
        '1566576912321-d58ddd7a6088, 1596461404969-9ae70f2830c1, '
        '1587654780291-39c9404d746b',
    price: 59.99,
    listPrice: 79.99,
    rating: 4.6,
    reviews: 540,
    stock: 26,
    sold: 1100,
    daysAgo: 16,
    tags: <String>['robot', 'coding', 'stem', 'kids', 'educational'],
    description:
        'A friendly build-it-yourself robot that teaches sequencing and loops '
        'through twelve hands-on missions.',
    features: <String>[
      'Snap-together body builds in under 20 minutes.',
      'Visual block coding app with 12 guided missions.',
      'Rechargeable battery with two hours of play per charge.',
    ],
  ),
  _product(
    id: 'gamenight-strategy-board-game',
    title: 'GameNight Strategy Board Game, 2-4 Players, Ages 10+, 60 Min',
    brand: 'GameNight',
    category: 'toys',
    categoryName: 'Toys & Games',
    subcategory: 'Board Games',
    imageIds:
        '1610890716171-6b1bb98ffd09, 1587654780291-39c9404d746b, '
        '1558060370-d644479cb6f7',
    price: 34.99,
    listPrice: 44.99,
    rating: 4.7,
    reviews: 2180,
    stock: 70,
    sold: 4700,
    daysAgo: 13,
    tags: <String>['board game', 'strategy', 'family', 'party', 'gift'],
    description:
        'Trade, explore and outwit your rivals in a beautifully illustrated '
        'strategy game that plays in about an hour.',
    features: <String>[
      '2-4 players, ages 10 and up, 45-60 minutes per game.',
      'Double-sided board and 140 illustrated cards.',
      'Variable player powers keep every game different.',
    ],
  ),
  _product(
    id: 'cuddle-plush-teddy-18',
    title:
        'Cuddle & Co. Plush Teddy Bear 18 inch, Ultra Soft, Machine Washable',
    brand: 'Cuddle & Co.',
    category: 'toys',
    categoryName: 'Toys & Games',
    subcategory: 'Plush',
    imageIds:
        '1515488042361-ee00e0ddd4e4, 1558060370-d644479cb6f7, '
        '1596461404969-9ae70f2830c1',
    price: 19.99,
    listPrice: 26.99,
    rating: 4.8,
    reviews: 4390,
    stock: 190,
    sold: 9700,
    daysAgo: 30,
    tags: <String>['teddy bear', 'plush', 'stuffed animal', 'gift', 'kids'],
    description:
        'A huggable 18-inch bear made from velvety recycled plush with '
        'embroidered eyes safe for all ages.',
    features: <String>[
      '18-inch sitting height, suitable from birth.',
      'Machine washable on a gentle cycle.',
      'Made with recycled polyester fill and plush.',
    ],
  ),
  _product(
    id: 'gamenight-family-trivia',
    title: 'GameNight Family Trivia Party Game, 1,200 Questions, Ages 8+',
    brand: 'GameNight',
    category: 'toys',
    categoryName: 'Toys & Games',
    subcategory: 'Board Games',
    imageIds:
        '1610890716171-6b1bb98ffd09, 1596461404969-9ae70f2830c1, '
        '1587654780291-39c9404d746b',
    price: 27.99,
    listPrice: 39.99,
    rating: 4.4,
    reviews: 1290,
    stock: 64,
    sold: 2800,
    daysAgo: 47,
    tags: <String>[
      'trivia',
      'party game',
      'family game night',
      'board game',
      'gift',
    ],
    description:
        'Fast-paced family trivia with questions for every age, played in '
        'teams in about 30 minutes.',
    features: <String>[
      '1,200 questions across six categories.',
      'Junior and expert levels let everyone join in.',
      '30-minute games for 2-12 players in teams.',
    ],
  ),
  // ----------------------------------------------------------------------- Books
  _product(
    id: 'quiet-algorithm-hardcover',
    title: 'The Quiet Algorithm: How Everyday Software Shapes Our Choices (Hardcover)',
    brand: 'Northstar Press',
    category: 'books',
    categoryName: 'Books',
    subcategory: 'Technology',
    imageIds:
        '1544947950-fa07a98d237f, 1512820790803-83ca734da794, '
        '1543002588-bfa74002ed7e',
    price: 21.49,
    rating: 4.7,
    reviews: 1540,
    stock: 62,
    sold: 3900,
    daysAgo: 10,
    tags: <String>['book', 'technology', 'nonfiction', 'hardcover', 'design'],
    description:
        'A clear-eyed tour of the hidden systems that recommend, rank and sort '
        'our daily lives, and how to use them wisely.',
    features: <String>[
      '336 pages of accessible, research-backed storytelling.',
      'Includes notes, further reading and a reader guide.',
      'Hardcover with jacket; also available as an e-book.',
    ],
    specs: <String, String>{
      'Publisher': 'Northstar Press',
      'Format': 'Hardcover',
      'Pages': '336',
      'Language': 'English',
      'Dimensions': '15.2 x 3.1 x 22.9 cm',
    },
  ),
  _product(
    id: 'atlas-of-small-wonders',
    title: 'Atlas of Small Wonders: 100 Places Worth the Detour (Hardcover)',
    brand: 'Northstar Press',
    category: 'books',
    categoryName: 'Books',
    subcategory: 'Travel',
    imageIds:
        '1532012197267-da84d127e765, 1495446815901-a7297e633e8d, '
        '1512820790803-83ca734da794',
    price: 28.99,
    listPrice: 38.00,
    rating: 4.8,
    reviews: 870,
    stock: 41,
    sold: 1900,
    daysAgo: 18,
    tags: <String>[
      'book',
      'travel',
      'coffee table',
      'photography',
      'hardcover',
    ],
    description:
        'A richly photographed collection of quiet, overlooked destinations '
        'across six continents, from hot springs to hidden libraries.',
    features: <String>[
      '288 pages with 180 full-colour photographs and maps.',
      'Practical visiting notes for every location.',
      'Oversized hardcover that looks at home on any coffee table.',
    ],
  ),
  _product(
    id: 'home-cooks-table',
    title: "The Home Cook's Table: 120 Weeknight Recipes for Busy People (Hardcover)",
    brand: 'Meadowlark Books',
    category: 'books',
    categoryName: 'Books',
    subcategory: 'Cooking',
    imageIds:
        '1497633762265-9d179a990aa6, 1543002588-bfa74002ed7e, '
        '1495446815901-a7297e633e8d',
    price: 24.99,
    listPrice: 35.00,
    rating: 4.6,
    reviews: 1120,
    stock: 54,
    sold: 2300,
    daysAgo: 21,
    tags: <String>['cookbook', 'recipes', 'cooking', 'food', 'kitchen'],
    description:
        'Weeknight-friendly recipes built around pantry staples, one-pan '
        'methods and leftovers you will actually look forward to.',
    features: <String>[
      '120 tested recipes with 60 step-by-step photos.',
      'Vegetarian, quick-fix and batch-cook chapters.',
      'Lay-flat binding keeps pages open on the counter.',
    ],
  ),
  _product(
    id: 'midnight-in-the-archive',
    title: 'Midnight in the Archive: A Mystery Novel (Paperback)',
    brand: 'Meadowlark Books',
    category: 'books',
    categoryName: 'Books',
    subcategory: 'Fiction',
    imageIds:
        '1512820790803-83ca734da794, 1544947950-fa07a98d237f, '
        '1532012197267-da84d127e765',
    price: 14.99,
    listPrice: 19.99,
    rating: 4.4,
    reviews: 2650,
    stock: 130,
    sold: 6200,
    daysAgo: 5,
    tags: <String>['novel', 'mystery', 'fiction', 'paperback', 'thriller'],
    description:
        'A night archivist uncovers a letter that should not exist, and a '
        'century-old disappearance that is not as cold as it seems.',
    features: <String>[
      '384-page page-turner in a collectible matte cover.',
      'First book in the Archive Mysteries series.',
      'Includes a reading group discussion guide.',
    ],
  ),
  _product(
    id: 'foundations-modern-design',
    title:
        'Foundations of Modern Design: Objects, Spaces and Systems (Hardcover)',
    brand: 'Northstar Press',
    category: 'books',
    categoryName: 'Books',
    subcategory: 'Design',
    imageIds:
        '1543002588-bfa74002ed7e, 1532012197267-da84d127e765, '
        '1497633762265-9d179a990aa6',
    price: 32.50,
    rating: 4.5,
    reviews: 430,
    stock: 28,
    sold: 760,
    daysAgo: 36,
    tags: <String>['design', 'architecture', 'art', 'book', 'reference'],
    description:
        'An illustrated survey of the people and ideas that shaped modern '
        'furniture, graphics and everyday objects.',
    features: <String>[
      '240 pages with 150 archival and contemporary images.',
      'Case studies of ten design classics.',
      'Printed on responsibly sourced matte paper.',
    ],
  ),
  _product(
    id: 'mindful-mornings-journal',
    title: 'Mindful Mornings Journal: 90 Days of Gratitude and Intention (Paperback)',
    brand: 'Meadowlark Books',
    category: 'books',
    categoryName: 'Books',
    subcategory: 'Self-Care',
    imageIds:
        '1495446815901-a7297e633e8d, 1497633762265-9d179a990aa6, '
        '1544947950-fa07a98d237f',
    price: 16.99,
    listPrice: 22.99,
    rating: 4.6,
    reviews: 1890,
    stock: 88,
    sold: 4100,
    daysAgo: 40,
    tags: <String>['journal', 'gratitude', 'self care', 'notebook', 'wellness'],
    description:
        'A gentle three-minute morning routine with prompts for gratitude, '
        'priorities and a daily affirmation.',
    features: <String>[
      '90 undated daily spreads with two-page weekly reflections.',
      'Lay-flat binding and thick paper that resists ink bleed.',
      'Pocket-size 13 x 18 cm format for a bedside table.',
    ],
  ),
  // --------------------------------------------------------------------- Grocery
  _product(
    id: 'freshfields-coffee-beans-1kg',
    title:
        'FreshFields Single-Origin Coffee Beans 1kg, Medium Roast, Whole Bean',
    brand: 'FreshFields',
    category: 'grocery',
    categoryName: 'Grocery',
    subcategory: 'Coffee',
    imageIds:
        '1447933601403-0c6688de566e, 1495474472287-4d71bcdd2085, '
        '1517668808822-9ebb02f2a0e6',
    price: 18.99,
    listPrice: 24.99,
    rating: 4.7,
    reviews: 3120,
    stock: 210,
    sold: 8900,
    daysAgo: 4,
    tags: <String>['coffee', 'beans', 'whole bean', 'medium roast', 'grocery'],
    description:
        'Smooth Colombian single-origin beans with notes of caramel, cherry '
        'and cocoa, roasted in small batches every week.',
    features: <String>[
      '100% Arabica beans from a single Colombian cooperative.',
      'Medium roast, whole bean, 1kg resealable bag.',
      'Roasted within 7 days of shipping for peak freshness.',
    ],
    specs: <String, String>{
      'Brand': 'FreshFields',
      'Weight': '1 kg',
      'Roast': 'Medium',
      'Origin': 'Colombia (Huila)',
      'Format': 'Whole bean',
      'Storage': 'Airtight container, cool dry place',
    },
  ),
  _product(
    id: 'freshfields-organic-honey',
    title: 'FreshFields Organic Wildflower Honey 500g, Raw and Unfiltered',
    brand: 'FreshFields',
    category: 'grocery',
    categoryName: 'Grocery',
    subcategory: 'Pantry',
    imageIds:
        '1556679343-c7306c1976bc, 1504674900247-0877df9cc836, '
        '1542838132-92c53300491e',
    price: 12.99,
    listPrice: 16.99,
    rating: 4.6,
    reviews: 1740,
    stock: 180,
    sold: 4300,
    daysAgo: 14,
    tags: <String>['honey', 'organic', 'pantry', 'breakfast', 'sweetener'],
    description:
        'Raw, unfiltered wildflower honey harvested from family-owned apiaries '
        'with a rich, floral finish.',
    features: <String>[
      'Certified organic, raw and never heated.',
      'Glass jar with honey dipper included.',
      '500 g, naturally crystallises over time.',
    ],
  ),
  _product(
    id: 'orchard-select-olive-oil',
    title: 'Orchard Select Extra Virgin Olive Oil 750ml, Cold Pressed, First Harvest',
    brand: 'Orchard Select',
    category: 'grocery',
    categoryName: 'Grocery',
    subcategory: 'Pantry',
    imageIds:
        '1504674900247-0877df9cc836, 1542838132-92c53300491e, '
        '1556679343-c7306c1976bc',
    price: 19.99,
    listPrice: 26.99,
    rating: 4.5,
    reviews: 1320,
    stock: 140,
    sold: 3100,
    daysAgo: 22,
    tags: <String>['olive oil', 'cooking', 'pantry', 'mediterranean', 'salad'],
    description:
        'Peppery, grassy first-harvest oil pressed within six hours of picking '
        'for salads, roasting and dipping.',
    features: <String>[
      'Cold-pressed extra virgin oil with low acidity (0.2%).',
      'Single-estate olives in dark glass to protect freshness.',
      '750 ml bottle with pouring spout.',
    ],
  ),
  _product(
    id: 'harvest-crunch-granola-trio',
    title: 'Harvest Crunch Granola Trio, Honey Almond, Berry and Maple Pecan',
    brand: 'Harvest Crunch',
    category: 'grocery',
    categoryName: 'Grocery',
    subcategory: 'Breakfast',
    imageIds:
        '1600271886742-f049cd451bba, 1490645939329-e84d6a12ddf4, '
        '1504674900247-0877df9cc836',
    price: 14.99,
    listPrice: 19.99,
    rating: 4.4,
    reviews: 980,
    stock: 160,
    sold: 2200,
    daysAgo: 29,
    tags: <String>['granola', 'breakfast', 'cereal', 'snack', 'oats'],
    description:
        'Three crunchy oat clusters baked in small batches with real honey, '
        'nuts and freeze-dried berries.',
    features: <String>[
      'Three 340 g pouches: Honey Almond, Berry, Maple Pecan.',
      'Whole-grain oats and no artificial colours or flavours.',
      'Resealable pouches keep clusters crisp.',
    ],
  ),
  _product(
    id: 'orchard-select-tea-sampler',
    title: 'Orchard Select Herbal Tea Sampler, 40 Bags, 4 Blends',
    brand: 'Orchard Select',
    category: 'grocery',
    categoryName: 'Grocery',
    subcategory: 'Beverages',
    imageIds:
        '1587049352846-4a222e784d38, 1556679343-c7306c1976bc, '
        '1490645939329-e84d6a12ddf4',
    price: 15.99,
    listPrice: 21.99,
    rating: 4.6,
    reviews: 1180,
    stock: 230,
    sold: 2700,
    daysAgo: 33,
    tags: <String>['tea', 'herbal', 'sampler', 'beverage', 'gift'],
    description:
        'A calming sampler of chamomile, peppermint, ginger lemon and '
        'hibiscus berry in plant-based pyramid bags.',
    features: <String>[
      '40 individually wrapped pyramid bags, ten of each blend.',
      'Whole-leaf herbs and flowers, caffeine free.',
      'Compostable plant-based tea bags.',
    ],
  ),
  _product(
    id: 'freshfields-veggie-box',
    title: 'FreshFields Seasonal Veggie Box, 8kg Mixed Fresh Produce',
    brand: 'FreshFields',
    category: 'grocery',
    categoryName: 'Grocery',
    subcategory: 'Produce',
    imageIds:
        '1542838132-92c53300491e, 1490645939329-e84d6a12ddf4, '
        '1447933601403-0c6688de566e',
    price: 29.99,
    listPrice: 39.99,
    rating: 4.3,
    reviews: 640,
    stock: 45,
    sold: 1500,
    daysAgo: 2,
    tags: <String>['vegetables', 'produce', 'fresh', 'box', 'healthy'],
    description:
        'A weekly mix of eight to ten seasonal vegetables and herbs, picked at '
        'peak ripeness and delivered chilled.',
    features: <String>[
      'Around 8 kg of seasonal vegetables and fresh herbs.',
      'Locally sourced where possible; packed in a recyclable crate.',
      'Includes a recipe card for the week.',
    ],
  ),
];
