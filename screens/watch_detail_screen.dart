import 'package:flutter/material.dart';

class WatchDetailScreen extends StatefulWidget {
  final Map<String, dynamic> watch;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onAddToCart;

  const WatchDetailScreen({
    super.key,
    required this.watch,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onAddToCart,
  });

  @override
  State<WatchDetailScreen> createState() => _WatchDetailScreenState();
}

class _WatchDetailScreenState extends State<WatchDetailScreen> {
  static const _dark = Color(0xFF0D0D0D);
  static const _gold = Color(0xFFD4A853);
  static const _cardBg = Color(0xFF1A1A1A);
  static const _surface = Color(0xFF242424);

  late bool _isFav;

  @override
  void initState() {
    super.initState();
    _isFav = widget.isFavorite;
  }

  Widget _buildImage() {
    final isLocal = widget.watch["isLocalAsset"] == true;
    final imageStr = widget.watch["image"]?.toString() ?? "";

    if (imageStr.isEmpty) return _placeholder();

    if (isLocal) {
      return Image.asset(
        imageStr,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    }

    return Image.network(
      imageStr,
      fit: BoxFit.cover,
      width: double.infinity,
      loadingBuilder: (_, child, progress) =>
          progress == null ? child : _loading(),
      errorBuilder: (_, __, ___) => _placeholder(),
    );
  }

  Widget _placeholder() => Container(
    color: _surface,
    height: 320,
    child: const Center(
      child: Icon(Icons.watch, color: Colors.white24, size: 60),
    ),
  );

  Widget _loading() => Container(
    color: _surface,
    height: 320,
    child: const Center(
      child: CircularProgressIndicator(color: _gold, strokeWidth: 2),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final watch = widget.watch;
    final price = (watch["price"] as num).toDouble();
    final rating = watch["rating"] as int? ?? 0;

    return Scaffold(
      backgroundColor: _dark,
      body: CustomScrollView(
        slivers: [
          // ── Image App Bar ───────────────────────────────────────
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: _dark,
            foregroundColor: Colors.white,
            actions: [
              GestureDetector(
                onTap: () {
                  setState(() => _isFav = !_isFav);
                  widget.onToggleFavorite();
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isFav ? Icons.favorite : Icons.favorite_border,
                    color: _isFav ? Colors.red : Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  _buildImage(),
                  // Gradient overlay at bottom
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [_dark, _dark.withOpacity(0)],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Details ─────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Brand
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _gold.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _gold.withOpacity(0.3)),
                    ),
                    child: Text(
                      watch["brand"] ?? "",
                      style: const TextStyle(
                        color: _gold,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Name
                  Text(
                    watch["name"] ?? "",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Rating
                  Row(
                    children: [
                      ...List.generate(
                        5,
                        (i) => Icon(
                          i < rating ? Icons.star : Icons.star_border,
                          color: _gold,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "$rating / 5",
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Price
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white.withOpacity(0.06)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Price",
                          style: TextStyle(color: Colors.white54, fontSize: 15),
                        ),
                        Text(
                          "\$${price.toStringAsFixed(2)}",
                          style: const TextStyle(
                            color: _gold,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Description
                  if (watch["description"] != null &&
                      watch["description"].toString().isNotEmpty) ...[
                    const Text(
                      "DESCRIPTION",
                      style: TextStyle(
                        color: Colors.white38,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _cardBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.06),
                        ),
                      ),
                      child: Text(
                        watch["description"].toString(),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          height: 1.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Specs
                  const Text(
                    "DETAILS",
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: _cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white.withOpacity(0.06)),
                    ),
                    child: Column(
                      children: [
                        _specRow("Brand", watch["brand"] ?? "—"),
                        _divider(),
                        _specRow("Model", watch["name"] ?? "—"),
                        _divider(),
                        if (watch["stock"] != null)
                          _specRow(
                            "In Stock",
                            "${watch["stock"]} units available",
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),

      // ── Add to Cart Button ────────────────────────────────────
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        decoration: BoxDecoration(
          color: _cardBg,
          border: Border(
            top: BorderSide(color: Colors.white.withOpacity(0.08)),
          ),
        ),
        child: SizedBox(
          height: 52,
          child: ElevatedButton.icon(
            onPressed: () {
              widget.onAddToCart();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("${watch['name']} added to cart"),
                  backgroundColor: _gold,
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 1),
                ),
              );
            },
            icon: const Icon(Icons.shopping_cart_outlined),
            label: const Text(
              "Add to Cart",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _gold,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _specRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white54, fontSize: 14),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );

  Widget _divider() => Divider(
    color: Colors.white.withOpacity(0.06),
    height: 1,
    indent: 16,
    endIndent: 16,
  );
}
