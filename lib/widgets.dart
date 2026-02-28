import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'provider/language_provider.dart';

class TranslatedText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const TranslatedText(
      this.text, {
        super.key,
        this.style,
        this.textAlign,
        this.maxLines,
        this.overflow,
      });

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, lang, _) {
        if (!lang.isMarathi) {
          return Text(
            text,
            style: style,
            textAlign: textAlign,
            maxLines: maxLines,
            overflow: overflow,
          );
        }

        return FutureBuilder<String>(
          future: lang.translate(text),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Text(
                text,
                style: style,
                textAlign: textAlign,
                maxLines: maxLines,
                overflow: overflow,
              );
            }

            if (snapshot.hasError) {
              return Text(
                text,
                style: style,
                textAlign: textAlign,
                maxLines: maxLines,
                overflow: overflow,
              );
            }

            final translated = (snapshot.data ?? '').trim().isEmpty
                ? text
                : snapshot.data!;
            return Text(
              translated,
              style: style,
              textAlign: textAlign,
              maxLines: maxLines,
              overflow: overflow,
            );

          },
        );
      },
    );
  }
}
