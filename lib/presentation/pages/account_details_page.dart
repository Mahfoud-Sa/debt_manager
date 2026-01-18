import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/account.dart';
import '../../domain/entities/entry.dart';
import '../cubits/entry_cubit.dart';

class AccountDetailsPage extends StatefulWidget {
  final Account account;

  const AccountDetailsPage({super.key, required this.account});

  @override
  State<AccountDetailsPage> createState() => _AccountDetailsPageState();
}

class _AccountDetailsPageState extends State<AccountDetailsPage> {
  @override
  void initState() {
    super.initState();
    context.read<EntryCubit>().loadEntries(widget.account.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.account.name)),
      body: Column(
        children: [
          _BalanceHeader(),
          Expanded(
            child: BlocBuilder<EntryCubit, EntryState>(
              builder: (context, state) {
                if (state is EntryLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is EntryLoaded) {
                  if (state.entries.isEmpty) {
                    return Center(
                      child: Text(
                        'No entries yet',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: state.entries.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final entry = state.entries[index];
                      return _EntryTile(entry: entry);
                    },
                  );
                } else if (state is EntryError) {
                  return Center(child: Text('Error: ${state.message}'));
                }
                return const SizedBox();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEntryDialog(context),
        child: const Icon(Icons.add_chart),
      ),
    );
  }

  void _showEntryDialog(BuildContext context, {Entry? entry}) {
    final amountController = TextEditingController(
      text: entry?.amount.toString(),
    );
    final notesController = TextEditingController(text: entry?.notes);
    EntryType selectedType = entry?.type ?? EntryType.debt;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                entry == null ? 'New Entry' : 'Edit Entry',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SegmentedButton<EntryType>(
                segments: const [
                  ButtonSegment(
                    value: EntryType.debt,
                    label: Text('Debt'),
                    icon: Icon(Icons.remove_circle_outline),
                  ),
                  ButtonSegment(
                    value: EntryType.credit,
                    label: Text('Credit'),
                    icon: Icon(Icons.add_circle_outline),
                  ),
                ],
                selected: {selectedType},
                onSelectionChanged: (newSelection) {
                  setModalState(() {
                    selectedType = newSelection.first;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: amountController,
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixText: '\$ ',
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  final amount = double.tryParse(amountController.text) ?? 0;
                  if (amount > 0) {
                    if (entry == null) {
                      final newEntry = Entry(
                        id: const Uuid().v4(),
                        accountId: widget.account.id,
                        amount: amount,
                        type: selectedType,
                        notes: notesController.text,
                        createdAt: DateTime.now(),
                      );
                      context.read<EntryCubit>().addEntry(newEntry);
                    } else {
                      final updatedEntry = Entry(
                        id: entry.id,
                        accountId: widget.account.id,
                        amount: amount,
                        type: selectedType,
                        notes: notesController.text,
                        createdAt: entry.createdAt,
                      );
                      context.read<EntryCubit>().updateEntry(updatedEntry);
                    }
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                ),
                child: const Text('Save Entry'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _BalanceHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EntryCubit, EntryState>(
      builder: (context, state) {
        if (state is EntryLoaded) {
          final isPositive = state.totalBalance >= 0;
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isPositive
                    ? [const Color(0xFF4F46E5), const Color(0xFF3B82F6)]
                    : [const Color(0xFFEF4444), const Color(0xFFB91C1C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: (isPositive ? Colors.blue : Colors.red).withOpacity(
                    0.3,
                  ),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  'Total Balance',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  '${state.totalBalance >= 0 ? "+" : ""}${state.totalBalance.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  state.totalBalance >= 0 ? 'You are owed' : 'You owe',
                  style: const TextStyle(color: Colors.white60, fontSize: 14),
                ),
              ],
            ),
          );
        }
        return const SizedBox(height: 150);
      },
    );
  }
}

class _EntryTile extends StatelessWidget {
  final Entry entry;

  const _EntryTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final isCredit = entry.type == EntryType.credit;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (isCredit ? Colors.green : Colors.red).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCredit ? Icons.arrow_downward : Icons.arrow_upward,
              color: isCredit ? Colors.green : Colors.red,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.notes.isEmpty
                      ? (isCredit ? 'Credit' : 'Debt')
                      : entry.notes,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                Text(
                  DateFormat('MMM dd, hh:mm a').format(entry.createdAt),
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            '${isCredit ? "+" : "-"}${entry.amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: isCredit ? Colors.green : Colors.red,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, size: 20),
            onPressed: () => _showEntryOptions(context),
          ),
        ],
      ),
    );
  }

  void _showEntryOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (modalContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit Entry'),
              onTap: () {
                Navigator.pop(modalContext);
                // Access parent state to show dialog
                final state = context
                    .findAncestorStateOfType<_AccountDetailsPageState>();
                state?._showEntryDialog(context, entry: entry);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text(
                'Delete Entry',
                style: TextStyle(color: Colors.red),
              ),
              onTap: () {
                context.read<EntryCubit>().deleteEntry(
                  entry.id,
                  entry.accountId,
                );
                Navigator.pop(modalContext);
              },
            ),
          ],
        ),
      ),
    );
  }
}
