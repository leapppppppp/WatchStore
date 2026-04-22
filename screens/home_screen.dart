import 'package:flutter/material.dart';
import '../models/user.dart';
import 'profile_screen.dart';
import 'favorites_screen.dart';
import 'cart_screen.dart';
import 'watch_detail_screen.dart';
import '../utils/app_colors.dart';
import '../services/api_service.dart';

class HomeScreen extends StatefulWidget {
  final User user;
  const HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _gold = Color(0xFFD4A853);

  // Backend watches loaded from API
  List<Map<String, dynamic>> _backendWatches = [];
  bool _isLoadingBackend = false;

  final List<Map<String, dynamic>> watches = [
    {
      "name": "Rolex Submariner",
      "price": 11999,
      "rating": 5,
      "brand": "Rolex",
      "image": "assets/images/submariner.jpg",
      "isLocalAsset": true,
      "featured": true,
    },
    {
      "name": "Apple Watch Series 11",
      "price": 399,
      "rating": 4,
      "brand": "Apple",
      "image": "assets/images/applewatchseries11.jpg",
      "isLocalAsset": true,
      "featured": true,
    },
    {
      "name": "Apple Watch Ultra 3",
      "price": 799,
      "rating": 4,
      "brand": "Apple",
      "image": "assets/images/applewatchultra3.jpg",
      "isLocalAsset": true,
      "featured": true,
    },
    {
      "name": "Sky-Dweller",
      "price": 14500,
      "rating": 4,
      "brand": "Rolex",
      "image": "assets/images/sky-dweller.jpg",
      "isLocalAsset": true,
      "featured": true,
    },
    {
      "name": "Zinvo Blade King",
      "price": 1100,
      "rating": 5,
      "brand": "Zinvo",
      "image": "assets/images/zinvobladeking.jpg",
      "isLocalAsset": true,
      "featured": true,
    },
    {
      "name": "D1 Milano UTBJ09 Geo Ultra Thin",
      "price": 375,
      "rating": 5,
      "brand": "D1 Milano",
      "image": "assets/images/utbj09_5.jpg",
      "isLocalAsset": true,
      "featured": true,
    },
    {
      "name": "Speedmaster Moonwatch",
      "price": 9999,
      "rating": 4,
      "brand": "Omega",
      "image": "assets/images/speedmaster.jpg",
      "isLocalAsset": true,
      "featured": true,
    },
    {
      "name": "Patek Philippe Aquanaut",
      "price": 81700,
      "rating": 5,
      "brand": "Patek Philippe",
      "image": "assets/images/patekphilippeaquanaut.jpg",
      "isLocalAsset": true,
      "featured": true,
    },
    {
      "name": "Vacheron Constantin Overseas",
      "price": 18450,
      "rating": 5,
      "brand": "Vacheron Constantin",
      "image": "assets/images/vacheronconstantinoverseas.jpg",
      "isLocalAsset": true,
      "featured": true,
    },
    {
      "name": "Navitimer B01 Chronograph 41",
      "price": 10300,
      "rating": 5,
      "brand": "Breitling",
      "image": "assets/images/navitimerb01chronograph41.jpg",
      "isLocalAsset": true,
      "featured": true,
    },
    {
      "name": "Audemars Piguet Royal Oak",
      "price": 43900,
      "rating": 5,
      "brand": "Audemars Piguet",
      "image": "assets/images/audemarspiguet.jpg",
      "isLocalAsset": true,
      "featured": true,
    },
    {
      "name": "Casio Stainless Steel",
      "price": 132,
      "rating": 3,
      "brand": "Casio",
      "image": "assets/images/casio.jpg",
      "isLocalAsset": true,
      "featured": true,
    },
    {
      "name": "Apple Watch SE 3",
      "price": 249,
      "rating": 4,
      "brand": "Apple",
      "image": "assets/images/applewatchse3.jpg",
      "isLocalAsset": true,
    },
    {
      "name": "Zinvo Blade Rainbow",
      "price": 1200,
      "rating": 4,
      "brand": "Zinvo",
      "image": "assets/images/zinvo2.jpg",
      "isLocalAsset": true,
    },
    {
      "name": "Zinvo Rival Volt",
      "price": 275,
      "rating": 4,
      "brand": "Zinvo",
      "image": "assets/images/zinvo3.jpg",
      "isLocalAsset": true,
      "featured": true,
    },
    {
      "name": "Rolex Air King",
      "price": 8949,
      "rating": 5,
      "brand": "Rolex",
      "image": "assets/images/airking.jpg",
      "isLocalAsset": true,
    },
    {
      "name": "Sea-Dweller",
      "price": 9900,
      "rating": 4,
      "brand": "Rolex",
      "image": "assets/images/seadweller.jpg",
      "isLocalAsset": true,
      "featured": true,
    },
    {
      "name": "Rolex Explorer II",
      "price": 7399,
      "rating": 4,
      "brand": "Rolex",
      "image": "assets/images/explorer2.jpg",
      "isLocalAsset": true,
    },
    {
      "name": "SeaMaster Diver 300M",
      "price": 2500,
      "rating": 4,
      "brand": "Omega",
      "image": "assets/images/seamaster.jpg",
      "isLocalAsset": true,
    },
    {
      "name": "Constellation",
      "price": 2999,
      "rating": 5,
      "brand": "Omega",
      "image": "assets/images/omega2.jpg",
      "isLocalAsset": true,
      "featured": true,
    },
    {
      "name": "Constellation",
      "price": 2600,
      "rating": 5,
      "brand": "Omega",
      "image": "assets/images/omega3.jpg",
      "isLocalAsset": true,
    },
    {
      "name": "D1 MILANO BZLJ01",
      "price": 745,
      "rating": 4,
      "brand": "D1 Milano",
      "image": "assets/images/d1milano1.jpg",
      "isLocalAsset": true,
    },
    {
      "name": "D1 MILANO UTBL40 Gold Gleam",
      "price": 395,
      "rating": 5,
      "brand": "D1 Milano",
      "image": "assets/images/d1milano2.jpg",
      "isLocalAsset": true,
      "featured": true,
    },
    {
      "name": "Perpetual calendars",
      "price": 5999,
      "rating": 5,
      "brand": "Patek Philippe",
      "image": "assets/images/perpetualcalendars.jpg",
      "isLocalAsset": true,
      "featured": true,
    },
    {
      "name": "Navitimer Automatic GMT 41",
      "price": 6850,
      "rating": 4,
      "brand": "Breitling",
      "image": "assets/images/navitimer1.jpg",
      "isLocalAsset": true,
      "featured": true,
    },
    {
      "name": "Superocean Heritage B31 Automatic 44",
      "price": 8250,
      "rating": 5,
      "brand": "Breitling",
      "image": "assets/images/superocean.jpg",
      "isLocalAsset": true,
    },
    {
      "name": "Selfwinding Flying Tourbillon",
      "price": 99999,
      "rating": 5,
      "brand": "Audemars Piguet",
      "image": "assets/images/selfwinding1.jpg",
      "isLocalAsset": true,
      "featured": true,
    },
    {
      "name": "Minute Repeater Supersonnerie",
      "price": 8999,
      "rating": 3,
      "brand": "Audemars Piguet",
      "image": "assets/images/minute1.jpg",
      "isLocalAsset": true,
    },
    {
      "name": "Traditionnelle perpetual calendar ultra-thin",
      "price": 40000,
      "rating": 5,
      "brand": "Vacheron Constantin",
      "image": "assets/images/traditionnelle1.jpg",
      "isLocalAsset": true,
      "featured": true,
    },
    {
      "name": "Traditionnelle complete calendar openface",
      "price": 50000,
      "rating": 4,
      "brand": "Vacheron Constantin",
      "image": "assets/images/traditionnelle2.jpg",
      "isLocalAsset": true,
    },
  ];

