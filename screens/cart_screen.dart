import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'paypal_screen.dart';
import 'order_success_screen.dart';

class CartScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;
  const CartScreen({super.key, required this.cartItems});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  static const _dark = Color(0xFF0D0D0D);
  static const _gold = Color(0xFFD4A853);
  static const _cardBg = Color(0xFF1A1A1A);
  static const _surface = Color(0xFF242424);

  late List<Map<String, dynamic>> items;
  bool _isProcessing = false;

  final _couponController = TextEditingController();
  double _discountPercent = 0;
  String _couponMessage = "";
  bool _couponApplied = false;

  final Map<String, double> _validCoupons = {
    "WATCH10": 10,
    "WATCH20": 20,
    "VIP50": 50,
    "SAVE15": 15,
  };

  @override
  void initState() {
    super.initState();
    items = List.from(widget.cartItems);
  }

  double get total => items.fold(0, (sum, item) {
    final price = (item["price"] as num).toDouble();
    final qty = item["quantity"] as int? ?? 1;
    return sum + (price * qty);
  });

  double get discountedTotal {
    if (_discountPercent == 0) return total;
    return total * (1 - _discountPercent / 100);
  }

  double get discountAmount => total - discountedTotal;

  void _applyCoupon() {
    final code = _couponController.text.trim().toUpperCase();
    if (_validCoupons.containsKey(code)) {
      setState(() {
        _discountPercent = _validCoupons[code]!;
        _couponApplied = true;
        _couponMessage =
            "${_validCoupons[code]!.toInt()}% discount applied! 🎉";
      });
    } else {
      setState(() {
        _discountPercent = 0;
        _couponApplied = false;
        _couponMessage = "Invalid coupon code";
      });
    }
  }

  void _removeCoupon() {
    setState(() {
      _couponController.clear();
      _discountPercent = 0;
      _couponApplied = false;
      _couponMessage = "";
    });
  }

  void updateQuantity(int index, int delta) {
    setState(() {
      final newQty = (items[index]['quantity'] as int) + delta;
      if (newQty <= 0) {
        items.removeAt(index);
      } else {
        items[index]['quantity'] = newQty;
      }
    });
  }

  void _goBack() {
    Navigator.pop(context, List<Map<String, dynamic>>.from(items));
  }

  void _startPayPalCheckout() async {
    setState(() => _isProcessing = true);

    try {
      final result = await ApiService.createPaypalOrder(
        items: items,
        totalAmount: discountedTotal,
      );

      if (!mounted) return;

      final approvalUrl = result["approvalUrl"];
      final paypalOrderId = result["orderId"];

      final paypalResult = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PaypalScreen(
            approvalUrl: approvalUrl,
            paypalOrderId: paypalOrderId,
          ),
        ),
      );

      if (!mounted) return;

      if (paypalResult != null && paypalResult["success"] == true) {
        await ApiService.capturePaypalOrder(paypalResult["paypalOrderId"]);

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => OrderSuccessScreen(
              totalAmount: discountedTotal,
              itemCount: items.fold(
                0,
                (s, i) => s + (i["quantity"] as int? ?? 1),
              ),
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Payment cancelled"),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll("Exception: ", "")),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Widget _buildImage(Map<String, dynamic> item) {
    final isLocal = item["isLocalAsset"] == true;
    final imageStr = item["image"]?.toString() ?? "";

    if (imageStr.isEmpty) return _placeholder();

    if (isLocal) {
      return Image.asset(
        imageStr,
        width: 60,
        height: 60,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    }

    return Image.network(
      imageStr,
      width: 60,
      height: 60,
      fit: BoxFit.cover,
      loadingBuilder: (_, child, progress) => progress == null
          ? child
          : const SizedBox(
              width: 60,
              height: 60,
              child: Center(
                child: CircularProgressIndicator(color: _gold, strokeWidth: 2),
              ),
            ),
      errorBuilder: (_, __, ___) => _placeholder(),
    );
  }

  Widget _placeholder() => Container(
    width: 60,
    height: 60,
    color: _surface,
    child: const Icon(Icons.watch, color: Colors.white24, size: 28),
  );

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        _goBack();
        return false;
      },
      child: Scaffold(
        backgroundColor: _dark,
        appBar: AppBar(
          backgroundColor: _dark,
          foregroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: _goBack,
          ),
          title: const Text(
            "Your Cart",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          actions: [
            if (items.isNotEmpty)
              TextButton(
                onPressed: () => setState(() => items.clear()),
                child: const Text(
                  "Clear All",
                  style: TextStyle(color: Colors.red),
                ),
              ),
          ],
        ),
        body: items.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.shopping_cart_outlined,
                      size: 80,
                      color: Colors.white12,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Your cart is empty",
                      style: TextStyle(fontSize: 18, color: Colors.white38),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _goBack,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _gold,
                        foregroundColor: Colors.black,
                      ),
                      child: const Text("Continue Shopping"),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: items.length,
                      itemBuilder: (_, index) {
                        final item = items[index];
                        final price = (item["price"] as num).toDouble();
                        final qty = item["quantity"] as int? ?? 1;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _cardBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.06),
                            ),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: _buildImage(item),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item["name"] ?? "",
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "\$${price.toStringAsFixed(2)}",
                                      style: const TextStyle(
                                        color: _gold,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                children: [
                                  Row(
                                    children: [
                                      _qtyButton(
                                        Icons.remove,
                                        () => updateQuantity(index, -1),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                        ),
                                        child: Text(
                                          "$qty",
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                      _qtyButton(
                                        Icons.add,
                                        () => updateQuantity(index, 1),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "subtotal: \$${(price * qty).toStringAsFixed(2)}",
                                    style: const TextStyle(
                                      color: Colors.white38,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    decoration: BoxDecoration(
                      color: _cardBg,
                      border: Border(
                        top: BorderSide(color: Colors.white.withOpacity(0.08)),
                      ),
                    ),
                    child: Column(
                      children: [
                        // Coupon input row
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFF242424),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _couponApplied
                                        ? Colors.green.withOpacity(0.5)
                                        : Colors.white.withOpacity(0.08),
                                  ),
                                ),
                                child: TextField(
                                  controller: _couponController,
                                  enabled: !_couponApplied,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                  textCapitalization:
                                      TextCapitalization.characters,
                                  decoration: InputDecoration(
                                    hintText: "Coupon code",
                                    hintStyle: TextStyle(
                                      color: Colors.white.withOpacity(0.3),
                                      fontSize: 14,
                                    ),
                                    prefixIcon: Icon(
                                      Icons.local_offer_outlined,
                                      color: _couponApplied
                                          ? Colors.green
                                          : _gold,
                                      size: 18,
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            _couponApplied
                                ? GestureDetector(
                                    onTap: _removeCoupon,
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.red.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        color: Colors.red,
                                        size: 20,
                                      ),
                                    ),
                                  )
                                : GestureDetector(
                                    onTap: _applyCoupon,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _gold,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Text(
                                        "Apply",
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ),
                          ],
                        ),

                        if (_couponMessage.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                _couponApplied
                                    ? Icons.check_circle
                                    : Icons.error_outline,
                                color: _couponApplied
                                    ? Colors.green
                                    : Colors.red,
                                size: 14,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _couponMessage,
                                style: TextStyle(
                                  color: _couponApplied
                                      ? Colors.green
                                      : Colors.red,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ],

                        const SizedBox(height: 14),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Subtotal",
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              "\$${total.toStringAsFixed(2)}",
                              style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),

                        if (_discountPercent > 0) ...[
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Discount (${_discountPercent.toInt()}%)",
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                "-\$${discountAmount.toStringAsFixed(2)}",
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],

                        const SizedBox(height: 8),
                        const Divider(color: Colors.white12),
                        const SizedBox(height: 4),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Total",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              "\$${discountedTotal.toStringAsFixed(2)}",
                              style: const TextStyle(
                                color: _gold,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _isProcessing
                                ? null
                                : _startPayPalCheckout,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0070BA),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: _isProcessing
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Text(
                                        "Pay",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      RichText(
                                        text: const TextSpan(
                                          children: [
                                            TextSpan(
                                              text: "Pay",
                                              style: TextStyle(
                                                color: Color(0xFF003087),
                                                fontSize: 16,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                            TextSpan(
                                              text: "Pal",
                                              style: TextStyle(
                                                color: Color(0xFF009CDE),
                                                fontSize: 16,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _qtyButton(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white12),
      ),
      child: Icon(icon, color: _gold, size: 16),
    ),
  );
}
