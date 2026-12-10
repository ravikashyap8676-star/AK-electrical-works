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
            children: [
              TextField(
                controller: customer,
                decoration: const InputDecoration(
                  labelText: 'Customer name',
                ),
              ),
              TextField(
                controller: phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                ),
              ),
              TextField(
                controller: product,
                decoration: const InputDecoration(
                  labelText: 'Product / Model',
                ),
              ),
              TextField(
                controller: serial,
                decoration: const InputDecoration(
                  labelText: 'Bill / Serial number',
                ),
              ),
              DropdownButtonFormField<String>(
                value: period,
                decoration: const InputDecoration(
                  labelText: 'Warranty',
                ),
                items: const [
                  DropdownMenuItem(
                    value: '3 Months',
                    child: Text('3 Months'),
                  ),
                  DropdownMenuItem(
                    value: '6 Months',
                    child: Text('6 Months'),
                  ),
                ],
                onChanged: (value) {
                  refresh(() {
                    period = value ?? '6 Months';
                  });
                },
              ),
            ],
          ),
        ),
        actions: [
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

              warranties.insert(0, {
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
