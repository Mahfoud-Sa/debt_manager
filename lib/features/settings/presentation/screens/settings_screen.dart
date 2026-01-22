import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:abdoon/features/settings/data/models/settings_model.dart';
import 'package:abdoon/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:abdoon/core/l10n/app_localizations.dart';
import 'package:abdoon/core/l10n/language_cubit.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _addressController;
  late TextEditingController _phoneController;
  String? _logoPath;

  @override
  void initState() {
    super.initState();
    final state = context.read<SettingsCubit>().state;
    if (state is SettingsLoaded) {
      _nameController = TextEditingController(text: state.settings.companyName);
      _addressController = TextEditingController(
        text: state.settings.companyAddress,
      );
      _phoneController = TextEditingController(
        text: state.settings.phoneNumber,
      );
      _logoPath = state.settings.logoPath;
    } else {
      _nameController = TextEditingController();
      _addressController = TextEditingController();
      _phoneController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _logoPath = pickedFile.path;
      });
    }
  }

  void _saveSettings() {
    if (_formKey.currentState!.validate()) {
      final settings = Settings(
        companyName: _nameController.text,
        companyAddress: _addressController.text,
        phoneNumber: _phoneController.text,
        logoPath: _logoPath ?? '',
      );
      context.read<SettingsCubit>().updateSettings(settings);
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.translate('settings_saved'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate('bill_settings')),
        actions: [
          IconButton(onPressed: _saveSettings, icon: const Icon(Icons.check)),
        ],
      ),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          if (state is SettingsLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is SettingsError) {
            return Center(child: Text(state.message));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.grey[200],
                        backgroundImage:
                            _logoPath != null && _logoPath!.isNotEmpty
                            ? FileImage(File(_logoPath!))
                            : null,
                        child: _logoPath == null || _logoPath!.isEmpty
                            ? const Icon(
                                Icons.add_a_photo,
                                size: 40,
                                color: Colors.grey,
                              )
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: l10n.translate('company_name'),
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) => value == null || value.isEmpty
                        ? l10n.translate('required')
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _addressController,
                    decoration: InputDecoration(
                      labelText: l10n.translate('company_address'),
                      border: const OutlineInputBorder(),
                    ),
                    maxLines: 3,
                    validator: (value) => value == null || value.isEmpty
                        ? l10n.translate('required')
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phoneController,
                    decoration: InputDecoration(
                      labelText: l10n.translate('phone_number'),
                      border: const OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (value) => value == null || value.isEmpty
                        ? l10n.translate('required')
                        : null,
                  ),
                  const SizedBox(height: 24),
                  const Divider(),
                  ListTile(
                    title: Text(l10n.translate('language')),
                    subtitle: Text(
                      l10n.locale.languageCode == 'ar' ? 'العربية' : 'English',
                    ),
                    trailing: Switch(
                      value: l10n.locale.languageCode == 'ar',
                      onChanged: (isArabic) {
                        context.read<LanguageCubit>().changeLanguage(
                          isArabic ? 'ar' : 'en',
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
