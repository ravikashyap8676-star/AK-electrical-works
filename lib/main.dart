import 'package:flutter/material.dart';

void main() => runApp(const AKElectricalWorksApp());
const orange = Color(0xFFFF8A00);
const dark = Color(0xFF111111);

class Product {
  Product({required this.name, required this.model, required this.category, required this.price, required this.stock});
  final String name, model, category;
  final double price;
  final int stock;
}

class AKElectricalWorksApp extends StatelessWidget {
  const AKElectricalWorksApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'AK ELECTRICAL WORKS', debugShowCheckedModeBanner: false,
    theme: ThemeData(brightness: Brightness.dark, scaffoldBackgroundColor: dark,
      colorScheme: ColorScheme.fromSeed(seedColor: orange, brightness: Brightness.dark), useMaterial3: true),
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
  String accountType = 'Retail', language = 'English', selectedCategory = 'All Parts';
  final search = TextEditingController(), shopSearch = TextEditingController();
  final List<Product> products = [];
  final categories = const <(String, IconData)>[
    ('Displays', Icons.phone_android), ('Batteries', Icons.battery_charging_full),
    ('Charging', Icons.bolt), ('Back Glass', Icons.layers), ('Cables', Icons.cable),
    ('Accessories', Icons.headphones), ('Repairing', Icons.build), ('All Parts', Icons.grid_view),
  ];
  @override
  void dispose() { search.dispose(); shopSearch.dispose(); super.dispose(); }

  void openCategory(String category) => setState(() {
    selectedCategory = category; tab = 1; shopSearch.clear();
  });

