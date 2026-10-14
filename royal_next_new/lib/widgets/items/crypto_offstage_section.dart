import 'package:flutter/material.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:provider/provider.dart';

class CryptoOffstgedSection extends StatelessWidget {
  final Widget section;
  final int index;
  const CryptoOffstgedSection(
      {super.key, required this.section, required this.index});
  @override
  Widget build(BuildContext context) {
    return SliverOffstage(
      offstage:
          context.watch<CryptoSectionProvider>().finance_app_crypto_section !=
              index,
      sliver: section,
    );
  }
}
