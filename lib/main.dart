import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AKElectricalWorksApp());
}

const Color orange = Color(0xFFFF8A00);
const Color dark = Color(0xFF111111);
const String ownerPin = '2580';
const String productsStorageKey = 'ak_products_v1';

class Product {
  const Product({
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

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'model': model,
        'category': category,
        'price': price,
        'stock': stock,
      };

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] ?? DateTime.now().microsecondsSinceEpoch).toString(),
      name: (json['name'] ?? '').toString(),
      model: (json['model'] ?? '').toString(),
      category: (json['category'] ?? 'Accessories').toString(),
      price: (json['price'] as num?)?.toDouble() ?? 0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
    );
  }

  Product copyWith({
    String? name,
    String? model,
    String? category,
    double? price,
    int? stock,
  }) {
    return Product(
      id: id,
      name: name ?? this.name,
      model: model ?? this.model,
      category: category ?? this.category,
      price: price ?? this.price,
      stock: stock ?? this.stock,
    );
  }
}

class AKElectricalWorksApp extends StatelessWidget {
  const AKElectricalWorksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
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
        appBarTheme: const AppBarTheme(
          backgroundColor: dark,
          foregroundColor: Colors.white,
        ),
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
  String language = 'English';
  String selectedCategory = 'All Parts';

  final TextEditingController homeSearch = TextEditingController();
  final TextEditingController shopSearch = TextEditingController();
  final List<Product> products = <Product>[];

  static const List<MapEntry<String, IconData>> categories =
      <MapEntry<String, IconData>>[
    MapEntry('Displays', Icons.phone_android),
    MapEntry('Batteries', Icons.battery_charging_full),
    MapEntry('Charging', Icons.bolt),
    MapEntry('Back Glass', Icons.layers),
    MapEntry('Cables', Icons.cable),
    MapEntry('Accessories', Icons.headphones),
    MapEntry('Repairing', Icons.build),
    MapEntry('All Parts', Icons.grid_view),
  ];