  List<String> _categories = [
    "All",
    "Rolex",
    "Apple",
    "Omega",
    "Zinvo",
    "D1 Milano",
    "Patek Philippe",
    "Casio",
    "Vacheron Constantin",
    "Audemars Piguet",
    "Breitling",
  ];

  String selectedCategory = "All";
  String searchQuery = "";
  List<Map<String, dynamic>> cart = [];
  List<Map<String, dynamic>> favorites = [];

  @override
  void initState() {
    super.initState();
    _loadBackendWatches();
  }

  Future<void> _loadBackendWatches() async {
    setState(() => _isLoadingBackend = true);
    try {
      final backendWatches = await ApiService.getAllWatches();
      final newWatches = backendWatches
          .map(
            (w) => {
              "name": w.name,
              "price": w.price,
              "rating": 3,
              "brand": w.brand,
              "image": w.image,
              "isLocalAsset": false,
              "featured": false,
              "description": w.description,
              "stock": w.stock,
            },
          )
          .toList();

      // Add new brand categories dynamically
      final existingBrands = _categories.toSet();
      for (final w in newWatches) {
        final brand = w["brand"].toString();
        if (!existingBrands.contains(brand)) {
          existingBrands.add(brand);
          _categories.add(brand);
        }
      }

      setState(() {
        _backendWatches = newWatches;
        _isLoadingBackend = false;
      });
    } catch (e) {
      setState(() => _isLoadingBackend = false);
    }
  }

