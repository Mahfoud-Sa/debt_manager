import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:abdoon/features/bills/data/models/bill_model.dart';
import 'package:abdoon/features/bills/presentation/cubit/bills_cubit.dart';
import 'package:abdoon/features/bills/presentation/screens/create_bill_screen.dart';
import 'package:abdoon/features/bills/presentation/screens/bill_details_screen.dart';
import 'package:abdoon/core/l10n/app_localizations.dart';

class BillsScreen extends StatelessWidget {
  const BillsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate('bills')),
        actions: [
          PopupMenuButton<BillType?>(
            icon: const Icon(Icons.filter_list),
            onSelected: (type) => context.read<BillsCubit>().filterByType(type),
            itemBuilder: (context) => [
              PopupMenuItem(value: null, child: Text(l10n.translate('all'))),
              PopupMenuItem(
                value: BillType.credit,
                child: Text(l10n.translate('credit')),
              ),
              PopupMenuItem(
                value: BillType.debit,
                child: Text(l10n.translate('debit')),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: l10n.translate('search_bills'),
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
              ),
              onChanged: (value) =>
                  context.read<BillsCubit>().searchBills(value),
            ),
          ),
          Expanded(
            child: BlocBuilder<BillsCubit, BillsState>(
              builder: (context, state) {
                if (state is BillsLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is BillsError) {
                  return Center(child: Text(state.message));
                }
                if (state is BillsLoaded) {
                  if (state.filteredBills.isEmpty) {
                    return Center(child: Text(l10n.translate('no_bills')));
                  }
                  return ListView.builder(
                    itemCount: state.filteredBills.length,
                    itemBuilder: (context, index) {
                      final bill = state.filteredBills[index];
                      return ListTile(
                        title: Text(bill.name),
                        subtitle: Text(
                          '${DateFormat('yyyy-MM-dd HH:mm').format(bill.createdAt)} - ${l10n.translate(bill.type.name)}',
                        ),
                        trailing: Text(
                          '\$${bill.totalPrice.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BillDetailsScreen(bill: bill),
                          ),
                        ),
                      );
                    },
                  );
                }
                return const SizedBox();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreateBillScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
