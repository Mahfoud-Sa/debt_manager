import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:abdoon/features/bills/data/models/bill_model.dart';
import 'package:abdoon/features/bills/domain/services/pdf_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:abdoon/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:abdoon/core/l10n/app_localizations.dart';

class BillDetailsScreen extends StatelessWidget {
  final Bill bill;

  const BillDetailsScreen({super.key, required this.bill});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate('bill_details')),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () async {
              final settingsState = context.read<SettingsCubit>().state;
              if (settingsState is SettingsLoaded) {
                final pdfService = PdfService();
                await pdfService.generateAndPrintPdf(
                  bill,
                  settingsState.settings,
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(l10n.translate('settings_saved')),
                  ), // Reusing settings_saved for now or adding a new one
                );
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${l10n.translate('bill_name')}: ${bill.name}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '${l10n.translate('bill_type')}: ${l10n.translate(bill.type.name)}',
            ),
            Text(
              '${l10n.translate('date')}: ${DateFormat('yyyy-MM-dd HH:mm').format(bill.createdAt)}',
            ),
            const Divider(height: 32),
            Text(
              l10n.translate('items'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: bill.items.length,
                itemBuilder: (context, index) {
                  final item = bill.items[index];
                  return ListTile(
                    title: Text(item.name),
                    subtitle: Text(item.description),
                    trailing: Text('\$${item.price.toStringAsFixed(2)}'),
                  );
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
                    '${l10n.translate('total')}:',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '\$${bill.totalPrice.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
