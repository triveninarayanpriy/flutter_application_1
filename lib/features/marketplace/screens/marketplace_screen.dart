import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'add_item_screen.dart';
import '../../../core/models/market_item_model.dart';
import '../../../core/services/database_service.dart';
import '../../../core/providers/location_provider.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  String _selectedCategory = 'All Items';
  final _databaseService = DatabaseService();

  final List<String> _categories = [
    'All Items',
    'Books',
    'Notes',
    'Gadgets',
    'Electronics',
    'Furniture',
    'Clothing',
    'Sports Equipment',
    'Stationery',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Location Header
                    _buildLocationHeader(context, theme),

                    const SizedBox(height: 20),

                    // Top Area with title and filter
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Local Marketplace',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF002147),
                                fontFamily: 'Lexend',
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Find resources near campus',
                              style: TextStyle(
                                fontSize: 12,
                                color: const Color(0xFF666666),
                                fontFamily: 'Inter',
                              ),
                            ),
                          ],
                        ),
                        // Filter Icon Button
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: IconButton(
                            icon: const Icon(
                              Icons.tune,
                              color: Color(0xFF002147),
                              size: 22,
                            ),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Filter options'),
                                  backgroundColor: Color(0xFF10b981),
                                ),
                              );
                            },
                            padding: EdgeInsets.zero,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Search Bar
                    _buildSearchBar(theme),

                    const SizedBox(height: 20),

                    // Category Chips
                    _buildCategoryChips(),
                  ],
                ),
              ),
            ),

            // Product Grid
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
              sliver: StreamBuilder<List<MarketItemModel>>(
                stream: _selectedCategory == 'All Items'
                    ? _databaseService.getItems()
                    : _databaseService.getItemsByCategory(_selectedCategory),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return SliverFillRemaining(
                      child: Center(
                        child: CircularProgressIndicator(
                          color: const Color(0xFF10b981),
                        ),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 48,
                              color: Color(0xFFC1CCCC),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Error loading items',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final items = snapshot.data ?? [];
                  if (items.isEmpty) {
                    return SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.shopping_bag_outlined,
                              size: 48,
                              color: Color(0xFFC1CCCC),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No items found',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.75,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      return _buildProductCard(items[index]);
                    }, childCount: items.length),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddItemScreen()),
          );
        },
        backgroundColor: const Color(0xFF002147),
        icon: const Icon(Icons.add, color: Colors.white, size: 24),
        label: const Text(
          'Sell',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 16,
            fontFamily: 'Inter',
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Search items...',
          hintStyle: const TextStyle(
            color: Color(0xFF999999),
            fontSize: 14,
            fontFamily: 'Inter',
          ),
          prefixIcon: const Icon(
            Icons.search,
            color: Color(0xFF666666),
            size: 22,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 14,
          ),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = _selectedCategory == category;

          return Padding(
            padding: EdgeInsets.only(
              right: index < _categories.length - 1 ? 12 : 0,
            ),
            child: FilterChip(
              label: Text(
                category,
                style: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF002147),
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  fontFamily: 'Inter',
                ),
              ),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedCategory = category;
                });
              },
              backgroundColor: Colors.white,
              selectedColor: const Color(0xFF002147),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9999),
                side: BorderSide(
                  color: isSelected
                      ? const Color(0xFF002147)
                      : const Color(0xFFE0E0E0),
                  width: 1,
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              showCheckmark: false,
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductCard(MarketItemModel item) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Opening ${item.title}'),
            backgroundColor: const Color(0xFF002147),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with badge
            Stack(
              children: [
                // Image Container (4:3 aspect ratio)
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF002147).withOpacity(0.1),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(8),
                        topRight: Radius.circular(8),
                      ),
                    ),
                    child: item.imageUrl != null
                        ? ClipRRect(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(8),
                              topRight: Radius.circular(8),
                            ),
                            child: Image.network(
                              item.imageUrl!,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Center(
                            child: Icon(
                              Icons.image,
                              color: const Color(0xFF002147).withOpacity(0.3),
                              size: 40,
                            ),
                          ),
                  ),
                ),
                // Condition Badge (top-right)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: item.condition == 'New'
                          ? const Color(0xFF10b981)
                          : const Color(0xFF666666),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      item.condition,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Product Details
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF002147),
                      fontFamily: 'Lexend',
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  // Price
                  Text(
                    '₹${item.price}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF002147),
                      fontFamily: 'Inter',
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Distance with verified badge
                  Row(
                    children: [
                      const Icon(
                        Icons.near_me,
                        size: 14,
                        color: Color(0xFF666666),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        item.distance,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF666666),
                          fontFamily: 'Inter',
                        ),
                      ),
                      if (item.isVerifiedSeller) ...[
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.verified_user,
                          size: 14,
                          color: Color(0xFF10b981),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationHeader(BuildContext context, ThemeData theme) {
    return Consumer<LocationProvider>(
      builder: (context, locationProvider, child) {
        return GestureDetector(
          onTap: () => _showLocationPicker(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE8ECEF), width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  locationProvider.isAutoDetected
                      ? Icons.my_location
                      : Icons.location_on,
                  color: const Color(0xFF002147),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    locationProvider.currentLocationName,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF002147),
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                if (locationProvider.isAutoDetected)
                  const Icon(
                    Icons.check_circle,
                    color: Color(0xFF10b981),
                    size: 16,
                  ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.expand_more,
                  color: Color(0xFF002147),
                  size: 20,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showLocationPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const LocationPickerBottomSheet(),
    );
  }
}

class LocationPickerBottomSheet extends StatefulWidget {
  const LocationPickerBottomSheet({super.key});

  @override
  State<LocationPickerBottomSheet> createState() =>
      _LocationPickerBottomSheetState();
}

class _LocationPickerBottomSheetState extends State<LocationPickerBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  List<LocationData> _filteredLocations = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    final locationProvider = context.read<LocationProvider>();
    _filteredLocations = locationProvider.commonLocations;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterLocations(String query) {
    final locationProvider = context.read<LocationProvider>();
    setState(() {
      _isSearching = query.isNotEmpty;
      if (query.isEmpty) {
        _filteredLocations = locationProvider.commonLocations;
      } else {
        _filteredLocations = locationProvider.commonLocations
            .where(
              (location) =>
                  location.name.toLowerCase().contains(query.toLowerCase()),
            )
            .toList();
      }
    });
  }

  Future<void> _useCurrentLocation() async {
    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: Color(0xFF10b981)),
      ),
    );

    // Simulate GPS detection (replace with actual geolocator)
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      Navigator.pop(context); // Close loading dialog

      // Set auto-detected location
      final locationProvider = context.read<LocationProvider>();
      locationProvider.setAutoDetectedLocation(
        name: 'Main Campus, NIT Patna',
        latitude: 25.6208,
        longitude: 84.1706,
      );

      Navigator.pop(context); // Close bottom sheet

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Location detected successfully'),
          backgroundColor: Color(0xFF10b981),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFE8ECEF),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          const SizedBox(height: 20),

          // Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on,
                  color: Color(0xFF002147),
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  'Select Location',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF002147),
                    fontFamily: 'Lexend',
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Use Current Location Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _useCurrentLocation,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10b981),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.my_location,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Use Current Location',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Divider
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(child: Divider(color: Color(0xFFE8ECEF))),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'OR',
                    style: TextStyle(
                      color: Color(0xFF999999),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(child: Divider(color: Color(0xFFE8ECEF))),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7F8),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE8ECEF), width: 1),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _filterLocations,
                decoration: const InputDecoration(
                  hintText: 'Search location...',
                  hintStyle: TextStyle(
                    color: Color(0xFF999999),
                    fontSize: 14,
                    fontFamily: 'Inter',
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: Color(0xFF666666),
                    size: 20,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Locations List
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _filteredLocations.length,
              itemBuilder: (context, index) {
                return _buildLocationTile(
                  context,
                  _filteredLocations[index],
                  theme,
                );
              },
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildLocationTile(
    BuildContext context,
    LocationData location,
    ThemeData theme,
  ) {
    final locationProvider = context.read<LocationProvider>();
    final isSelected =
        locationProvider.currentLocationName == location.name &&
        !locationProvider.isAutoDetected;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          locationProvider.setManualLocation(location);
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Location set to ${location.name}'),
              backgroundColor: const Color(0xFF002147),
              duration: const Duration(seconds: 2),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF002147).withOpacity(0.05)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF002147)
                  : const Color(0xFFE8ECEF),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.location_on,
                color: isSelected
                    ? const Color(0xFF002147)
                    : const Color(0xFF666666),
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  location.name,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isSelected
                        ? const Color(0xFF002147)
                        : const Color(0xFF333333),
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
              if (isSelected)
                const Icon(
                  Icons.check_circle,
                  color: Color(0xFF10b981),
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