  String get greeting {
    final h = DateTime.now().hour;
    if (h < 12) return "Good Morning";
    if (h < 17) return "Good Afternoon";
    return "Good Evening";
  }

  List<Map<String, dynamic>> get allWatches => [...watches, ..._backendWatches];

  List<Map<String, dynamic>> get filtered {
    return allWatches.where((w) {
      final isFeatured = w["featured"] == true;
      final matchCat = selectedCategory == "All"
          ? isFeatured
          : w["brand"] == selectedCategory;
      final matchSearch =
          searchQuery.isEmpty ||
          w["name"].toString().toLowerCase().contains(
            searchQuery.toLowerCase(),
          );
      return matchCat && matchSearch;
    }).toList();
  }

  int get cartCount => cart.fold(0, (s, i) => s + (i['quantity'] as int));

  void addToCart(Map<String, dynamic> watch) {
    setState(() {
      final idx = cart.indexWhere((i) => i['name'] == watch['name']);
      if (idx >= 0) {
        cart[idx]['quantity'] += 1;
      } else {
        cart.add({...watch, 'quantity': 1});
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${watch['name']} added to cart"),
        backgroundColor: _gold,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void toggleFavorite(Map<String, dynamic> watch) {
    setState(() {
      final idx = favorites.indexWhere((i) => i['name'] == watch['name']);
      if (idx >= 0) {
        favorites.removeAt(idx);
      } else {
        favorites.add(watch);
      }
    });
  }

  bool isFav(Map<String, dynamic> watch) =>
      favorites.any((i) => i['name'] == watch['name']);

  void _openFavorites() async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FavoritesScreen(favorites: List.from(favorites)),
      ),
    );
    if (updated != null) setState(() => favorites = updated);
  }

  Widget _watchImage(Map<String, dynamic> watch) {
    if (watch["isLocalAsset"] == true) {
      return Image.asset(
        watch["image"],
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    }
    return Image.network(
      watch["image"],
      fit: BoxFit.cover,
      loadingBuilder: (_, child, progress) =>
          progress == null ? child : _loading(),
      errorBuilder: (_, __, ___) => _placeholder(),
    );
  }

  Widget _placeholder() => Container(
    color: AppColors.surface(context),
    child: const Center(
      child: Icon(Icons.watch, color: Colors.white24, size: 40),
    ),
  );

  Widget _loading() => Container(
    color: AppColors.surface(context),
    child: const Center(
      child: CircularProgressIndicator(color: _gold, strokeWidth: 2),
    ),
  );

  Widget _buildWatchCard(Map<String, dynamic> watch) {
    final fav = isFav(watch);
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => WatchDetailScreen(
            watch: watch,
            isFavorite: isFav(watch),
            onToggleFavorite: () => toggleFavorite(watch),
            onAddToCart: () => addToCart(watch),
          ),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 55,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _watchImage(watch),
                    Positioned(
                      right: 6,
                      top: 6,
                      child: GestureDetector(
                        onTap: () => toggleFavorite(watch),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.5),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            fav ? Icons.favorite : Icons.favorite_border,
                            color: fav ? Colors.red : Colors.white70,
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 45,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      watch["name"],
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                    Row(
                      children: List.generate(
                        5,
                        (i) => Icon(
                          i < watch["rating"] ? Icons.star : Icons.star_border,
                          size: 11,
                          color: _gold,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "\$${(watch['price'] as num).toStringAsFixed(0)}",
                          style: const TextStyle(
                            color: _gold,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => addToCart(watch),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: _gold,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              "Add",
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 500;
    final cols = width > 800
        ? 4
        : width > 500
        ? 3
        : 2;
    final list = filtered;

    return Scaffold(
      backgroundColor: AppColors.background(context),
      appBar: AppBar(
        backgroundColor: AppColors.background(context),
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          "TIMEPIECE",
          style: TextStyle(
            color: _gold,
            fontWeight: FontWeight.bold,
            letterSpacing: 4,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border, color: Colors.white70),
            onPressed: _openFavorites,
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.white70),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("No new notifications")),
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProfileScreen(user: widget.user),
              ),
            ),
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: _gold,
                child: Text(
                  widget.user.name.isNotEmpty
                      ? widget.user.name[0].toUpperCase()
                      : "U",
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      body: CustomScrollView(
        slivers: [
          // Banner
          SliverToBoxAdapter(
            child: Container(
              height: 180,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF0D0D0D),
                    Color(0xFF1A1A1A),
                    Color(0xFF2A2A2A),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -30,
                    top: -30,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _gold.withOpacity(0.15),
                          width: 40,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "$greeting,",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 14,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.user.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _gold,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            "✦  Luxury Watch Store",
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Search bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: TextField(
                onChanged: (v) => setState(() => searchQuery = v),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Search watches...",
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
                  prefixIcon: const Icon(Icons.search, color: _gold),
                  filled: true,
                  fillColor: AppColors.surface(context),
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: _gold, width: 1.5),
                  ),
                ),
              ),
            ),
          ),

          // Categories
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: SizedBox(
                height: 48,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: _categories.length,
                  itemBuilder: (_, i) {
                    final cat = _categories[i];
                    final selected = cat == selectedCategory;
                    return GestureDetector(
                      onTap: () => setState(() => selectedCategory = cat),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 6,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: selected ? _gold : AppColors.surface(context),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected ? _gold : Colors.white12,
                            width: 1,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            cat,
                            style: TextStyle(
                              color: selected ? Colors.black : Colors.white70,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          // SliverGrid — does NOT recycle widgets like GridView inside SingleChildScrollView
          list.isEmpty
              ? const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: Text(
                        "No watches found",
                        style: TextStyle(color: Colors.white54, fontSize: 16),
                      ),
                    ),
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => _buildWatchCard(list[i]),
                      childCount: list.length,
                    ),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.68,
                    ),
                  ),
                ),
        ],
      ),

      bottomNavigationBar: isMobile
          ? BottomNavigationBar(
              backgroundColor: AppColors.card(context),
              selectedItemColor: _gold,
              unselectedItemColor: Colors.white38,
              currentIndex: 0,
              onTap: (index) {
                if (index == 1) _openFavorites();
                if (index == 2)
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProfileScreen(user: widget.user),
                    ),
                  );
              },
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
                BottomNavigationBarItem(
                  icon: Icon(Icons.favorite),
                  label: "Favorites",
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person),
                  label: "Profile",
                ),
              ],
            )
          : null,

      floatingActionButton: cartCount > 0
          ? FloatingActionButton(
              onPressed: () async {
                final updated = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CartScreen(cartItems: List.from(cart)),
                  ),
                );
                if (updated != null) setState(() => cart = updated);
              },
              backgroundColor: _gold,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(Icons.shopping_cart, color: Colors.black),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        "$cartCount",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )
          : null,
    );
  }
}
