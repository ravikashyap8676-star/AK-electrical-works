import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const AKElectricalWorksApp());

const orange = Color(0xFFFF8A00);
const dark = Color(0xFF111111);

// Change this PIN before sharing the APK. This local PIN is a basic app gate,
// not a substitute for secure server-side authentication.
const ownerPin = '2580';

class Product {
  Product({
    required this.id,
    required this.name,
    required this.model,
    required this.category,
    required this.price,
    required this.stock,
  });

  final String id;
  final String name;
  final String model;
  final String category;
  final double price;
  final int stock;

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'model': model, 'category': category,
    'price': price, 'stock': stock,
  };

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'] as String,
    name: json['name'] as String,
    model: (json['model'] ?? '') as String,
    category: json['category'] as String,
    price: (json['price'] as num).toDouble(),
    stock: (json['stock'] as num).toInt(),
  );
}

class AKElectricalWorksApp extends StatelessWidget {
  const AKElectricalWorksApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'AK ELECTRICAL WORKS',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: orange,
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF242424),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    ),
    home: const StoreHome(),
  );
}

class StoreHome extends StatefulWidget {
  const StoreHome({super.key});
  @override
  State<StoreHome> createState() => _StoreHomeState();
}

class _StoreHomeState extends State<StoreHome> {
  int tab = 0;
  bool isOwner = false;
  bool loading = true;
  String accountType = 'Retail';
  String language = 'English';
  String selectedCategory = 'All Parts';
  final search = TextEditingController();
  final shopSearch = TextEditingController();
  final List<Product> products = [];

