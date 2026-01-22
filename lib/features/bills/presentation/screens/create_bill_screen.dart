import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:abdoon/features/bills/data/models/bill_model.dart';
import 'package:abdoon/features/bills/presentation/cubit/bills_cubit.dart';
import 'package:abdoon/features/items/data/models/item_model.dart';
import 'package:abdoon/features/items/presentation/cubit/items_cubit.dart';
import 'package:abdoon/core/l10n/app_localizations.dart';

class CreateBillScreen extends StatefulWidget {
  const CreateBillScreen({super.key});

  @override
  State<CreateBillScreen> createState() => _CreateBillScreenState();
}

class _CreateBillScreenState extends State<CreateBillScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  BillType _type = BillType.debit;
  final List<Item> _selectedItems = [];

  double get _totalPrice =>
      _selectedItems.fold(0, (sum, item) => sum + item.price);

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _createBill() {
    if (_formKey.currentState!.validate()) {
      if (_selectedItems.isEmpty) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.translate('please_select_item'))),
        );
        return;
      }

      final bill = Bill(
        id: const Uuid().v4(),
        name: _nameController.text,
        type: _type,
        totalPrice: _totalPrice,
        createdAt: DateTime.now(),
        items: List.from(_selectedItems),
      );

      context.read<BillsCubit>().createBill(bill);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.translate('create_bill'))),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Bill Name'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<BillType>(
                initialValue: _type,
                decoration: const InputDecoration(labelText: 'Bill Type'),
                items: BillType.values.map((type) {
                  return DropdownMenuItem(value: type, child: Text(type.name));
                }).toList(),
                onChanged: (value) => setState(() => _type = value!),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.translate('select_items'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Expanded(
                child: BlocBuilder<ItemsCubit, ItemsState>(
                  builder: (context, state) {
                    if (state is ItemsLoaded) {
                      return ListView.builder(
                        itemCount: state.items.length,
                        itemBuilder: (context, index) {
                          final item = state.items[index];
                          final isSelected = _selectedItems.contains(item);
                          return CheckboxListTile(
                            title: Text(item.name),
                            subtitle: Text(
                              '\$${item.price.toStringAsFixed(2)}',
                            ),
                            value: isSelected,
                            onChanged: (checked) {
                              setState(() {
                                if (checked!) {
                                  _selectedItems.add(item);
                                } else {
                                  _selectedItems.remove(item);
                                }
                              });
                            },
                          );
                        },
                      );
                    }
                    return const Center(child: CircularProgressIndicator());
                  },
                ),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.translate('total_price'),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '\$${_totalPrice.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: _createBill,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
                child: Text(
                  l10n.translate('create_bill'),
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
