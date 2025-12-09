import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/models/location_model.dart';
import '../../../core/models/weather_model.dart';
import '../../../core/services/api_service.dart';
import '../../../core/widgets/weather_icon.dart';
import '../domain/search_provider.dart';
import '../../current_weather/domain/weather_provider.dart';
import '../../favorites/domain/favorites_provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _showFavoritesOnly = false;
  String? _selectedRegion;
  final Map<String, WeatherModel> _favoriteWeatherData = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadFavoriteWeatherData();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFavoriteWeatherData() async {
    if (!mounted) return;
    final favoritesProvider = context.read<FavoritesProvider>();
    final apiService = context.read<ApiService>();

    for (var favorite in favoritesProvider.favorites) {
      try {
        final weather = await apiService.getCurrentWeather(
          favorite.lat,
          favorite.lon,
        );
        if (mounted) {
          setState(() {
            _favoriteWeatherData['${favorite.lat},${favorite.lon}'] = weather;
          });
        }
      } catch (e) {
        // Skip if error loading weather for a specific favorite
      }
    }
  }

  void _onLocationSelected(LocationModel location) {
    context.read<WeatherProvider>().loadWeatherForLocation(
      location.lat,
      location.lon,
      location: location, // 🔴 pass the full location model
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceDark,
        title: const Text('Search Location'),
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  autofocus: true,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Enter city name...',
                    hintStyle: const TextStyle(color: AppColors.textSecondary),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.textSecondary,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              context.read<SearchProvider>().clearSearch();
                              setState(() {});
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.cardDark,
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.zero,
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() => _showFavoritesOnly = false);
                    context.read<SearchProvider>().searchLocations(value);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildFilterButton(
                        icon: _showFavoritesOnly
                            ? Icons.favorite
                            : Icons.favorite_border,
                        label: 'Favorites',
                        isActive: _showFavoritesOnly,
                        onTap: () {
                          setState(() {
                            _showFavoritesOnly = !_showFavoritesOnly;
                            if (_showFavoritesOnly) {
                              _searchController.clear();
                              context.read<SearchProvider>().clearSearch();
                            }
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildFilterButton(
                        icon: Icons.public,
                        label: _selectedRegion ?? 'All Regions',
                        isActive: _selectedRegion != null,
                        onTap: _showRegionFilter,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer<SearchProvider>(
              builder: (context, searchProvider, _) {
                if (searchProvider.isSearching) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryOrange,
                    ),
                  );
                }

                if (searchProvider.error != null) {
                  return Center(
                    child: Text(
                      searchProvider.error!,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  );
                }

                // Show favorites if favorites button is active
                if (_showFavoritesOnly) {
                  return _buildFavoritesList();
                }

                // Show search results or favorites (when empty)
                if (searchProvider.searchResults.isEmpty) {
                  return _buildFavoritesList();
                }

                return _buildSearchResults(
                  _filterByRegion(searchProvider.searchResults),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults(List<LocationModel> results) {
    // DEBUG: Log the results being displayed
    print('=== RESULTS TO DISPLAY ===');
    for (int i = 0; i < results.length; i++) {
      final loc = results[i];
      print(
        '[$i] ${loc.name} (${loc.state ?? 'NO_STATE'}) - Lat: ${loc.lat}, Lon: ${loc.lon}',
      );
    }
    print('==========================');

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final location = results[index];
        return _buildLocationTile(location, debugIndex: index);
      },
    );
  }

  Widget _buildFavoritesList() {
    return Consumer<FavoritesProvider>(
      builder: (context, favoritesProvider, _) {
        if (favoritesProvider.favorites.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.favorite_border,
                  size: 64,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(height: 16),
                Text(
                  'No favorite locations',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Search and save your favorite cities',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Text(
                'FAVORITES',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: favoritesProvider.favorites.length,
                itemBuilder: (context, index) {
                  final location = favoritesProvider.favorites[index];
                  return _buildLocationTile(location, isFavorite: true);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLocationTile(
    LocationModel location, {
    bool isFavorite = false,
    int debugIndex = -1,
  }) {
    return Consumer<FavoritesProvider>(
      builder: (context, favoritesProvider, _) {
        // Dynamically check if this location is in favorites
        final isLocationFavorite = favoritesProvider.favorites.any(
          (fav) => fav.lat == location.lat && fav.lon == location.lon,
        );

        final weatherKey = '${location.lat},${location.lon}';
        final weather = _favoriteWeatherData[weatherKey];
        final showWeatherInfo = isLocationFavorite && weather != null;

        // Determine if this is a main city vs a district
        final isMainCity = location.state == null || location.state!.isEmpty;

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: AppColors.cardDark,
            border: !isMainCity
                ? Border(
                    left: BorderSide(color: AppColors.textTertiary, width: 2),
                  )
                : null,
          ),
          child: InkWell(
            onTap: () {
              print('TAPPED INDEX: $debugIndex - ${location.name}');
              _onLocationSelected(location);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              location.name,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(width: 8),
                            // Show badge for main city
                            if (isMainCity)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryOrange,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'Main City',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            // Show badge for exact match
                            if (_searchController.text.trim().toLowerCase() ==
                                location.name.toLowerCase())
                              Container(
                                margin: const EdgeInsets.only(left: 8),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'Exact Match',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          location.displayName,
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${location.lat.toStringAsFixed(3)}°, ${location.lon.toStringAsFixed(3)}°',
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(color: AppColors.textTertiary),
                        ),
                        if (showWeatherInfo) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              WeatherIcon(iconCode: weather.icon, size: 32),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${weather.temperature.round()}°',
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    weather.description,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.water_drop,
                                        size: 14,
                                        color: AppColors.textSecondary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${weather.humidity}%',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.air,
                                        size: 14,
                                        color: AppColors.textSecondary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${weather.windSpeed.round()} m/s',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(
                      isLocationFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: isLocationFavorite
                          ? AppColors.error
                          : AppColors.textSecondary,
                    ),
                    onPressed: () async {
                      if (isLocationFavorite) {
                        await favoritesProvider.removeFavorite(
                          location.lat,
                          location.lon,
                        );
                        if (mounted) {
                          setState(() {
                            _favoriteWeatherData.remove(weatherKey);
                          });
                        }
                      } else {
                        // Capture apiService before async gap
                        final apiService = context.read<ApiService>();
                        await favoritesProvider.addFavorite(location);
                        // Load weather data for newly added favorite
                        if (!mounted) return;
                        try {
                          final weather = await apiService.getCurrentWeather(
                            location.lat,
                            location.lon,
                          );
                          if (mounted) {
                            setState(() {
                              _favoriteWeatherData[weatherKey] = weather;
                            });
                          }
                        } catch (e) {
                          // Skip if error
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterButton({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.primaryOrange.withValues(alpha: 0.2)
              : AppColors.cardDark,
          border: Border.all(
            color: isActive ? AppColors.primaryOrange : Colors.transparent,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isActive
                  ? AppColors.primaryOrange
                  : AppColors.textSecondary,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: isActive
                      ? AppColors.primaryOrange
                      : AppColors.textSecondary,
                  fontSize: 13,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<LocationModel> _filterByRegion(List<LocationModel> locations) {
    // First apply region filter if selected
    List<LocationModel> filtered = locations;
    if (_selectedRegion != null && _selectedRegion != 'All') {
      final regionCountries = _worldRegions[_selectedRegion] ?? [];
      filtered = locations
          .where((loc) => regionCountries.contains(loc.country))
          .toList();
    }

    // Then sort and filter by exact matches
    return _sortLocationsByImportance(filtered);
  }

  List<LocationModel> _sortLocationsByImportance(
    List<LocationModel> locations,
  ) {
    if (locations.isEmpty) {
      return [];
    }

    // Major countries that should be prioritized
    final majorCountries = [
      'US',
      'GB',
      'FR',
      'DE',
      'JP',
      'CN',
      'IN',
      'CA',
      'AU',
      'BR',
      'IT',
      'ES',
      'RU',
      'KR',
      'MX',
      'ID',
      'NL',
      'SA',
      'TR',
      'CH',
    ];

    // Sort locations with multiple criteria:
    // 1. Main cities (no state) come first
    // 2. Among main cities, prioritize major countries
    // 3. Then districts
    // 4. Finally sort alphabetically by country code for consistency
    final sortedLocations = List<LocationModel>.from(locations);
    sortedLocations.sort((a, b) {
      final aIsMain = a.state == null || a.state!.isEmpty;
      final bIsMain = b.state == null || b.state!.isEmpty;

      // Priority 1: Main cities first
      if (aIsMain && !bIsMain) return -1;
      if (!aIsMain && bIsMain) return 1;

      // Priority 2: Within same category, prioritize major countries
      final aIsMajor = majorCountries.contains(a.country);
      final bIsMajor = majorCountries.contains(b.country);

      if (aIsMajor && !bIsMajor) return -1;
      if (!aIsMajor && bIsMajor) return 1;

      // Priority 3: Sort by country code alphabetically
      return a.country.compareTo(b.country);
    });

    return sortedLocations;
  }

  void _showRegionFilter() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceDark,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filter by Region',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (_selectedRegion != null)
                  TextButton(
                    onPressed: () {
                      setState(() => _selectedRegion = null);
                      Navigator.pop(context);
                    },
                    child: const Text(
                      'Clear',
                      style: TextStyle(color: AppColors.primaryOrange),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    ..._worldRegions.keys.map((region) {
                      final isSelected = _selectedRegion == region;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          tileColor: AppColors.cardDark,
                          title: Text(
                            region,
                            style: TextStyle(
                              color: isSelected
                                  ? AppColors.primaryOrange
                                  : AppColors.textPrimary,
                            ),
                          ),
                          trailing: isSelected
                              ? const Icon(
                                  Icons.check,
                                  color: AppColors.primaryOrange,
                                )
                              : null,
                          onTap: () {
                            setState(() => _selectedRegion = region);
                            Navigator.pop(context);
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static final Map<String, List<String>> _worldRegions = {
    'All': [],
    'Africa': [
      'DZ',
      'AO',
      'BJ',
      'BW',
      'BF',
      'BI',
      'CM',
      'CV',
      'CF',
      'TD',
      'KM',
      'CG',
      'CD',
      'CI',
      'DJ',
      'EG',
      'GQ',
      'ER',
      'ET',
      'GA',
      'GM',
      'GH',
      'GN',
      'GW',
      'KE',
      'LS',
      'LR',
      'LY',
      'MG',
      'MW',
      'ML',
      'MR',
      'MU',
      'YT',
      'MA',
      'MZ',
      'NA',
      'NE',
      'NG',
      'RE',
      'RW',
      'SH',
      'ST',
      'SN',
      'SC',
      'SL',
      'SO',
      'ZA',
      'SS',
      'SD',
      'SZ',
      'TZ',
      'TG',
      'TN',
      'UG',
      'EH',
      'ZM',
      'ZW',
    ],
    'Asia': [
      'AF',
      'AM',
      'AZ',
      'BH',
      'BD',
      'BT',
      'BN',
      'KH',
      'CN',
      'CX',
      'CC',
      'IO',
      'GE',
      'HK',
      'IN',
      'ID',
      'IR',
      'IQ',
      'IL',
      'JP',
      'JO',
      'KZ',
      'KP',
      'KR',
      'KW',
      'KG',
      'LA',
      'LB',
      'MO',
      'MY',
      'MV',
      'MN',
      'MM',
      'NP',
      'OM',
      'PK',
      'PS',
      'PH',
      'QA',
      'SA',
      'SG',
      'LK',
      'SY',
      'TW',
      'TJ',
      'TH',
      'TL',
      'TR',
      'TM',
      'AE',
      'UZ',
      'VN',
      'YE',
    ],
    'Europe': [
      'AX',
      'AL',
      'AD',
      'AT',
      'BY',
      'BE',
      'BA',
      'BG',
      'HR',
      'CY',
      'CZ',
      'DK',
      'EE',
      'FO',
      'FI',
      'FR',
      'DE',
      'GI',
      'GR',
      'GG',
      'VA',
      'HU',
      'IS',
      'IE',
      'IM',
      'IT',
      'JE',
      'LV',
      'LI',
      'LT',
      'LU',
      'MK',
      'MT',
      'MD',
      'MC',
      'ME',
      'NL',
      'NO',
      'PL',
      'PT',
      'RO',
      'RU',
      'SM',
      'RS',
      'SK',
      'SI',
      'ES',
      'SJ',
      'SE',
      'CH',
      'UA',
      'GB',
    ],
    'North America': [
      'AI',
      'AG',
      'AW',
      'BS',
      'BB',
      'BZ',
      'BM',
      'BQ',
      'VG',
      'CA',
      'KY',
      'CR',
      'CU',
      'CW',
      'DM',
      'DO',
      'SV',
      'GL',
      'GD',
      'GP',
      'GT',
      'HT',
      'HN',
      'JM',
      'MQ',
      'MX',
      'MS',
      'NI',
      'PA',
      'PM',
      'PR',
      'BL',
      'KN',
      'LC',
      'MF',
      'VC',
      'SX',
      'TT',
      'TC',
      'US',
      'VI',
    ],
    'South America': [
      'AR',
      'BO',
      'BR',
      'CL',
      'CO',
      'EC',
      'FK',
      'GF',
      'GY',
      'PY',
      'PE',
      'SR',
      'UY',
      'VE',
    ],
    'Oceania': [
      'AS',
      'AU',
      'CK',
      'FJ',
      'PF',
      'GU',
      'KI',
      'MH',
      'FM',
      'NR',
      'NC',
      'NZ',
      'NU',
      'NF',
      'MP',
      'PW',
      'PG',
      'PN',
      'WS',
      'SB',
      'TK',
      'TO',
      'TV',
      'UM',
      'VU',
      'WF',
    ],
  };
}
