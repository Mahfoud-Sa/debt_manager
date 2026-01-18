import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/account.dart';
import '../cubits/account_cubit.dart';
import 'account_details_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Accounts',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: BlocBuilder<AccountCubit, AccountState>(
        builder: (context, state) {
          if (state is AccountLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is AccountLoaded) {
            if (state.accounts.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 80,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No accounts yet',
                      style: TextStyle(color: Colors.grey[600], fontSize: 18),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () => _showAccountDialog(context),
                      child: const Text('Add Your First Account'),
                    ),
                  ],
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.accounts.length,
              itemBuilder: (context, index) {
                final account = state.accounts[index];
                return _AccountCard(account: account);
              },
            );
          } else if (state is AccountError) {
            return Center(child: Text('Error: ${state.message}'));
          }
          return const SizedBox();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAccountDialog(context),
        label: const Text('New Account'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  void _showAccountDialog(BuildContext context, {Account? account}) {
    final nameController = TextEditingController(text: account?.name);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(account == null ? 'Add Account' : 'Edit Account'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'Account Name',
            hintText: 'e.g. Personal, Business, Client A',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                if (account == null) {
                  final newAccount = Account(
                    id: const Uuid().v4(),
                    name: nameController.text,
                    createdAt: DateTime.now(),
                  );
                  context.read<AccountCubit>().addAccount(newAccount);
                } else {
                  final updatedAccount = Account(
                    id: account.id,
                    name: nameController.text,
                    createdAt: account.createdAt,
                  );
                  context.read<AccountCubit>().updateAccount(updatedAccount);
                }
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  final Account account;

  const _AccountCard({required this.account});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AccountDetailsPage(account: account),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.account_balance,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      account.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      'Created on ${DateFormat('MMM dd, yyyy').format(account.createdAt)}',
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    // Re-calling the dialog from here is tricky since we are in a sub-widget
                    // but for simplicity, we can just use a callback or provide the method
                    _HomePageStateAccess.showAccountDialog(
                      context,
                      account: account,
                    );
                  } else if (value == 'delete') {
                    _showDeleteConfirm(context);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'edit', child: Text('Edit')),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirm(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Account?'),
        content: Text(
          'This will permanently delete "${account.name}" and all its entries.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<AccountCubit>().deleteAccount(account.id);
              Navigator.pop(dialogContext);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

// Helper to access the showAccountDialog from the card
class _HomePageStateAccess {
  static void showAccountDialog(BuildContext context, {Account? account}) {
    final homePage = context.findAncestorWidgetOfExactType<HomePage>();
    if (homePage != null) {
      // This is a bit hacky, but works for this simple structure
      // Ideally move the dialog logic to a separate service or higher level
      final nameController = TextEditingController(text: account?.name);
      showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(account == null ? 'Add Account' : 'Edit Account'),
          content: TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Account Name',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  if (account == null) {
                    final newAccount = Account(
                      id: const Uuid().v4(),
                      name: nameController.text,
                      createdAt: DateTime.now(),
                    );
                    context.read<AccountCubit>().addAccount(newAccount);
                  } else {
                    final updatedAccount = Account(
                      id: account.id,
                      name: nameController.text,
                      createdAt: account.createdAt,
                    );
                    context.read<AccountCubit>().updateAccount(updatedAccount);
                  }
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      );
    }
  }
}
