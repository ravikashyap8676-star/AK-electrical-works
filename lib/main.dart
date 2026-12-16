import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const AKElectricalWorksApp());
}

const Color orange = Color(0xFFFF8A00);
const Color dark = Color(0xFF111111);
const String defaultOwnerPin = '122026';
const String defaultStaffPin = '1234';
const String ownerPinStorageKey = 'ak_owner_pin_v1';
const String staffPinStorageKey = 'ak_staff_pin_v1';
const String productsStorageKey = 'ak_products_v1';
const String transactionsStorageKey = 'ak_transactions_v1';
const String warrantiesStorageKey = 'ak_warranties_v1';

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
  bool isStaff = false;
  bool loading = true;
  bool cloudBusy = false;
  String cloudStatus = 'Cloud backup not connected';
  String language = 'English';
  String selectedCategory = 'All Parts';

  final TextEditingController homeSearch = TextEditingController();
  final TextEditingController shopSearch = TextEditingController();
  final List<Product> products = <Product>[];
  final List<Map<String, dynamic>> transactions = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> warranties = <Map<String, dynamic>>[];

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
    _loadBusinessRecords();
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

  Future<void> _loadBusinessRecords() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tx = prefs.getString(transactionsStorageKey);
      final war = prefs.getString(warrantiesStorageKey);
      if (tx != null) {
        final decoded = jsonDecode(tx);
        if (decoded is List) transactions.addAll(decoded.whereType<Map>().map((e) => Map<String, dynamic>.from(e)));
      }
      if (war != null) {
        final decoded = jsonDecode(war);
        if (decoded is List) warranties.addAll(decoded.whereType<Map>().map((e) => Map<String, dynamic>.from(e)));
      }
    } catch (e) { debugPrint('Business records load error: $e'); }
    if (mounted) setState(() {});
  }

  Future<void> _saveBusinessRecords() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(transactionsStorageKey, jsonEncode(transactions));
    await prefs.setString(warrantiesStorageKey, jsonEncode(warranties));
  }

  double get _totalSales => transactions.where((e) => e['type'] == 'Sale').fold(0.0, (a, e) => a + ((e['amount'] as num?)?.toDouble() ?? 0));
  double get _totalPurchases => transactions.where((e) => e['type'] == 'Purchase').fold(0.0, (a, e) => a + ((e['amount'] as num?)?.toDouble() ?? 0));
  double get _totalExpenses => transactions.where((e) => e['type'] == 'Expense').fold(0.0, (a, e) => a + ((e['amount'] as num?)?.toDouble() ?? 0));

  Future<void> _addBusinessEntry(String type) async {
    if (!isOwner && (type == 'Expense' || type == 'Purchase' || type == 'Purchase Return')) {
      _message('This entry is available to Owner only.'); return;
    }
    final party = TextEditingController();
    final amount = TextEditingController();
    final qty = TextEditingController(text: '1');
    final note = TextEditingController();
    String? productId;
    final stockTypes = <String>{'Order In', 'Order Out', 'Sale', 'Purchase', 'Sales Return', 'Purchase Return'};
    final bool needsProduct = stockTypes.contains(type);
    await showDialog<void>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) => AlertDialog(
      title: Text('$type Entry'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (needsProduct) DropdownButtonFormField<String>(value: productId, isExpanded: true, decoration: const InputDecoration(labelText: 'Product'), items: products.map((p) => DropdownMenuItem(value: p.id, child: Text('${p.name} (${p.model})'))).toList(), onChanged: (v) => refresh(() => productId = v)),
        TextField(controller: party, decoration: const InputDecoration(labelText: 'Customer / Supplier / Party')),
        if (needsProduct) TextField(controller: qty, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantity')),
        TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Amount (₹)')),
        TextField(controller: note, decoration: const InputDecoration(labelText: 'Note / Reference')),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), FilledButton(onPressed: () async {
        final q = int.tryParse(qty.text.trim()) ?? 1; final a = double.tryParse(amount.text.trim()) ?? 0;
        if (needsProduct && (productId == null || q < 1)) { _message('Select product and valid quantity.'); return; }
        if (a < 0) { _message('Enter valid amount.'); return; }
        if (needsProduct) {
          final i = products.indexWhere((p) => p.id == productId);
          if (i >= 0) {
            final add = type == 'Order In' || type == 'Purchase' || type == 'Sales Return';
            final remove = type == 'Order Out' || type == 'Sale' || type == 'Purchase Return';
            final next = products[i].stock + (add ? q : (remove ? -q : 0));
            if (next < 0) { _message('Not enough stock. Available: ${products[i].stock}'); return; }
            products[i] = products[i].copyWith(stock: next); await _saveProducts();
          }
        }
        transactions.insert(0, {'id': DateTime.now().microsecondsSinceEpoch.toString(), 'type': type, 'party': party.text.trim(), 'productId': productId, 'quantity': q, 'amount': a, 'note': note.text.trim(), 'date': DateTime.now().toIso8601String()});
        await _saveBusinessRecords(); if (mounted) { setState(() {}); Navigator.pop(ctx); _message('$type saved successfully.'); }
      }, child: const Text('Save Entry'))],
    )));
    party.dispose(); amount.dispose(); qty.dispose(); note.dispose();
  }

  Future<void> _addWarranty() async {
    final customer = TextEditingController(); final phone = TextEditingController(); final product = TextEditingController(); final serial = TextEditingController();
    String period = '6 Months';
    await showDialog<void>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) => AlertDialog(title: const Text('Warranty Registration'), content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
      TextField(controller: customer, decoration: const InputDecoration(labelText: 'Customer name')),
      TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone number')),
      TextField(controller: product, decoration: const InputDecoration(labelText: 'Product / Model')),
      TextField(controller: serial, decoration: const InputDecoration(labelText: 'Bill / Serial number')),
      DropdownButtonFormField<String>(value: period, decoration: const InputDecoration(labelText: 'Warranty'), items: const [DropdownMenuItem(value: '3 Months', child: Text('3 Months')), DropdownMenuItem(value: '6 Months', child: Text('6 Months'))], onChanged: (v) => refresh(() => period = v ?? '6 Months')),
    ])), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), FilledButton(onPressed: () async { if (customer.text.trim().isEmpty || product.text.trim().isEmpty) { _message('Customer and product are required.'); return; } warranties.insert(0, {'customer': customer.text.trim(), 'phone': phone.text.trim(), 'product': product.text.trim(), 'serial': serial.text.trim(), 'period': period, 'date': DateTime.now().toIso8601String()}); await _saveBusinessRecords(); if (mounted) { setState(() {}); Navigator.pop(ctx); } }, child: const Text('Save Warranty'))]})));
    customer.dispose(); phone.dispose(); product.dispose(); serial.dispose();
  }

  Future<void> _shareBackup() async {
    final backup = jsonEncode({'app': 'AK ELECTRICAL WORKS', 'version': 2, 'products': products.map((p) => p.toJson()).toList(), 'transactions': transactions, 'warranties': warranties, 'createdAt': DateTime.now().toIso8601String()});
    await Share.share(backup, subject: 'AK ELECTRICAL WORKS Backup JSON');
  }

  Future<void> _restoreBackup() async {
    if (!isOwner) { _message('Only Owner can restore backup.'); return; }
    final controller = TextEditingController();
    await showDialog<void>(context: context, builder: (ctx) => AlertDialog(title: const Text('Restore Backup'), content: TextField(controller: controller, maxLines: 8, decoration: const InputDecoration(hintText: 'Paste backup JSON here')), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), FilledButton(onPressed: () async { try { final data = jsonDecode(controller.text) as Map<String, dynamic>; final ps = (data['products'] as List).map((e) => Product.fromJson(Map<String, dynamic>.from(e))).toList(); final ts = (data['transactions'] as List? ?? []).map((e) => Map<String, dynamic>.from(e)).toList(); final ws = (data['warranties'] as List? ?? []).map((e) => Map<String, dynamic>.from(e)).toList(); products..clear()..addAll(ps); transactions..clear()..addAll(ts); warranties..clear()..addAll(ws); await _saveProducts(); await _saveBusinessRecords(); if (mounted) { setState(() {}); Navigator.pop(ctx); _message('Backup restored.'); } } catch (_) { _message('Invalid backup JSON.'); } }, child: const Text('Restore'))]));
    controller.dispose();
  }

  Future<bool> _saveProducts() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final saved = await prefs.setString(
        productsStorageKey,
        jsonEncode(products.map((Product item) => item.toJson()).toList()),
      );
      if (!saved) {
        _message('Product save failed on this phone.');
      }
      return saved;
    } catch (error) {
      _message('Could not save products: $error');
      return false;
    }
  }

  Future<void> _connectCloudAccount({required bool createAccount}) async {
    if (!isOwner) {
      _message('Only Owner can connect the cloud account.');
      return;
    }
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final credentials = await showDialog<List<String>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(createAccount ? 'Create Owner Cloud Account' : 'Owner Cloud Login'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: emailController, keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email')),
          const SizedBox(height: 10),
          TextField(controller: passwordController, obscureText: true,
            decoration: const InputDecoration(labelText: 'Password (minimum 6 characters)')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () {
            final email = emailController.text.trim();
            final password = passwordController.text;
            if (email.isEmpty || password.length < 6) return;
            Navigator.pop(ctx, [email, password]);
          }, child: Text(createAccount ? 'Create Account' : 'Sign In')),
        ],
      ),
    );
    emailController.dispose();
    passwordController.dispose();
    if (credentials == null) return;
    try {
      setState(() { cloudBusy = true; cloudStatus = 'Connecting...'; });
      if (createAccount) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: credentials[0], password: credentials[1]);
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: credentials[0], password: credentials[1]);
      }
      if (mounted) setState(() => cloudStatus = 'Connected: ${FirebaseAuth.instance.currentUser?.email ?? ''}');
      _message('Owner cloud account connected.');
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => cloudStatus = 'Cloud login failed');
      _message(e.message ?? e.code);
    } catch (e) {
      if (mounted) setState(() => cloudStatus = 'Cloud connection failed');
      _message('Cloud connection failed: $e');
    } finally {
      if (mounted) setState(() => cloudBusy = false);
    }
  }

  DocumentReference<Map<String, dynamic>> _cloudBackupDocument() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Please sign in to the Owner cloud account first.');
    return FirebaseFirestore.instance
        .collection('users').doc(user.uid)
        .collection('backups').doc('ak_electrical_works');
  }

  Future<void> _replaceCloudCollection(
    String collectionName,
    List<Map<String, dynamic>> records,
    String Function(Map<String, dynamic> record, int index) documentId,
  ) async {
    final collection = _cloudBackupDocument().collection(collectionName);
    // Write the complete new copy first. Only after every write succeeds do we
    // remove stale documents, so a failed upload cannot wipe the previous copy.
    final desiredIds = <String>{};
    for (var start = 0; start < records.length; start += 400) {
      final batch = FirebaseFirestore.instance.batch();
      final slice = records.skip(start).take(400).toList();
      for (var offset = 0; offset < slice.length; offset++) {
        final index = start + offset;
        final record = Map<String, dynamic>.from(slice[offset]);
        record['backupIndex'] = index;
        final id = documentId(record, index);
        if (id.isEmpty) throw StateError('A record in $collectionName has an empty ID.');
        desiredIds.add(id);
        batch.set(collection.doc(id), record);
      }
      await batch.commit();
    }
    final oldRecords = await collection.get();
    final staleRecords = oldRecords.docs
        .where((doc) => !desiredIds.contains(doc.id))
        .toList();
    for (var start = 0; start < staleRecords.length; start += 400) {
      final batch = FirebaseFirestore.instance.batch();
      for (final doc in staleRecords.skip(start).take(400)) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }

  Future<void> _uploadCloudBackup() async {
    if (!isOwner) { _message('Only Owner can upload a cloud backup.'); return; }
    if (FirebaseAuth.instance.currentUser == null) {
      _message('First connect the Owner cloud account.');
      return;
    }
    if (products.isEmpty) {
      final confirmEmpty = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Upload empty product list?'),
          content: const Text('There are no products on this phone. Continuing will clear the old cloud product list. Upload anyway?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Continue')),
          ],
        ),
      );
      if (confirmEmpty != true) return;
    }
    try {
      setState(() { cloudBusy = true; cloudStatus = 'Uploading backup...'; });
      await _replaceCloudCollection('products', products.map((p) => p.toJson()).toList(),
          (record, index) => record['id'].toString());
      await _replaceCloudCollection('transactions', transactions,
          (record, index) => (record['id'] ?? 'transaction_$index').toString());
      await _replaceCloudCollection('warranties', warranties,
          (record, index) => 'warranty_$index');
      await _cloudBackupDocument().set({
        'app': 'AK ELECTRICAL WORKS',
        'schemaVersion': 1,
        'productCount': products.length,
        'transactionCount': transactions.length,
        'warrantyCount': warranties.length,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (mounted
