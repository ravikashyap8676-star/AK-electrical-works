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

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'model': model,
        'category': category,
        'price': price,
        'stock': stock,
      };

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] ?? '').toString(),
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
  String accountType = 'Retail';
  String language = 'English';
  String selectedCategory = 'All Parts';

  final TextEditingController search = TextEditingController();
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
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? saved = prefs.getString(productsStorageKey);
      if (saved != null) {
        final dynamic decoded = jsonDecode(saved);
        if (decoded is List) {
          products
            ..clear()
            ..addAll(
              decoded
                  .whereType<Map>()
                  .map((dynamic item) => Product.fromJson(
                        Map<String, dynamic>.from(item),
                      )),
            );
        }
      }
    } catch (error) {
      debugPrint('Could not load saved products: $error');
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  Future<void> _saveProducts() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        productsStorageKey,
        jsonEncode(products.map((Product p) => p.toJson()).toList()),
      );
    } catch (error) {
      _message('Could not save products: $error');
    }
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

  void _message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  Future<void> _ownerLogin() async {
    final TextEditingController pinController = TextEditingController();

    final bool? accepted = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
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
        );
      },
    );

    pinController.dispose();

    if (!mounted) return;
    if (accepted == true) {
      setState(() => isOwner = true);
      _message('Owner mode enabled.');
    } else if (accepted == null) {
      return;
    } else if (accepted == false) {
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
    setState(() {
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
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter refreshDialog) {
            return AlertDialog(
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
                      decoration: const InputDecoration(
                        labelText: 'Category',
                      ),
                      items: categories
                          .where((entry) => entry.key != 'All Parts')
                          .map(
                            (entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.key),
                            ),
                          )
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
                      decoration: const InputDecoration(
                        labelText: 'Selling price (₹) *',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: stockController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Stock quantity *',
                      ),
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
                    final int? stock =
                        int.tryParse(stockController.text.trim());

                    if (name.isEmpty) {
                      refreshDialog(
                        () => errorMessage = 'Please enter product name.',
                      );
                      return;
                    }
                    if (price == null || price < 0) {
                      refreshDialog(
                        () => errorMessage = 'Enter a valid selling price.',
                      );
                      return;
                    }
                    if (stock == null || stock < 0) {
                      refreshDialog(
                        () => errorMessage = 'Enter a valid stock quantity.',
                      );
                      return;
                    }

                    if (product == null) {
                      products.add(
                        Product(
                          id: DateTime.now().microsecondsSinceEpoch.toString(),
                          name: name,
                          model: modelController.text.trim(),
                          category: category,
                          price: price,
                          stock: stock,
                        ),
                      );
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
            );
          },
        );
      },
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
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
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

  @override
  Widget build(BuildContext context) {
    // Explicit List<Widget> prevents the List<dynamic> / IndexedStack error.
    final List<Widget> pages = <Widget>[
      _home(),
      _shop(),
      _orders(),
      _account(),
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
              () => language = language == 'English' ? 'हिंदी' : 'English',
            ),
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
          ? const Center(
              child: CircularProgressIndicator(color: orange),
            )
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

  Widget _home() {
    final bool hindi = language == 'हिंदी';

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
          controller: search,
          onSubmitted: _searchFromHome,
          decoration: InputDecoration(
            hintText: hindi
                ? 'पार्ट्स या मोबाइल मॉडल खोजें...'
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
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                hindi ? 'आपके मोबाइल की हर जरूरत' : 'Everything Your Mobile Needs',
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Quality Parts • Trusted Service',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          hindi ? 'कैटेगरी चुनें' : 'Shop by Category',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            childAspectRatio: .85,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemBuilder: (BuildContext context, int index) {
            final MapEntry<String, IconData> item = categories[index];
            return InkWell(
              onTap: () => _openCategory(item.key),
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
                  children: <Widget>[
                    Icon(item.value, color: orange, size: 27),
                    const SizedBox(height: 7),
                    Text(
                      item.key,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        Text(
          hindi ? 'खरीदारी का प्रकार' : 'Choose Account Type',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        SegmentedButton<String>(
          segments: const <ButtonSegment<String>>[
            ButtonSegment<String>(
              value: 'Retail',
              label: Text('Retail'),
              icon: Icon(Icons.person),
            ),
            ButtonSegment<String>(
              value: 'Wholesale',
              label: Text('Wholesale'),
              icon: Icon(Icons.store),
            ),
          ],
          selected: <String>{accountType},
          onSelectionChanged: (Set<String> value) {
            setState(() => accountType = value.first);
          },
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
      ],
    );
  }

  Widget _shop() {
    final List<Product> items = visibleProducts;

    return Column(
      children: <Widget>[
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
            children: <Widget>[
              _categoryChip('All Parts'),
              ...categories
                  .where((MapEntry<String, IconData> item) =>
                      item.key != 'All Parts')
                  .map((MapEntry<String, IconData> item) =>
                      _categoryChip(item.key)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  selectedCategory,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '${items.length} products',
                style: const TextStyle(color: Colors.white60),
              ),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.inventory_2_outlined,
                          color: orange,
                          size: 54,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'No products added yet',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Owner can login to add the first product.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70),
                        ),
                        if (isOwner) ...<Widget>[
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: () => _showProductDialog(),
                            icon: const Icon(Icons.add),
                            label: const Text('Add Product'),
                            style: FilledButton.styleFrom(
                              backgroundColor: orange,
                              foregroundColor: dark,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (BuildContext context, int index) {
                    final Product product = items[index];
                    return Card(
                      color: const Color(0xFF202020),
                      child: ListTile(
                        onTap: isOwner
                            ? () => _showProductDialog(product: product)
                            : null,
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFF493018),
                          child: Icon(
                            Icons.phone_android,
                            color: orange,
                          ),
                        ),
                        title: Text(
                          product.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${product.model.isEmpty ? product.category : '${product.model} • ${product.category}'}'
                          '\nStock: ${product.stock}'
                          '${isOwner ? '  •  Tap to edit' : ''}',
                        ),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              '₹${product.price.toStringAsFixed(0)}',
                              style: const TextStyle(
                                color: orange,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            if (isOwner)
                              PopupMenuButton<String>(
                                onSelected: (String value) {
                                  if (value == 'edit') {
                                    _showProductDialog(product: product);
                                  } else if (value == 'delete') {
                                    _deleteProduct(product);
                                  }
                                },
                                itemBuilder: (BuildContext context) =>
                                    const <PopupMenuEntry<String>>[
                                  PopupMenuItem<String>(
                                    value: 'edit',
                                    child: Text('Edit'),
                                  ),
                                  PopupMenuItem<String>(
                                    value: 'delete',
                                    child: Text('Delete'),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _categoryChip(String category) {
    final bool selected = selectedCategory == category;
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

  Widget _orders() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(
              Icons.receipt_long_outlined,
              color: orange,
              size: 58,
            ),
            const SizedBox(height: 14),
            const Text(
              'Orders',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your orders will appear here when order management is added.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => setState(() => tab = 1),
              icon: const Icon(Icons.storefront),
              label: const Text('Go to Shop'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _account() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        const CircleAvatar(
          radius: 38,
          backgroundColor: Color(0xFF493018),
          child: Icon(Icons.person, color: orange, size: 42),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'AK ELECTRICAL WORKS',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: Text(
            isOwner ? 'Owner mode' : 'Staff / Viewer mode',
            style: TextStyle(
              color: isOwner ? orange : Colors.white70,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Card(
          color: const Color(0xFF202020),
          child: Column(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.inventory_2, color: orange),
                title: const Text('Total Products'),
                trailing: Text('${products.length}'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.admin_panel_settings, color: orange),
                title: const Text('Account Access'),
                subtitle: Text(
                  isOwner
                      ? 'Owner can add, edit, delete products and change prices.'
                      : 'Staff can view products. Price editing is disabled.',
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.lock_outline, color: orange),
                title: Text(isOwner ? 'Owner Logout' : 'Owner Login'),
                onTap: isOwner
                    ? () {
                        setState(() => isOwner = false);
                        _message('Owner mode disabled.');
                      }
                    : _ownerLogin,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'AK ELECTRICAL WORKS',
            style: TextStyle(color: Colors.white38, fontSize: 12),
          ),
        ),
      ],
    );
  }
}
