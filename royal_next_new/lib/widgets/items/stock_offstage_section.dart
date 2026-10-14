import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/providers/app_providers.dart';

class StocksOffstgedSection extends StatelessWidget {
  final Widget section;
  final int index;
  StocksOffstgedSection(
      {super.key, required this.section, required this.index});

  @override
  Widget build(BuildContext context) {
    return SliverOffstage(
      offstage:
          context.watch<StocksSectionProvider>().finance_app_stocks_section !=
              index,
      sliver: section,
    );
  }
}
