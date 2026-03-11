import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'main.dart'; 

class BuyPage extends StatefulWidget {
  const BuyPage({super.key});

  @override
  State<BuyPage> createState() => _BuyPageState();
}

class _BuyPageState extends State<BuyPage> {
  String selectedCategory = "all"; 
  String searchQuery = "";
  late Razorpay _razorpay;

  // Products list with translation keys
  final List<Map<String, dynamic>> products = [
    {"name": "hybrid_wheat_seeds", "price": 450.0, "cat": "seeds", "img": Icons.grass},
    {"name": "power_tiller", "price": 15000.0, "cat": "tools", "img": Icons.handyman},
    {"name": "organic_neem_oil", "price": 280.0, "cat": "pesticides", "img": Icons.science},
    {"name": "garden_shovel", "price": 150.0, "cat": "tools", "img": Icons.hardware},
    {"name": "tomato_seeds", "price": 90.0, "cat": "seeds", "img": Icons.eco},
    {"name": "insect_repellent", "price": 350.0, "cat": "pesticides", "img": Icons.bug_report},
  ];

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    Provider.of<CartProvider>(context, listen: false).clearCart();
    _showMessage("${tr('payment_success_msg')} ID: ${response.paymentId}", Colors.green);
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    _showMessage("${tr('payment_failed_msg')}: ${response.message}", Colors.red);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    _showMessage("External Wallet: ${response.walletName}", Colors.blue);
  }

  void _showMessage(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color, behavior: SnackBarBehavior.floating),
    );
  }

  void openCheckout(int amount) {
    var options = {
      'key': 'rzp_test_SEWNW154abxeUT', 
      'amount': amount * 100, 
      'name': 'Annadatha Store',
      'description': 'Agricultural Goods Purchase',
      'prefill': {'contact': '9876543210', 'email': 'farmer@annadatha.com'},
      'external': {'wallets': ['paytm']}
    };
    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    // FIXED SEARCH LOGIC: Using tr(key) instead of key.tr() to avoid String error
    List filteredProducts = products.where((p) {
      bool matchesCat = selectedCategory == "all" || p['cat'] == selectedCategory;
      String translatedName = tr(p['name']).toLowerCase();
      bool matchesSearch = translatedName.contains(searchQuery.toLowerCase());
      return matchesCat && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        title: Text(tr("marketplace_title"), style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [_buildCartBadge(cart)],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildCategoryFilter(),
          _buildProductGrid(filteredProducts, cart),
          if (cart.items.isNotEmpty) _buildCheckoutBar(cart),
        ],
      ),
    );
  }

  Widget _buildCartBadge(CartProvider cart) {
    return IconButton(
      onPressed: () => _showReviewOrderDialog(cart),
      icon: Badge(
        label: Text("${cart.items.length}"),
        isLabelVisible: cart.items.isNotEmpty,
        backgroundColor: Colors.orange,
        child: const Icon(Icons.shopping_cart_outlined),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: TextField(
        onChanged: (val) => setState(() => searchQuery = val),
        decoration: InputDecoration(
          hintText: tr("search_hint"),
          prefixIcon: const Icon(Icons.search, color: Color(0xFF1B5E20)),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    final List<String> cats = ["all", "seeds", "tools", "pesticides"];
    return SizedBox(
      height: 50,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: cats.map((cat) {
          bool isSelected = selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(tr(cat)),
              selected: isSelected,
              selectedColor: const Color(0xFF1B5E20).withOpacity(0.2),
              onSelected: (val) => setState(() => selectedCategory = cat),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildProductGrid(List filteredProducts, CartProvider cart) {
    return Expanded(
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, childAspectRatio: 0.72, crossAxisSpacing: 12, mainAxisSpacing: 12,
        ),
        itemCount: filteredProducts.length,
        itemBuilder: (context, index) {
          final product = filteredProducts[index];
          final bool isInCart = cart.items.containsKey(product['name']);
          final int qty = isInCart ? cart.items[product['name']]['qty'] : 0;

          return Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  Icon(product['img'], size: 50, color: const Color(0xFF1B5E20)),
                  const SizedBox(height: 10),
                  Text(tr(product['name']), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text("₹${product['price']}", style: const TextStyle(color: Color(0xFF1B5E20), fontWeight: FontWeight.bold)),
                  const Spacer(),
                  if (!isInCart)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => cart.addToCart(product),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1B5E20),
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                        ),
                        child: Text(tr("add_btn")),
                      ),
                    )
                  else
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFF1B5E20)),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove, size: 18),
                            onPressed: () => cart.removeFromCart(product['name']),
                          ),
                          Text("$qty", style: const TextStyle(fontWeight: FontWeight.bold)),
                          IconButton(
                            icon: const Icon(Icons.add, size: 18),
                            onPressed: () => cart.addToCart(product),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCheckoutBar(CartProvider cart) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(tr("total_price_label"), style: const TextStyle(color: Colors.grey, fontSize: 12)),
              Text("₹${cart.totalPrice}", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20))),
            ],
          ),
          ElevatedButton(
            onPressed: () => _showReviewOrderDialog(cart),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange[800],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            child: Text(tr("review_cart_btn"), style: const TextStyle(fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  void _showReviewOrderDialog(CartProvider cart) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: const EdgeInsets.all(25),
          height: MediaQuery.of(context).size.height * 0.75,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(tr("review_order_title"), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                ],
              ),
              const Divider(),
              Expanded(
                child: cart.items.isEmpty 
                  ? Center(child: Text(tr("empty_cart_msg")))
                  : ListView(
                      children: cart.items.values.map((item) => ListTile(
                        leading: Icon(item['img'], color: const Color(0xFF1B5E20)),
                        title: Text(tr(item['name']), style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("₹${item['price']} x ${item['qty']}"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text("₹${item['price'] * item['qty']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                              onPressed: () {
                                cart.deleteItem(item['name']);
                                setModalState(() {});
                                if (cart.items.isEmpty) Navigator.pop(context);
                              },
                            ),
                          ],
                        ),
                      )).toList(),
                    ),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(tr("total_payable_label"), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text("₹${cart.totalPrice}", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20))),
                  ],
                ),
              ),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    openCheckout(cart.totalPrice.toInt());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B5E20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: Text(tr("proceed_pay_btn"), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}