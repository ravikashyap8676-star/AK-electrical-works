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
  final double? price;
  final int? stock;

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
      price: (json['price'] as num?)?.toDouble(),
      stock: (json['stock'] as num?)?.toInt(),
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
            final currentStock = products[i].stock ?? 0;
            final next = currentStock + (add ? q : (remove ? -q : 0));
            if (next < 0) { _message('Not enough stock. Available: $currentStock'); return; }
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
    final customer = TextEditingController();
    final phone = TextEditingController();
    final product = TextEditingController();
    final serial = TextEditingController();
    String period = '6 Months';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          title: const Text('Warranty Registration'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TextField(
                  controller: customer,
                  decoration: const InputDecoration(labelText: 'Customer name'),
                ),
                TextField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone number'),
                ),
                TextField(
                  controller: product,
                  decoration: const InputDecoration(labelText: 'Product / Model'),
                ),
                TextField(
                  controller: serial,
                  decoration: const InputDecoration(labelText: 'Bill / Serial number'),
                ),
                DropdownButtonFormField<String>(
                  value: period,
                  decoration: const InputDecoration(labelText: 'Warranty'),
                  items: const <DropdownMenuItem<String>>[
                    DropdownMenuItem(value: '3 Months', child: Text('3 Months')),
                    DropdownMenuItem(value: '6 Months', child: Text('6 Months')),
                  ],
                  onChanged: (value) =>
                      refresh(() => period = value ?? '6 Months'),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (customer.text.trim().isEmpty ||
                    product.text.trim().isEmpty) {
                  _message('Customer and product are required.');
                  return;
                }

                warranties.insert(0, <String, dynamic>{
                  'customer': customer.text.trim(),
                  'phone': phone.text.trim(),
                  'product': product.text.trim(),
                  'serial': serial.text.trim(),
                  'period': period,
                  'date': DateTime.now().toIso8601String(),
                });

                await _saveBusinessRecords();
                if (mounted) {
                  setState(() {});
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Save Warranty'),
            ),
          ],
        ),
      ),
    );

    customer.dispose();
    phone.dispose();
    product.dispose();
    serial.dispose();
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
      if (mounted) setState(() => cloudStatus = 'Last upload successful');
      _message('Cloud backup uploaded successfully.');
    } catch (e) {
      if (mounted) setState(() => cloudStatus = 'Upload failed');
      _message('Cloud upload failed: $e');
    } finally {
      if (mounted) setState(() => cloudBusy = false);
    }
  }

  Future<List<Map<String, dynamic>>> _readCloudCollection(String name) async {
    final snapshot = await _cloudBackupDocument().collection(name).get();
    final docs = snapshot.docs.toList()
      ..sort((a, b) => ((a.data()['backupIndex'] as num?)?.toInt() ?? 0)
          .compareTo((b.data()['backupIndex'] as num?)?.toInt() ?? 0));
    return docs.map((doc) {
      final data = Map<String, dynamic>.from(doc.data());
      data.remove('backupIndex');
      return data;
    }).toList();
  }

  Future<void> _downloadCloudBackup() async {
    if (!isOwner) { _message('Only Owner can restore a cloud backup.'); return; }
    if (FirebaseAuth.instance.currentUser == null) {
      _message('First connect the Owner cloud account.');
      return;
    }
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore Cloud Backup?'),
        content: const Text('This replaces the products, transactions and warranties on this phone with the cloud copy. Share a local backup first if needed.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Restore')),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      setState(() { cloudBusy = true; cloudStatus = 'Downloading backup...'; });
      final snapshot = await _cloudBackupDocument().get();
      if (!snapshot.exists) throw StateError('No cloud backup found for this account.');
      final remoteProducts = (await _readCloudCollection('products'))
          .map((e) => Product.fromJson(e)).toList();
      final remoteTransactions = await _readCloudCollection('transactions');
      final remoteWarranties = await _readCloudCollection('warranties');
      products..clear()..addAll(remoteProducts);
      transactions..clear()..addAll(remoteTransactions);
      warranties..clear()..addAll(remoteWarranties);
      await _saveProducts();
      await _saveBusinessRecords();
      if (mounted) {
        setState(() => cloudStatus = 'Cloud backup restored');
        _message('Cloud backup restored to this phone.');
      }
    } catch (e) {
      if (mounted) setState(() => cloudStatus = 'Restore failed');
      _message('Cloud restore failed: $e');
    } finally {
      if (mounted) setState(() => cloudBusy = false);
    }
  }

  Future<void> _disconnectCloudAccount() async {
    if (!isOwner) { _message('Only Owner can disconnect the cloud account.'); return; }
    await FirebaseAuth.instance.signOut();
    if (mounted) setState(() => cloudStatus = 'Cloud account disconnected');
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

  Future<String> _storedPin(String key, String fallback) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(key) ?? fallback;
  }

  Future<void> _ownerLogin() async {
    final TextEditingController pinController = TextEditingController();
    final String correctPin = await _storedPin(ownerPinStorageKey, defaultOwnerPin);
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
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, pinController.text.trim() == correctPin), child: const Text('Login')),
        ],
      ),
    );
    pinController.dispose();
    if (!mounted) return;
    if (accepted == true) {
      setState(() { isOwner = true; isStaff = false; });
      _message('Owner mode enabled.');
    } else if (accepted == false) {
      _message('Incorrect Owner PIN.');
    }
  }

  Future<void> _staffLogin() async {
    final TextEditingController pinController = TextEditingController();
    final String correctPin = await _storedPin(staffPinStorageKey, defaultStaffPin);
    final bool? accepted = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Staff Login'),
        content: TextField(
          controller: pinController,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Staff PIN'),
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, pinController.text.trim() == correctPin), child: const Text('Login')),
        ],
      ),
    );
    pinController.dispose();
    if (!mounted) return;
    if (accepted == true) {
      setState(() { isOwner = false; isStaff = true; });
      _message('Staff mode enabled. Selling prices are read-only.');
    } else if (accepted == false) {
      _message('Incorrect Staff PIN.');
    }
  }

  Future<void> _changePin({required bool changeOwner}) async {
    if (!isOwner) { _message('Only Owner can change PINs.'); return; }
    final TextEditingController newPin = TextEditingController();
    final TextEditingController confirmPin = TextEditingController();
    final bool? saved = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(changeOwner ? 'Change Owner PIN' : 'Change Staff PIN'),
        content: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
          TextField(controller: newPin, obscureText: true, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'New PIN')),
          const SizedBox(height: 10),
          TextField(controller: confirmPin, obscureText: true, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Confirm new PIN')),
        ]),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          FilledButton(onPressed: () {
            final String value = newPin.text.trim();
            if (value.length < 4 || value.length > 8 || !RegExp(r'^\d+$').hasMatch(value)) {
              _message('PIN must be 4 to 8 digits.'); return;
            }
            if (value != confirmPin.text.trim()) { _message('PINs do not match.'); return; }
            Navigator.pop(dialogContext, true);
          }, child: const Text('Save PIN')),
        ],
      ),
    );
    if (saved == true) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(changeOwner ? ownerPinStorageKey : staffPinStorageKey, newPin.text.trim());
      if (mounted) _message(changeOwner ? 'Owner PIN changed.' : 'Staff PIN changed.');
    }
    newPin.dispose(); confirmPin.dispose();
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
    if (!isOwner && !isStaff) {
      _message('Please login as Owner or Staff to add products.');
      return;
    }
    if (product != null && !isOwner) {
      _message('Only Owner can edit existing products or change prices.');
      return;
    }

    final TextEditingController nameController =
        TextEditingController(text: product?.name ?? '');
    final TextEditingController modelController =
        TextEditingController(text: product?.model ?? '');
    final TextEditingController priceController = TextEditingController(
      text: product?.price?.toStringAsFixed(0) ?? '',
    );
    final TextEditingController stockController = TextEditingController(
      text: product?.stock?.toString() ?? '',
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
                // Owner can enter price and quantity while creating OR editing.
                // Staff can create a product record, but never sees these fields.
                if (isOwner) ...<Widget>[
                  TextField(
                    controller: priceController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Selling price (₹) — Owner only',
                      hintText: 'Enter selling price',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: stockController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Stock quantity — Owner only',
                      hintText: 'Enter quantity',
                    ),
                  ),
                ] else ...<Widget>[
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Price and quantity are managed by the Owner.',
                      style: TextStyle(color: Colors.orangeAccent),
                    ),
                  ),
                ],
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
                // Empty values stay unset (null), never silently become zero.
                final String priceText = priceController.text.trim();
                final String stockText = stockController.text.trim();
                final double? price = !isOwner
                    ? product?.price
                    : (priceText.isEmpty
                        ? product?.price
                        : double.tryParse(priceText));
                final int? stock = !isOwner
                    ? product?.stock
                    : (stockText.isEmpty
                        ? product?.stock
                        : int.tryParse(stockText));

                if (name.isEmpty) {
                  refreshDialog(
                      () => errorMessage = 'Please enter product name.');
                  return;
                }
                if (isOwner && priceText.isNotEmpty &&
                    (price == null || price < 0)) {
                  refreshDialog(
                      () => errorMessage = 'Enter a valid selling price.');
                  return;
                }
                if (isOwner && stockText.isNotEmpty &&
                    (stock == null || stock < 0)) {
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
                    price: isOwner ? price : null,
                    stock: isOwner ? stock : null,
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

                final didSave = await _saveProducts();
                if (!mounted) return;
                if (!didSave) return;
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
                    '${product.category} • Stock: ${product.stock?.toString() ?? 'Not set'}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.price == null
                        ? 'Price not set'
                        : '₹${product.price!.toStringAsFixed(0)}',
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
    final actions = <(String, IconData)>[
      ('Order In', Icons.move_to_inbox), ('Order Out', Icons.outbox),
      ('Sale', Icons.point_of_sale), ('Purchase', Icons.shopping_cart),
      ('Sales Return', Icons.assignment_return), ('Purchase Return', Icons.keyboard_return),
      ('Expense', Icons.money_off),
    ];
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Business Management', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.7, children: [
        _summaryTile('Sales', _totalSales, Icons.trending_up), _summaryTile('Purchases', _totalPurchases, Icons.shopping_bag), _summaryTile('Expenses', _totalExpenses, Icons.receipt), _summaryTile('Net (basic)', _totalSales - _totalPurchases - _totalExpenses, Icons.account_balance_wallet),
      ]),
      const SizedBox(height: 16),
      const Text('Entries', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 2.4, children: actions.map((a) => FilledButton.tonalIcon(onPressed: () => _addBusinessEntry(a.$1), icon: Icon(a.$2), label: Text(a.$1))).toList()),
      const SizedBox(height: 8),
      Card(child: ListTile(leading: const Icon(Icons.verified_user, color: orange), title: const Text('Warranty Registration'), subtitle: Text('${warranties.length} records'), trailing: const Icon(Icons.chevron_right), onTap: _addWarranty)),
      Card(child: ListTile(leading: const Icon(Icons.backup, color: orange), title: const Text('Share Backup'), subtitle: const Text('Products, transactions and warranty records'), onTap: _shareBackup)),
      if (isOwner) Card(child: ListTile(leading: const Icon(Icons.restore, color: orange), title: const Text('Restore Backup'), subtitle: const Text('Paste previously shared backup JSON'), onTap: _restoreBackup)),
      const SizedBox(height: 12),
      const Text('Recent Activity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      if (transactions.isEmpty) const Padding(padding: EdgeInsets.all(20), child: Text('No entries yet.')),
      ...transactions.take(50).map((e) => Card(child: ListTile(leading: const Icon(Icons.receipt_long, color: orange), title: Text('${e['type']} • ₹${(e['amount'] as num? ?? 0).toStringAsFixed(2)}'), subtitle: Text('${e['party'] ?? ''}  ${e['date'] ?? ''}\n${e['note'] ?? ''}'), isThreeLine: true))),
      const SizedBox(height: 12),
      const Text('Warranty Records', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ...warranties.take(30).map((w) => Card(child: ListTile(leading: const Icon(Icons.verified, color: orange), title: Text('${w['customer']} • ${w['product']}'), subtitle: Text('${w['phone']} • ${w['period']} • ${w['date']}')))),
    ]);
  }

  Widget _summaryTile(String title, double value, IconData icon) => Card(color: const Color(0xFF202020), child: Padding(padding: const EdgeInsets.all(10), child: Row(children: [Icon(icon, color: orange), const SizedBox(width: 8), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)), Text('₹${value.toStringAsFixed(0)}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold))]))])));

  Widget _accountPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        ClipOval(child: Image.asset('assets/ak_logo.png', width: 112, height: 112, fit: BoxFit.cover)),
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
          child: Column(children: <Widget>[
            ListTile(
              leading: const Icon(Icons.admin_panel_settings, color: orange),
              title: const Text('Account access'),
              subtitle: Text(isOwner ? 'Owner mode active' : (isStaff ? 'Staff mode active' : 'Viewer mode')),
              trailing: TextButton(
                onPressed: (isOwner || isStaff) ? () => setState(() { isOwner = false; isStaff = false; }) : _ownerLogin,
                child: Text((isOwner || isStaff) ? 'Logout' : 'Owner Login'),
              ),
            ),
            if (!isOwner && !isStaff)
              Align(alignment: Alignment.centerRight, child: TextButton(onPressed: _staffLogin, child: const Text('Staff Login'))),
          ]),
        ),
        if (isOwner) ...<Widget>[
          Card(color: const Color(0xFF202020), child: ListTile(leading: const Icon(Icons.key, color: orange), title: const Text('Change Owner PIN'), trailing: const Icon(Icons.chevron_right), onTap: () => _changePin(changeOwner: true))),
          Card(color: const Color(0xFF202020), child: ListTile(leading: const Icon(Icons.groups, color: orange), title: const Text('Change Staff PIN'), trailing: const Icon(Icons.chevron_right), onTap: () => _changePin(changeOwner: false))),
        ],
        if (isOwner) ...<Widget>[
          const SizedBox(height: 12),
          const Text('Firebase Cloud Backup', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Card(color: const Color(0xFF202020), child: Column(children: [
            ListTile(
              leading: const Icon(Icons.cloud, color: orange),
              title: const Text('Owner Cloud Account'),
              subtitle: Text(FirebaseAuth.instance.currentUser?.email ?? cloudStatus),
              trailing: cloudBusy ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2)) : null,
            ),
            if (FirebaseAuth.instance.currentUser == null) ...[
              ListTile(leading: const Icon(Icons.login), title: const Text('Sign in to existing account'), enabled: !cloudBusy, onTap: () => _connectCloudAccount(createAccount: false)),
              ListTile(leading: const Icon(Icons.person_add_alt_1), title: const Text('Create Owner cloud account'), enabled: !cloudBusy, onTap: () => _connectCloudAccount(createAccount: true)),
            ] else ...[
              ListTile(leading: const Icon(Icons.cloud_upload), title: const Text('Upload local data to cloud'), enabled: !cloudBusy, onTap: _uploadCloudBackup),
              ListTile(leading: const Icon(Icons.cloud_download), title: const Text('Restore data from cloud'), enabled: !cloudBusy, onTap: _downloadCloudBackup),
              ListTile(leading: const Icon(Icons.logout), title: const Text('Disconnect cloud account'), enabled: !cloudBusy, onTap: _disconnectCloudAccount),
            ],
          ])),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6), child: Text('Cloud backup is manual. Local data continues to work offline. Restore replaces this phone data.', style: TextStyle(color: Colors.white60, fontSize: 12))),
        ],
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
            subtitle: Text('AK Electrical Works • 1.1.0'),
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
        title: Row(
          children: <Widget>[
            ClipOval(
              child: Image.asset(
                'assets/ak_logo.png',
                width: 44,
                height: 44,
                fit: BoxFit.cover,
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
            tooltip: (isOwner || isStaff) ? 'Logout' : 'Owner login',
            onPressed: (isOwner || isStaff)
                ? () => setState(() { isOwner = false; isStaff = false; })
                : _ownerLogin,
            icon: Icon(
              isOwner ? Icons.admin_panel_settings : (isStaff ? Icons.badge : Icons.lock_outline),
              color: (isOwner || isStaff) ? orange : null,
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
      floatingActionButton: tab == 1 && (isOwner || isStaff)
          ? FloatingActionButton.extended(
              backgroundColor: orange,
              foregroundColor: dark,
              onPressed: () => _showProductDialog(),
              icon: const Icon(Icons.add),
              label: Text(isOwner ? 'Add Product' : 'Add Product (Price by Owner)'),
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
