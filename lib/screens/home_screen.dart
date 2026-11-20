import 'package:flutter/material.dart';
import '../data/mock_database.dart';
import '../models/car.dart';
import '../theme/app_theme.dart';
import '../widgets/car_card.dart';
import 'car_detail_screen.dart';
import 'booking_sheet.dart';

class HomeScreen extends StatefulWidget {
  final Function(int targetIndex)? onNavigateTab;

  const HomeScreen({super.key, this.onNavigateTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Search Filters
  String _selectedMake = 'All Makes';
  String _selectedModel = 'All Models';
  String _selectedMinPrice = 'No Min';
  String _selectedMaxPrice = 'No Max';
  String _selectedYear = 'Any Year';
  String _selectedLocation = 'All Locations';
  String _selectedCategory = 'All';
  String _selectedBrand = 'All';

  int _currentSearchTab = 0; // 0: Search Cars, 1: Body Type, 2: Price Range, 3: Advanced
  int _testimonialIndex = 0;

  final List<String> _makes = [
    'All Makes',
    'BMW',
    'Mercedes-Benz',
    'Toyota',
    'Honda',
    'Audi',
    'Lamborghini',
    'Lykan',
    'Bentley',
    'Ford',
  ];

  final List<String> _locations = [
    'All Locations',
    'Padang, Sumatera Barat',
    'New York, NY / Jakarta',
    'Los Angeles, CA / Padang',
    'Chicago, IL / Bukittinggi',
    'Houston, TX / Payakumbuh',
    'Miami, FL / Bali',
  ];

  final List<String> _years = [
    'Any Year',
    '2022',
    '2021',
    '2020',
    '2018',
    '2016',
    '2014',
  ];

  void _navigateToDetail(Car car) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CarDetailScreen(car: car)),
    );
  }

  void _openBooking(Car car) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BookingSheet(car: car),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: TripRentStore.instance,
      builder: (context, _) {
        final store = TripRentStore.instance;
        final allCars = store.cars;

        // Filter cars according to selected filters
        final filteredCars = allCars.where((car) {
          final matchMake = _selectedMake == 'All Makes' ||
              car.brand.toLowerCase() == _selectedMake.toLowerCase() ||
              car.nama.toLowerCase().contains(_selectedMake.toLowerCase());

          final matchCategory = _selectedCategory == 'All' ||
              car.category.toLowerCase() == _selectedCategory.toLowerCase();

          final matchBrand = _selectedBrand == 'All' ||
              car.brand.toLowerCase() == _selectedBrand.toLowerCase();

          final matchYear = _selectedYear == 'Any Year' || car.tahun == _selectedYear;

          final matchLocation = _selectedLocation == 'All Locations' ||
              car.location.toLowerCase().contains(_selectedLocation.toLowerCase());

          return matchMake && matchCategory && matchBrand && matchYear && matchLocation;
        }).toList();

        // Featured cars (top 5 matching the photo)
        final featuredCars = allCars.take(5).toList();

        return Scaffold(
          backgroundColor: AppTheme.background,
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Top App Bar / Header
                _buildTopHeader(store),

                // 2. Hero Section ("Find Your Perfect Car / Drive Your Dreams")
                _buildHeroSection(),

                // 3. Floating Filter Card (Overlapping Search Box)
                Transform.translate(
                  offset: const Offset(0, -28),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _buildSearchFilterCard(),
                  ),
                ),

                // 4. Featured Listings Section
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: _buildFeaturedListings(featuredCars),
                ),

                // 5. Browse by Brand & Browse by Category
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildBrowseSections(store),
                ),
                const SizedBox(height: 36),

                // 6. Why Choose TripRent?
                _buildWhyChooseUs(),
                const SizedBox(height: 36),

                // 7. What Our Customers Say (Testimonials)
                _buildTestimonials(store),
                const SizedBox(height: 36),

                // 8. Financing / Call-To-Action Banner
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildFinancingBanner(),
                ),
                const SizedBox(height: 36),

                // 9. Ready to Get Started? (Contact strip)
                _buildContactStrip(store),

                // 10. Modern Dark Midnight Footer
                _buildFooter(store),
              ],
            ),
          ),
        );
      },
    );
  }

  // 1. Top Header Bar
  Widget _buildTopHeader(TripRentStore store) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 8, 16, 12),
      child: Row(
        children: [
          // Brand Logo: TripRent
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.electric_car_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 8),
              RichText(
                text: const TextSpan(
                  children: [
                    TextSpan(
                      text: 'Trip',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                    TextSpan(
                      text: 'Rent',
                      style: TextStyle(
                        color: AppTheme.primary,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const Spacer(),

          // Favorite Heart Button with badge
          GestureDetector(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Anda memiliki ${store.favoriteCount} mobil di Wishlist/Favorit'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.favorite_border_rounded,
                    color: AppTheme.textSecondary,
                    size: 20,
                  ),
                ),
                if (store.favoriteCount > 0)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppTheme.favoriteRed,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${store.favoriteCount}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),

          // List Your Car / Sewa Sekarang CTA Button
          ElevatedButton(
            onPressed: () {
              widget.onNavigateTab?.call(1); // Fleet tab
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'List Your Car',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // 2. Hero Section
  Widget _buildHeroSection() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 44),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sub-badge: TripRent Luxury
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.stars_rounded, color: AppTheme.primary, size: 14),
                SizedBox(width: 5),
                Text(
                  'TripRent Luxury Fleet & Verified Marketplace',
                  style: TextStyle(
                    color: AppTheme.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Main Hero Title: Find Your Perfect Car / Drive Your Dreams
          RichText(
            text: const TextSpan(
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 30,
                fontWeight: FontWeight.w900,
                height: 1.15,
                letterSpacing: -0.8,
              ),
              children: [
                TextSpan(text: 'Find Your Perfect Car\nDrive Your '),
                TextSpan(
                  text: 'Dreams',
                  style: TextStyle(color: AppTheme.primary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Subtitle
          const Text(
            'Explore thousands of verified cars from trusted sellers. Best prices. Easy financing. Drive with confidence.',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
              height: 1.5,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 20),

          // CTAs: Browse Cars & Sell Your Car
          Row(
            children: [
              ElevatedButton(
                onPressed: () {
                  widget.onNavigateTab?.call(1);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Browse Cars',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: () {
                  _showTitipKendaraanModal();
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.textPrimary,
                  side: const BorderSide(color: AppTheme.cardBorder, width: 1.5),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Sell Your Car',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Hero Skyline & Fleet Visual Banner
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                Image.network(
                  'https://images.unsplash.com/photo-1503376780353-7e6692767b70?auto=format&fit=crop&w=1200&q=80',
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.7),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 14,
                  left: 14,
                  right: 14,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'TripRent Premium Fleet',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                        ),
                        child: const Text(
                          'Verified Ready',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 3 Trust Badges Strip (matching photo)
          Row(
            children: [
              Expanded(
                child: _buildTrustBadge(
                  Icons.directions_car_rounded,
                  '10,000+',
                  'Cars Listed',
                ),
              ),
              Expanded(
                child: _buildTrustBadge(
                  Icons.verified_user_rounded,
                  'Trusted Sellers',
                  'Verified & Reviewed',
                ),
              ),
              Expanded(
                child: _buildTrustBadge(
                  Icons.sell_rounded,
                  'Best Prices',
                  'Market Competitive',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrustBadge(IconData icon, String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: AppTheme.primary, size: 16),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppTheme.textMuted,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  // 3. Search & Filter Card
  Widget _buildSearchFilterCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorder),
        boxShadow: AppTheme.floatingShadow,
      ),
      child: Column(
        children: [
          // Search Tabs
          Container(
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppTheme.cardBorder)),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildSearchTab(0, Icons.search_rounded, 'Search Cars'),
                  _buildSearchTab(1, Icons.directions_car_filled_rounded, 'Body Type'),
                  _buildSearchTab(2, Icons.monetization_on_outlined, 'Price Range'),
                  _buildSearchTab(3, Icons.tune_rounded, 'Advanced Search'),
                ],
              ),
            ),
          ),

          // Filter Controls Grid
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildFilterDropdown(
                        label: 'Make',
                        value: _selectedMake,
                        items: _makes,
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedMake = val);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildFilterDropdown(
                        label: 'Year From',
                        value: _selectedYear,
                        items: _years,
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedYear = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildFilterDropdown(
                        label: 'Location',
                        value: _selectedLocation,
                        items: _locations,
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedLocation = val);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildFilterDropdown(
                        label: 'Category',
                        value: _selectedCategory,
                        items: const ['All', 'Sedan', 'SUV', 'Supercar', 'Coupe', 'Convertible', 'Van'],
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedCategory = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Search Cars Action Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      widget.onNavigateTab?.call(1); // Go to Fleet screen
                    },
                    icon: const Icon(Icons.search_rounded, size: 18),
                    label: const Text(
                      'Search Cars',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchTab(int index, IconData icon, String title) {
    final isActive = _currentSearchTab == index;
    return GestureDetector(
      onTap: () => setState(() => _currentSearchTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isActive ? AppTheme.primary : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: isActive ? AppTheme.primary : AppTheme.textMuted,
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                color: isActive ? AppTheme.primary : AppTheme.textSecondary,
                fontSize: 12,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: AppTheme.surfaceLight,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.cardBorder),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: items.contains(value) ? value : items.first,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppTheme.textSecondary),
              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
              dropdownColor: Colors.white,
              items: items.map((item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(item, maxLines: 1, overflow: TextOverflow.ellipsis),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  // 4. Featured Listings Section
  Widget _buildFeaturedListings(List<Car> cars) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Featured Listings',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
            TextButton(
              onPressed: () {
                widget.onNavigateTab?.call(1);
              },
              child: const Row(
                children: [
                  Text(
                    'View All Vehicles',
                    style: TextStyle(
                      color: AppTheme.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 3),
                  Icon(Icons.arrow_forward_rounded, size: 15, color: AppTheme.primary),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Horizontal Scrolling Featured Cards (Matching Photo)
        SizedBox(
          height: 350,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: cars.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final car = cars[index];
              return CarCard(
                width: 275,
                car: car,
                onTap: () => _navigateToDetail(car),
                onBook: () => _openBooking(car),
              );
            },
          ),
        ),
      ],
    );
  }

  // 5. Browse by Brand & Browse by Category
  Widget _buildBrowseSections(TripRentStore store) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // A. Browse by Brand
        const Text(
          'Browse by Brand',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 14),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: store.brands.map((b) {
              final isSelected = _selectedBrand == b.name;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedBrand = isSelected ? 'All' : b.name;
                    _selectedMake = isSelected ? 'All Makes' : b.name;
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 12),
                  child: Column(
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: isSelected ? AppTheme.primary : Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? AppTheme.primary : AppTheme.cardBorder,
                            width: 1.5,
                          ),
                          boxShadow: AppTheme.cardShadow,
                        ),
                        child: Center(
                          child: Text(
                            b.logoText,
                            style: TextStyle(
                              color: isSelected ? Colors.white : AppTheme.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        b.name,
                        style: TextStyle(
                          color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
                          fontSize: 11,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 24),

        // B. Browse by Category (Blue card matching screenshot)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.bannerBlue,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppTheme.bannerBlue.withValues(alpha: 0.3),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Browse by Category',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 16),

              // Categories Grid Icons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildCategoryPill(Icons.directions_car_rounded, 'Sedan'),
                  _buildCategoryPill(Icons.airport_shuttle_rounded, 'SUV'),
                  _buildCategoryPill(Icons.local_shipping_rounded, 'Truck'),
                  _buildCategoryPill(Icons.sports_motorsports_rounded, 'Supercar'),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildCategoryPill(Icons.speed_rounded, 'Coupe'),
                  _buildCategoryPill(Icons.wb_sunny_rounded, 'Convertible'),
                  _buildCategoryPill(Icons.car_rental_rounded, 'Hatchback'),
                  _buildCategoryPill(Icons.people_rounded, 'Van'),
                ],
              ),
              const SizedBox(height: 18),

              // View All Categories Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    widget.onNavigateTab?.call(1);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white, width: 1.2),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'View All Categories',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryPill(IconData icon, String name) {
    final isSelected = _selectedCategory == name;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = isSelected ? 'All' : name;
        });
        widget.onNavigateTab?.call(1);
      },
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: isSelected ? AppTheme.primary : Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // 6. Why Choose TripRent?
  Widget _buildWhyChooseUs() {
    final items = [
      {
        'icon': Icons.verified_outlined,
        'title': 'Verified Listings',
        'desc': 'All cars are inspected and verified for your peace of mind.',
      },
      {
        'icon': Icons.price_check_rounded,
        'title': 'Best Price Guarantee',
        'desc': 'Get the best value with our market price promise.',
      },
      {
        'icon': Icons.lock_outline_rounded,
        'title': 'Secure Transactions',
        'desc': 'Safe, transparent, and hassle-free booking experience.',
      },
      {
        'icon': Icons.credit_card_rounded,
        'title': 'Easy Financing',
        'desc': 'Flexible options and rental plans tailored to your needs.',
      },
      {
        'icon': Icons.headset_mic_outlined,
        'title': '24/7 Support',
        'desc': 'Our support team is here to help you anytime.',
      },
    ];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 6. Why Buy With TripRent?
          const Text(
            'Why Choose TripRent?',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 18),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: items.map((item) {
                return Container(
                  width: 210,
                  margin: const EdgeInsets.only(right: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(item['icon'] as IconData, color: AppTheme.primary, size: 20),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        item['title'] as String,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item['desc'] as String,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 11,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // 7. What Our Customers Say (Testimonials)
  Widget _buildTestimonials(TripRentStore store) {
    final reviews = store.reviews;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'What Our Customers Say',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 14),
                    onPressed: () {
                      setState(() {
                        if (_testimonialIndex > 0) _testimonialIndex--;
                      });
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                    onPressed: () {
                      setState(() {
                        if (_testimonialIndex < reviews.length - 1) _testimonialIndex++;
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Testimonial Cards List
          SizedBox(
            height: 175,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: reviews.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final r = reviews[index];
                return Container(
                  width: 280,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.cardBorder),
                    boxShadow: AppTheme.cardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 5 Gold Stars
                      Row(
                        children: List.generate(
                          5,
                          (_) => const Icon(Icons.star_rounded, color: AppTheme.starGold, size: 16),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Quote
                      Expanded(
                        child: Text(
                          '"${r.quote}"',
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 11,
                            height: 1.4,
                            fontStyle: FontStyle.italic,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Avatar & Author
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundImage: NetworkImage(r.avatar),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.name,
                                style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                r.location,
                                style: const TextStyle(
                                  color: AppTheme.textMuted,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // 8. Financing / Call-To-Action Banner
  Widget _buildFinancingBanner() {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.bannerPromoGradient,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryDark.withValues(alpha: 0.3),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'FINANCING MADE SIMPLE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Get Behind the\nWheel Today',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Choose from flexible financing and rental options with competitive rates. Pre-qualify in minutes and drive home your perfect car.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () {
                    _showTitipKendaraanModal();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.primaryDark,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Get Pre-Approved',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 9. Contact Strip
  Widget _buildContactStrip(TripRentStore store) {
    final profile = store.companyProfile;
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ready to Get Started?',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Have questions? Our team is here to help you find the perfect car.',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildContactTile(
                  Icons.phone_rounded,
                  'Call Us',
                  profile.noTelp,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildContactTile(
                  Icons.email_outlined,
                  'Email Us',
                  profile.email,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildContactTile(
            Icons.location_on_outlined,
            'Visit Us',
            profile.alamat,
          ),
        ],
      ),
    );
  }

  Widget _buildContactTile(IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primary, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 10. Dark Midnight Footer (Matching Photo)
  Widget _buildFooter(TripRentStore store) {
    final profile = store.companyProfile;
    return Container(
      color: AppTheme.footerBackground,
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo TripRent in Footer
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.electric_car_rounded, color: Colors.white, size: 16),
              ),
              const SizedBox(width: 8),
              RichText(
                text: const TextSpan(
                  children: [
                    TextSpan(
                      text: 'Trip',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    TextSpan(
                      text: 'Rent',
                      style: TextStyle(
                        color: AppTheme.primaryLight,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            profile.metaDeskripsi,
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 11,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),

          // Official Bank Accounts from database (rb_rekening)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Rekening Resmi Perusahaan (database)',
                  style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                for (var b in profile.bankAccounts)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      '• ${b.namaBank}: ${b.noRekening} (a.n ${b.pemilik})',
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Divider(color: Color(0xFF1E293B)),
          const SizedBox(height: 12),

          // Copyright
          const Center(
            child: Text(
              '© 2026 TripRent. All rights reserved.',
              style: TextStyle(
                color: Color(0xFF64748B),
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showTitipKendaraanModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Titip Kendaraan (Sell/Partner)',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Berdasarkan ketentuan database Luxury Rent a Car / TripRent, kami membuka kemitraan penitipan armada untuk disewakan dengan jaminan asuransi All Risk, GPS terpusat, dan bagi hasil rutin bulanan.',
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 16),
            const Text(
              'Jenis unit yang dibutuhkan:\n• New Avanza, Grand Innova, Fortuner, Yaris, Camry, Rush, Terios, Mobilio, Jazz, Ertiga.',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Pendaftaran kemitraan diproses oleh CS kami!')),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Daftarkan Mobil Anda', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
