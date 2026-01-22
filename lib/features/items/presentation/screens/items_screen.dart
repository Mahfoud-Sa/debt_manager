import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:abdoon/features/items/data/models/item_model.dart';
import 'package:abdoon/features/items/presentation/cubit/items_cubit.dart';
import 'package:abdoon/core/l10n/app_localizations.dart';

class ItemsScreen extends StatelessWidget {
  const ItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.translate('items_management'))),
      body: BlocBuilder<ItemsCubit, ItemsState>(
        builder: (context, state) {
          if (state is ItemsLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is ItemsError) {
            return Center(child: Text(state.message));
          }
          if (state is ItemsLoaded) {
            if (state.items.isEmpty) {
              return Center(child: Text(l10n.translate('no_items')));
            }
            return ListView.builder(
              itemCount: state.items.length,
              itemBuilder: (context, index) {
                final item = state.items[index];
                return ListTile(
                  title: Text(item.name),
                  subtitle: Text(
                    '${item.price.toStringAsFixed(2)} - ${item.description}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _showItemDialog(context, item: item),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _confirmDelete(context, item),
                      ),
                    ],
                  ),
                );
              },
            );
          }
          return const SizedBox();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showItemDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showItemDialog(BuildContext context, {Item? item}) {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController(text: item?.name);
    final descriptionController = TextEditingController(
      text: item?.description,
    );
    final priceController = TextEditingController(text: item?.price.toString());
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          item == null
              ? l10n.translate('add_item')
              : l10n.translate('edit_item'),
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(labelText: l10n.translate('name')),
                validator: (value) => value == null || value.isEmpty
                    ? l10n.translate('required')
                    : null,
              ),
              TextFormField(
                controller: descriptionController,
                decoration: InputDecoration(
                  labelText: l10n.translate('description'),
                ),
              ),
              TextFormField(
                controller: priceController,
                decoration: InputDecoration(labelText: l10n.translate('price')),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.translate('required');
                  }
                  if (double.tryParse(value) == null) {
                    return l10n.translate('invalid_number');
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.translate('cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final newItem = Item(
                  id: item?.id ?? const Uuid().v4(),
                  name: nameController.text,
                  description: descriptionController.text,
                  price: double.parse(priceController.text),
                );
                if (item == null) {
                  context.read<ItemsCubit>().addItem(newItem);
                } else {
                  context.read<ItemsCubit>().updateItem(newItem);
                }
                Navigator.pop(context);
              }
            },
            child: Text(l10n.translate('save')),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, Item item) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.translate('delete_item')),
        content: Text(
          l10n.translateWithParam('confirm_delete_item', 'name', item.name),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.translate('cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<ItemsCubit>().deleteItem(item.id);
              Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text(
              l10n.translate('delete'),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