  List<Product> get visibleProducts {
    final q = shopSearch.text.trim().toLowerCase();
    return products.where((p) =>
      (selectedCategory == 'All Parts' || p.category == selectedCategory) &&
      (q.isEmpty || p.name.toLowerCase().contains(q) || p.model.toLowerCase().contains(q) || p.category.toLowerCase().contains(q))
    ).toList();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [_home(), _shop(), _placeholder('Orders', 'Your orders will appear here.'), _placeholder('Account', 'Sign-in and account features can be connected next.')];
    return Scaffold(
      appBar: AppBar(title: const Row(children: [
        CircleAvatar(backgroundColor: orange, child: Text('AK', style: TextStyle(color: dark, fontWeight: FontWeight.w900))),
        SizedBox(width: 10), Expanded(child: Text('AK ELECTRICAL WORKS', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900))),
      ]), actions: [
        TextButton(onPressed: () => setState(() => language = language == 'English' ? 'हिंदी' : 'English'), child: Text(language == 'English' ? 'हिंदी' : 'EN', style: const TextStyle(color: orange))),
        IconButton(onPressed: () => _msg('Cart feature is not connected yet.'), icon: const Icon(Icons.shopping_cart_outlined)),
      ]),
      body: IndexedStack(index: tab, children: pages),
      floatingActionButton: tab == 1 ? FloatingActionButton.extended(
        backgroundColor: orange, foregroundColor: dark, onPressed: _showAddProductDialog,
        icon: const Icon(Icons.add), label: const Text('Add Product')) : null,
      bottomNavigationBar: NavigationBar(backgroundColor: const Color(0xFF1C1C1C), selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v), destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.storefront_outlined), label: 'Shop'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Orders'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Account'),
        ]),
    );
  }

  Widget _home() {
    final hi = language == 'हिंदी';
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(hi ? 'AK ELECTRICAL WORKS में आपका स्वागत है' : 'Welcome to AK ELECTRICAL WORKS', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
      const SizedBox(height: 6), Text(hi ? 'मोबाइल पार्ट्स • एक्सेसरीज • रिपेयरिंग' : 'Mobile Parts • Accessories • Repairing', style: const TextStyle(color: Colors.white70)),
      const SizedBox(height: 16),
      TextField(controller: search, onSubmitted: _searchFromHome, decoration: InputDecoration(
        hintText: hi ? 'पार्ट्स या मोबाइल मॉडल खोजें...' : 'Search parts or phone model...', prefixIcon: const Icon(Icons.search),
        suffixIcon: IconButton(icon: const Icon(Icons.arrow_forward), onPressed: () => _searchFromHome(search.text)),
        filled: true, fillColor: const Color(0xFF242424), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none))),
      const SizedBox(height: 18),
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(colors: [Color(0xFF663600), Color(0xFF1C160F)]), border: Border.all(color: orange)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('AK ELECTRICAL WORKS', style: TextStyle(color: orange, fontWeight: FontWeight.w900, letterSpacing: 1)),
          const SizedBox(height: 8), Text(hi ? 'आपके मोबाइल की हर जरूरत' : 'Everything Your Mobile Needs', style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5), const Text('Quality Parts • Trusted Service', style: TextStyle(color: Colors.white70)),
        ])),
      const SizedBox(height: 20), Text(hi ? 'कैटेगरी चुनें' : 'Shop by Category', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: categories.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, childAspectRatio: .85, crossAxisSpacing: 8, mainAxisSpacing: 8),
        itemBuilder: (context, i) { final c = categories[i]; return InkWell(onTap: () => openCategory(c.$1), borderRadius: BorderRadius.circular(12),
          child: Container(decoration: BoxDecoration(color: const Color(0xFF202020), borderRadius: BorderRadius.circular(12), border: Border.all(color: orange.withOpacity(.5))),
            padding: const EdgeInsets.all(6), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(c.$2, color: orange, size: 27), const SizedBox(height: 7), Text(c.$1, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
            ]))); }),
      const SizedBox(height: 20), Text(hi ? 'खरीदारी का प्रकार' : 'Choose Account Type', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10), SegmentedButton<String>(segments: const [
        ButtonSegment(value: 'Retail', label: Text('Retail'), icon: Icon(Icons.person)), ButtonSegment(value: 'Wholesale', label: Text('Wholesale'), icon: Icon(Icons.store)),
      ], selected: {accountType}, onSelectionChanged: (v) => setState(() => accountType = v.first)),
      const SizedBox(height: 8), Text(accountType == 'Retail' ? 'Retail prices are visible to all customers.' : 'Wholesale prices require shopkeeper login and admin approval.', style: const TextStyle(color: Colors.white70, fontSize: 12)),
      const SizedBox(height: 16), OutlinedButton.icon(onPressed: () => _msg('Repair booking form will be added later.'), icon: const Icon(Icons.build, color: orange), label: const Text('Book Mobile Repairing'),
        style: OutlinedButton.styleFrom(foregroundColor: orange, side: const BorderSide(color: orange), padding: const EdgeInsets.symmetric(vertical: 14))),
    ]);
  }

  void _searchFromHome(String value) { shopSearch.text = value; openCategory('All Parts'); }

  Widget _shop() => Column(children: [
    Padding(padding: const EdgeInsets.fromLTRB(16, 14, 16, 8), child: TextField(controller: shopSearch, onChanged: (_) => setState(() {}), decoration: InputDecoration(
      hintText: 'Search product name or model', prefixIcon: const Icon(Icons.search),
      suffixIcon: IconButton(onPressed: () { shopSearch.clear(); setState(() {}); }, icon: const Icon(Icons.clear)),
      filled: true, fillColor: const Color(0xFF242424), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)))),
    SizedBox(height: 48, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
      _categoryChip('All Parts'), ...categories.where((c) => c.$1 != 'All Parts').map((c) => _categoryChip(c.$1)),
    ])),
    Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 4), child: Row(children: [Expanded(child: Text(selectedCategory, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))), Text('${visibleProducts.length} products', style: const TextStyle(color: Colors.white60))])),
    Expanded(child: visibleProducts.isEmpty ? Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.inventory_2_outlined, color: orange, size: 54), const SizedBox(height: 12), const Text('No products added yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8), const Text('Tap “Add Product” to add your first item.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
      const SizedBox(height: 16), FilledButton.icon(onPressed: _showAddProductDialog, icon: const Icon(Icons.add), label: const Text('Add Product'), style: FilledButton.styleFrom(backgroundColor: orange, foregroundColor: dark)),
    ]))) : ListView.separated(padding: const EdgeInsets.fromLTRB(16, 8, 16, 90), itemCount: visibleProducts.length, separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) { final p = visibleProducts[index]; return Card(color: const Color(0xFF202020), child: ListTile(
        leading: const CircleAvatar(backgroundColor: Color(0xFF493018), child: Icon(Icons.phone_android, color: orange)),
        title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${p.model.isEmpty ? p.category : '${p.model} • ${p.category}'}\nStock: ${p.stock}'), isThreeLine: true,
        trailing: Text('₹${p.price.toStringAsFixed(0)}', style: const TextStyle(color: orange, fontWeight: FontWeight.bold, fontSize: 16)),
      )); })),
  ]);

  Widget _categoryChip(String category) { final selected = selectedCategory == category; return Padding(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5), child: ChoiceChip(
    label: Text(category), selected: selected, selectedColor: orange, labelStyle: TextStyle(color: selected ? dark : Colors.white), onSelected: (_) => setState(() => selectedCategory = category))); }

  Future<void> _showAddProductDialog() async {
    final name = TextEditingController(), model = TextEditingController(), price = TextEditingController(), stock = TextEditingController(text: '1');
    String category = 'Displays'; String? error;
    await showDialog<void>(context: context, builder: (dialogContext) => StatefulBuilder(builder: (context, refresh) => AlertDialog(
      title: const Text('Add New Product'), content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Product name *', hintText: 'e.g. Samsung Display')),
        TextField(controller: model, decoration: const InputDecoration(labelText: 'Mobile model (optional)', hintText: 'e.g. A14 / Y20')),
        const SizedBox(height: 12), DropdownButtonFormField<String>(value: category, isExpanded: true, decoration: const InputDecoration(labelText: 'Category'),
          items: categories.where((c) => c.$1 != 'All Parts').map((c) => DropdownMenuItem(value: c.$1, child: Text(c.$1))).toList(), onChanged: (v) { if (v != null) refresh(() => category = v); }),
        TextField(controller: price, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Selling price (₹) *')),
        TextField(controller: stock, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stock quantity')),
        if (error != null) ...[const SizedBox(height: 8), Text(error!, style: const TextStyle(color: Colors.redAccent))],
      ])), actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
        FilledButton(style: FilledButton.styleFrom(backgroundColor: orange, foregroundColor: dark), onPressed: () {
          final productName = name.text.trim(), productPrice = double.tryParse(price.text.trim()), quantity = int.tryParse(stock.text.trim());
          if (productName.isEmpty || productPrice == null || productPrice < 0 || quantity == null || quantity < 0) { refresh(() => error = 'Enter product name, valid price and stock quantity.'); return; }
          setState(() { products.add(Product(name: productName, model: model.text.trim(), category: category, price: productPrice, stock: quantity)); selectedCategory = 'All Parts'; shopSearch.clear(); tab = 1; });
          Navigator.pop(dialogContext); _msg('Product added successfully.');
        }, child: const Text('Save Product')),
      ])));
    name.dispose(); model.dispose(); price.dispose(); stock.dispose();
  }

  Widget _placeholder(String title, String desc) => Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
    const Icon(Icons.construction, color: orange, size: 48), const SizedBox(height: 12), Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8), Text(desc, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
  ])));
  void _msg(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
lib/main.dart
