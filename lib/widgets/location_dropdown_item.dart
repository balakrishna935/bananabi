// lib/widgets/location_dropdown_item.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/language_provider.dart';

class LocationDropdownItem extends StatelessWidget {
  final String nameEn;
  final String nameLocal;

  const LocationDropdownItem({
    super.key,
    required this.nameEn,
    required this.nameLocal,
  });

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    // When current language is English → always show English name
    if (!lang.isMarathi) {
      return Text(nameEn);
    }

    // When Marathi selected and local name exists → show it
    if (nameLocal.isNotEmpty) {
      return Text(nameLocal);
    }

    // Fallback: dynamically translate English → Marathi
    return FutureBuilder<String>(
      future: lang.translateDynamicText(nameEn),
      builder: (context, snapshot) {
        final txt = snapshot.data ?? nameEn;
        return Text(txt);
      },
    );
  }
}