  final categories = const <(String, IconData)>[
    ('Displays', Icons.phone_android),
    ('Batteries', Icons.battery_charging_full),
    ('Charging', Icons.bolt),
    ('Back Glass', Icons.layers),
    ('Cables', Icons.cable),
    ('Accessories', Icons.headphones),
    ('Repairing', Icons.build),
    ('All Parts', Icons.grid_view),
  ];

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    search.dispose();
    shopSearch.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('ak_products_v1');
      if (saved != null) {
        final decoded = jsonDecode(saved) as List<dynamic>;
        products
          ..clear()
          ..addAll(decoded.map((e) =>
              Product.fromJson(Map<String, dynamic>.from(e as Map))));
      }
    } catch (_) {
      // Keep the app usable if old/corrupt local data cannot be read.
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _saveProducts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'ak_products_v1',
      jsonEncode(products.map((p) => p.toJson()).toList()),
    );
  }

  List<Product> get visibleProducts {
    final q = shopSearch.text.trim().toLowerCase();
    return products.where((p) =>
      (selectedCategory == 'All Parts' || p.category == selectedCategory) &&
      (q.isEmpty ||
        p.name.toLowerCase().contains(q) ||
        p.model.toLowerCase().contains(q) ||
        p.category.toLowerCase().contains(q))
    ).toList();
  }

  void _message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  Future<void> _ownerLogin() async {
    final pin = TextEditingController();
    final entered = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Owner Login'),
        content: TextField(
          controller: pin,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Owner PIN'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              dialogContext, pin.text.trim() == ownerPin,
            ),
            child: const Text('Login'),
          ),
        ],
      ),
    );
    pin.dispose();
    if (entered == true && mounted) {
      setState(() => isOwner = true);
      _message('Owner mode enabled.');
    } else if (entered == false) {
      // User cancelled; no change.
    } else {
      _message('Incorrect Owner PIN.');
    }
  }

  void _openCategory(String category) {
    setState(() {
      selectedCategory = category;
      tab = 1;
      shopSearch.clear();
    });
  }

  void _searchFromHome(String value) {
    shopSearch.text = value;
    _openCategory('All Parts');
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _home(),
      _shop(),
      _orders(),
      _account(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Row(children: [
          CircleAvatar(
            backgroundColor: orange,
            child: Text('AK', style: TextStyle(
              color: dark, fontWeight: FontWeight.w900,
            )),
          ),
          SizedBox(width: 10),
          Expanded(child: Text(
            'AK ELECTRICAL WORKS',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
          )),
        ]),
        actions: [
          TextButton(
            onPressed: () => setState(() =>
              language = language == 'English' ? 'हिंदी' : 'English'),
            child: Text(
              language == 'English' ? 'हिंदी' : 'EN',
              style: const TextStyle(color: orange),
            ),
          ),
          IconButton(
            tooltip: isOwner ? 'Owner logout' : 'Owner login',
            onPressed: isOwner
              ? () => setState(() => isOwner = false)
              : _ownerLogin,
            icon: Icon(
              isOwner ? Icons.admin_panel_settings : Icons.lock_outline,
              color: isOwner ? orange : null,
            ),
          ),
        ],
      ),
      body: loading
        ? const Center(child: CircularProgressIndicator(color: orange))
        : IndexedStack(index: tab, children: pages),
      floatingActionButton: tab == 1 && isOwner
        ? FloatingActionButton.extended(
            backgroundColor: orange,
            foregroundColor: dark,
            onPressed: () => _showProductDialog(),
            icon: const Icon(Icons.add),
            label: const Text('Add Product'),
          )
        : null,
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF1C1C1C),
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined), label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined), label: 'Shop',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined), label: 'Orders',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline), label: 'Account',
          ),
        ],
      ),
    );
  }

  Widget _home() {
    final hi = language == 'हिंदी';
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(
        hi ? 'AK ELECTRICAL WORKS में आपका स्वागत है'
           : 'Welcome to AK ELECTRICAL WORKS',
        style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 6),
      Text(
        hi ? 'मोबाइल पार्ट्स • एक्सेसरीज • रिपेयरिंग'
           : 'Mobile Parts • Accessories • Repairing',
        style: const TextStyle(color: Colors.white70),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: search,
        onSubmitted: _searchFromHome,
        decoration: InputDecoration(
          hintText: hi ? 'पार्ट्स या मोबाइल मॉडल खोजें...'
                       : 'Search parts or phone model...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(
            icon: const Icon(Icons.arrow_forward),
            onPressed: () => _searchFromHome(search.text),
          ),
        ),
      ),
      const SizedBox(height: 18),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            colors: [Color(0xFF663600), Color(0xFF1C160F)],
          ),
          border: Border.all(color: orange),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('AK ELECTRICAL WORKS', style: TextStyle(
              color: orange, fontWeight: FontWeight.w900, letterSpacing: 1,
            )),
            const SizedBox(height: 8),
            Text(
              hi ? 'आपके मोबाइल की हर जरूरत'
                 : 'Everything Your Mobile Needs',
              style: const TextStyle(
                fontSize: 23, fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            const Text('Quality Parts • Trusted Service',
              style: TextStyle(color: Colors.white70)),
          ],
        ),
      ),
      const SizedBox(height: 20),
      Text(hi ? 'कैटेगरी चुनें' : 'Shop by Category',
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: categories.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4, childAspectRatio: .85,
          crossAxisSpacing: 8, mainAxisSpacing: 8,
        ),
        itemBuilder: (context, i) {
          final c = categories[i];
          return InkWell(
            onTap: () => _openCategory(c.$1),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF202020),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: orange.withOpacity(.5)),
              ),
              padding: const EdgeInsets.all(6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(c.$2, color: orange, size: 27),
                  const SizedBox(height: 7),
                  Text(c.$1, textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w600,
                    )),
                ],
              ),
            ),
          );
        },
      ),
      const SizedBox(height: 20),
      Text(hi ? 'खरीदारी का प्रकार' : 'Choose Account Type',
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      SegmentedButton<String>(
        segments: const [
          ButtonSegment(value: 'Retail', label: Text('Retail'),
            icon: Icon(Icons.person)),
          ButtonSegment(value: 'Wholesale', label: Text('Wholesale'),
            icon: Icon(Icons.store)),
        ],
        selected: {accountType},
        onSelectionChanged: (v) => setState(() => accountType = v.first),
      ),
      const SizedBox(height: 8),
      Text(
        accountType == 'Retail'
          ? 'Retail prices are visible in the catalogue.'
          : 'Wholesale account approval/login is not connected yet.',
        style: const TextStyle(color: Colors.white70, fontSize: 12),
      ),
      const SizedBox(height: 16),
      OutlinedButton.icon(
        onPressed: () => _message(
          'Repair booking will be connected in the next update.',
        ),
        icon: const Icon(Icons.build, color: orange),
        label: const Text('Book Mobile Repairing'),
        style: OutlinedButton.styleFrom(
          foregroundColor: orange,
          side: const BorderSide(color: orange),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    ]);
  }

  Widget _shop() => Column(children: [
    Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: TextField(
        controller: shopSearch,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: 'Search product name or model',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(
            onPressed: () {
              shopSearch.clear();
              setState(() {});
            },
            icon: const Icon(Icons.clear),
          ),
        ),
      ),
    ),
    SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          _categoryChip('All Parts'),
          ...categories.where((c) => c.$1 != 'All Parts')
            .map((c) => _categoryChip(c.$1)),
        ],
      ),
    ),
    Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(children: [
        Expanded(child: Text(selectedCategory,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
        Text('${visibleProducts.length} products',
          style: const TextStyle(color: Colors.white60)),
      ]),
    ),
    Expanded(
      child: visibleProducts.isEmpty
        ? Center(child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.inventory_2_outlined,
                  color: orange, size: 54),
                const SizedBox(height: 12),
                const Text('No products added yet',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Owner can login to add the first product.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70)),
                if (isOwner) ...[
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => _showProductDialog(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Product'),
                    style: FilledButton.styleFrom(
                      backgroundColor: orange, foregroundColor: dark,
                    ),
                  ),
                ],
              ],
            ),
          ))
        : ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
            itemCount: visibleProducts.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final p = visibleProducts[index];
              return Card(
                color: const Color(0xFF202020),
                child: ListTile(
                  onTap: isOwner ? () => _showProductDialog(product: p) : null,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF493018),
                    child: Icon(Icons.phone_android, color: orange),
                  ),
                  title: Text(p.name,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    '${p.model.isEmpty ? p.category : '${p.model} • ${p.category}'}'
                    '\nStock: ${p.stock}'
                    '${isOwner ? '  •  Tap to edit' : ''}',
                  ),
                  isThreeLine: true,
                  trailing: Text('₹${p.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: orange, fontWeight: FontWeight.bold,
                      fontSize: 16,
                    )),
                ),
              );
            },
          ),
    ),
  ]);

  Widget _categoryChip(String category) {
    final selected = selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
      child: ChoiceChip(
        label: Text(category),
        selected: selected,
        selectedColor: orange,
        labelStyle: TextStyle(color: selected ? dark : Colors.white),
        onSelected: (_) => setState(() => selectedCategory = category),
      ),
    );
  }

  Future<void> _showProductDialog({Product? product}) async {
    if (!isOwner) {
      _message('Only Owner can add or change product prices.');
      return;
    }

    final name = TextEditingController(text: product?.name ?? '');
    final model = TextEditingController(text: product?.model ?? '');
    final price = TextEditingController(
      text: product == null ? '' : product.price.toStringAsFixed(0),
    );
    final stock = TextEditingController(
      text: (product?.stock ?? 1).toString(),
    );
    String category = product?.category ?? 'Displays';
    String? error;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: Text(product == null ? 'Add New Product' : 'Edit Product'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Product name *',
                    hintText: 'e.g. Samsung Display',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: model,
                  decoration: const InputDecoration(
                    labelText: 'Mobile model',
                    hintText: 'e.g. A14 / Y20',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: category,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: categories.where((c) => c.$1 != 'All Parts')
                    .map((c) => DropdownMenuItem(
                      value: c.$1, child: Text(c.$1),
                    )).toList(),
                  onChanged: (v) {
                    if (v != null) refresh(() => category = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: price,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Selling price (₹) *',
                  ),
                  