  bool get hindi => language == 'हिंदी';

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    homeSearch.dispose();
    shopSearch.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? saved = prefs.getString(productsStorageKey);
      if (saved != null && saved.isNotEmpty) {
        final dynamic decoded = jsonDecode(saved);
        if (decoded is List) {
          products
            ..clear()
            ..addAll(decoded.whereType<Map>().map(
              (dynamic item) => Product.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            ));
        }
      }
    } catch (error) {
      debugPrint('Could not load products: $error');
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _saveProducts() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        productsStorageKey,
        jsonEncode(products.map((Product item) => item.toJson()).toList()),
      );
    } catch (error) {
      _message('Could not save products: $error');
    }
  }

  void _message(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  List<Product> get visibleProducts {
    final String query = shopSearch.text.trim().toLowerCase();
    return products.where((Product product) {
      final bool categoryMatches = selectedCategory == 'All Parts' ||
          product.category == selectedCategory;
      final bool searchMatches = query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.model.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query);
      return categoryMatches && searchMatches;
    }).toList();
  }

  Future<void> _ownerLogin() async {
    final TextEditingController pinController = TextEditingController();
    final bool? accepted = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Owner Login'),
        content: TextField(
          controller: pinController,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Owner PIN'),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              dialogContext,
              pinController.text.trim() == ownerPin,
            ),
            child: const Text('Login'),
          ),
        ],
      ),
    );
    pinController.dispose();
    if (!mounted) return;
    if (accepted == true) {
      setState(() => isOwner = true);
      _message('Owner mode enabled.');
    } else if (accepted == false) {
      _message('Incorrect Owner PIN.');
    }
  }

  void _openCategory(String category) {
    setState(() {
      selectedCategory = category;
      shopSearch.clear();
      tab = 1;
    });
  }

  void _searchFromHome(String value) {
    setState(() {
      shopSearch.text = value;
      selectedCategory = 'All Parts';
      tab = 1;
    });
  }

  Future<void> _showProductDialog({Product? product}) async {
    if (!isOwner) {
      _message('Only Owner can add, edit or change product prices.');
      return;
    }

    final TextEditingController nameController =
        TextEditingController(text: product?.name ?? '');
    final TextEditingController modelController =
        TextEditingController(text: product?.model ?? '');
    final TextEditingController priceController = TextEditingController(
      text: product == null ? '' : product.price.toStringAsFixed(0),
    );
    final TextEditingController stockController = TextEditingController(
      text: (product?.stock ?? 1).toString(),
    );
    String category = product?.category ?? 'Displays';
    String? errorMessage;

    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => StatefulBuilder(
        builder: (BuildContext context, StateSetter refreshDialog) =>
            AlertDialog(
          title: Text(product == null ? 'Add New Product' : 'Edit Product'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TextField(
                  controller: nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Product name *',
                    hintText: 'e.g. Samsung Display',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: modelController,
                  decoration: const InputDecoration(
                    labelText: 'Mobile model',
                    hintText: 'e.g. A14 / Y20',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: category,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: categories
                      .where((MapEntry<String, IconData> item) =>
                          item.key != 'All Parts')
                      .map((MapEntry<String, IconData> item) =>
                          DropdownMenuItem<String>(
                            value: item.key,
                            child: Text(item.key),
                          ))
                      .toList(),
                  onChanged: (String? value) {
                    if (value != null) {
                      refreshDialog(() => category = value);
                    }
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: priceController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration:
                      const InputDecoration(labelText: 'Selling price (₹) *'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: stockController,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Stock quantity *'),
                ),
                if (errorMessage != null) ...<Widget>[
                  const SizedBox(height: 10),
                  Text(
                    errorMessage!,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ],
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: orange,
                foregroundColor: dark,
              ),
              onPressed: () async {
                final String name = nameController.text.trim();
                final double? price =
                    double.tryParse(priceController.text.trim());
                final int? stock = int.tryParse(stockController.text.trim());

                if (name.isEmpty) {
                  refreshDialog(
                      () => errorMessage = 'Please enter product name.');
                  return;
                }
                if (price == null || price < 0) {
                  refreshDialog(
                      () => errorMessage = 'Enter a valid selling price.');
                  return;
                }
                if (stock == null || stock < 0) {
                  refreshDialog(
                      () => errorMessage = 'Enter a valid stock quantity.');
                  return;
                }

                if (product == null) {
                  products.add(Product(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    name: name,
                    model: modelController.text.trim(),
                    category: category,
                    price: price,
                    stock: stock,
                  ));
                } else {
                  final int index = products.indexWhere(
                    (Product item) => item.id == product.id,
                  );
                  if (index != -1) {
                    products[index] = product.copyWith(
                      name: name,
                      model: modelController.text.trim(),
                      category: category,
                      price: price,
                      stock: stock,
                    );
                  }
                }

                await _saveProducts();
                if (!mounted) return;
                setState(() {});
                Navigator.pop(dialogContext);
                _message(product == null
                    ? 'Product added successfully.'
                    : 'Product updated successfully.');
              },
              child: const Text('Save Product'),
            ),
          ],
        ),
      ),
    );

    nameController.dispose();
    modelController.dispose();
    priceController.dispose();
    stockController.dispose();
  }

  Future<void> _deleteProduct(Product product) async {
    if (!isOwner) {
      _message('Only Owner can delete products.');
      return;
    }
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Delete Product?'),
        content: Text('Delete "${product.name}" from the product list?'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      setState(() {
        products.removeWhere((Product item) => item.id == product.id);
      });
      await _saveProducts();
      _message('Product deleted.');
    }
  }

  Widget _homePage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text(
          hindi
              ? 'AK ELECTRICAL WORKS में आपका स्वागत है'
              : 'Welcome to AK ELECTRICAL WORKS',
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          hindi
              ? 'मोबाइल पार्ट्स • एक्सेसरीज • रिपेयरिंग'
              : 'Mobile Parts • Accessories • Repairing',
          style: const TextStyle(color: Colors.white70),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: homeSearch,
          textInputAction: TextInputAction.search,
          onSubmitted: _searchFromHome,
          decoration: InputDecoration(
            hintText: hindi
                ? 'पार्ट्स या मोबाइल मॉडल खोजें...'
                : 'Search parts or phone model...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: IconButton(
              icon: const Icon(Icons.arrow_forward),
              onPressed: () => _searchFromHome(homeSearch.text),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              colors: <Color>[Color(0xFF663600), Color(0xFF1C160F)],
            ),
            border: Border.all(color: orange),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'AK ELECTRICAL WORKS',
                style: TextStyle(
                  color: orange,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                hindi
                    ? 'सभी मोबाइल पार्ट्स और एक्सेसरीज उपलब्ध'
                    : 'All Mobile Parts & Accessories Available',
                style: const TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 14),
              Text(
                '${products.length} ${hindi ? 'प्रोडक्ट उपलब्ध' : 'products listed'}',
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          hindi ? 'कैटेगरी चुनें' : 'Browse Categories',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.7,
          ),
          itemBuilder: (BuildContext context, int index) {
            final MapEntry<String, IconData> item = categories[index];
            return Card(
              color: const Color(0xFF202020),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _openCategory(item.key),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    children: <Widget>[
                      Icon(item.value, color: orange),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.key,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _productCard(Product product) {
    return Card(
      color: const Color(0xFF202020),
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: <Widget>[
            CircleAvatar(
              backgroundColor: orange.withValues(alpha: 0.16),
              child: const Icon(Icons.phone_android, color: orange),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  if (product.model.isNotEmpty)
                    Text('Model: ${product.model}',
                        style: const TextStyle(color: Colors.white70)),
                  Text(
                    '${product.category} • Stock: ${product.stock}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹${product.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: orange,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            if (isOwner) ...<Widget>[
              IconButton(
                tooltip: 'Edit product',
                onPressed: () => _showProductDialog(product: product),
                icon: const Icon(Icons.edit_outlined, color: orange),
              ),
              IconButton(
                tooltip: 'Delete product',
                onPressed: () => _deleteProduct(product),
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _shopPage() {
    final List<Product> items = visibleProducts;
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: TextField(
            controller: shopSearch,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: hindi ? 'प्रोडक्ट खोजें...' : 'Search products...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: shopSearch.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        shopSearch.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: categories.map((MapEntry<String, IconData> item) {
              final bool selected = selectedCategory == item.key;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(item.key),
                  selected: selected,
                  selectedColor: orange,
                  onSelected: (_) =>
                      setState(() => selectedCategory = item.key),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Text(
                    products.isEmpty
                        ? (hindi
                            ? 'अभी कोई प्रोडक्ट नहीं है। Owner Login करके जोड़ें।'
                            : 'No products yet. Owner Login to add products.')
                        : (hindi
                            ? 'कोई प्रोडक्ट नहीं मिला।'
                            : 'No matching products found.'),
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: items.length,
                  itemBuilder: (BuildContext context, int index) =>
                      _productCard(items[index]),
                ),
        ),
      ],
    );
  }

  Widget _ordersPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        const Text(
          'Orders',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Card(
          color: const Color(0xFF202020),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: <Widget>[
                const Icon(Icons.receipt_long, size: 46, color: orange),
                const SizedBox(height: 12),
                Text(
                  hindi
                      ? 'ऑर्डर मैनेजमेंट जल्द जोड़ा जाएगा।'
                      : 'Order management will be added in a future update.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  hindi
                      ? 'अभी Shop टैब से प्रोडक्ट और स्टॉक देखें।'
                      : 'For now, view products and stock in the Shop tab.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _accountPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        const CircleAvatar(
          radius: 34,
          backgroundColor: orange,
          child: Icon(Icons.store, color: dark, size: 34),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'AK ELECTRICAL WORKS',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
          ),
        ),
        const SizedBox(height: 20),
        Card(
          color: const Color(0xFF202020),
          child: ListTile(
            leading: const Icon(Icons.admin_panel_settings, color: orange),
            title: const Text('Account access'),
            subtitle: Text(isOwner ? 'Owner mode active' : 'Staff / Viewer mode'),
            trailing: TextButton(
              onPressed: isOwner
                  ? () => setState(() => isOwner = false)
                  : _ownerLogin,
              child: Text(isOwner ? 'Logout' : 'Owner Login'),
            ),
          ),
        ),
        Card(
          color: const Color(0xFF202020),
          child: ListTile(
            leading: const Icon(Icons.language, color: orange),
            title: const Text('Language'),
            subtitle: Text(language),
            trailing: TextButton(
              onPressed: () => setState(() {
                language = hindi ? 'English' : 'हिंदी';
              }),
              child: Text(hindi ? 'English' : 'हिंदी'),
            ),
          ),
        ),
        const Card(
          color: Color(0xFF202020),
          child: ListTile(
            leading: Icon(Icons.info_outline, color: orange),
            title: Text('App version'),
            subtitle: Text('AK Electrical Works • 1.0.0'),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Note: Product prices and product changes are restricted to Owner mode in this app.',
          style: TextStyle(color: Colors.white60),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = <Widget>[
      _homePage(),
      _shopPage(),
      _ordersPage(),
      _accountPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: <Widget>[
            CircleAvatar(
              backgroundColor: orange,
              child: Text(
                'AK',
                style: TextStyle(
                  color: dark,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'AK ELECTRICAL WORKS',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => setState(
              () => language = hindi ? 'English' : 'हिंदी',
            ),
            child: Text(
              hindi ? 'EN' : 'हिंदी',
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
          : IndexedStack(
              index: tab,
              children: pages,
            ),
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
        onDestinationSelected: (int value) => setState(() => tab = value),
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            label: 'Shop',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}
