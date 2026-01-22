import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'app_title': 'Abdoon Bill Manager',
      'bills': 'Bills',
      'items': 'Items',
      'settings': 'Settings',
      'bill_settings': 'Bill Settings',
      'company_name': 'Company Name',
      'company_address': 'Company Address',
      'phone_number': 'Phone Number',
      'save': 'Save',
      'settings_saved': 'Settings saved successfully',
      'items_management': 'Items Management',
      'no_items': 'No items added yet.',
      'add_item': 'Add Item',
      'edit_item': 'Edit Item',
      'name': 'Name',
      'description': 'Description',
      'price': 'Price',
      'required': 'Required',
      'invalid_number': 'Invalid number',
      'cancel': 'Cancel',
      'delete_item': 'Delete Item',
      'confirm_delete_item': 'Are you sure you want to delete {name}?',
      'delete': 'Delete',
      'create_bill': 'Create Bill',
      'bill_name': 'Bill Name',
      'bill_type': 'Bill Type',
      'select_items': 'Select Items',
      'total_price': 'Total Price',
      'please_select_item': 'Please select at least one item',
      'search_bills': 'Search by bill name...',
      'no_bills': 'No bills found.',
      'bill_details': 'Bill Details',
      'all': 'All',
      'credit': 'Credit',
      'debit': 'Debit',
      'date': 'Date',
      'invoice': 'INVOICE',
      'total': 'Total',
    },
    'ar': {
      'app_title': 'عبدون لإدارة الفواتير',
      'bills': 'الفواتير',
      'items': 'الأصناف',
      'settings': 'الإعدادات',
      'bill_settings': 'إعدادات الفاتورة',
      'company_name': 'اسم الشركة',
      'company_address': 'عنوان الشركة',
      'phone_number': 'رقم الهاتف',
      'save': 'حفظ',
      'settings_saved': 'تم حفظ الإعدادات بنجاح',
      'items_management': 'إدارة الأصناف',
      'no_items': 'لم يتم إضافة أصناف بعد.',
      'add_item': 'إضافة صنف',
      'edit_item': 'تعديل صنف',
      'name': 'الاسم',
      'description': 'الوصف',
      'price': 'السعر',
      'required': 'مطلوب',
      'invalid_number': 'رقم غير صالح',
      'cancel': 'إلغاء',
      'delete_item': 'حذف صنف',
      'confirm_delete_item': 'هل أنت متأكد أنك تريد حذف {name}؟',
      'delete': 'حذف',
      'create_bill': 'إنشاء فاتورة',
      'bill_name': 'اسم الفاتورة',
      'bill_type': 'نوع الفاتورة',
      'select_items': 'اختر الأصناف',
      'total_price': 'السعر الإجمالي',
      'please_select_item': 'يرجى اختيار صنف واحد على الأقل',
      'search_bills': 'بحث باسم الفاتورة...',
      'no_bills': 'لا توجد فواتير.',
      'bill_details': 'تفاصيل الفاتورة',
      'all': 'الكل',
      'credit': 'دائن',
      'debit': 'مدين',
      'date': 'التاريخ',
      'invoice': 'فاتورة',
      'total': 'الإجمالي',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }

  String translateWithParam(String key, String paramName, String paramValue) {
    String text = translate(key);
    return text.replaceAll('{$paramName}', paramValue);
  }
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}
