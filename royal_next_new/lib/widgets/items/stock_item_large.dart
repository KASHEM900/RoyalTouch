import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/widgets/backgrounds/bg_animated_no_blur.dart';
import 'package:royal_next_app/widgets/content/stocks.dart';
import 'package:royal_next_app/widgets/items/home.dart';
import 'package:royal_next_app/widgets/items/stock_flexible_content.dart';
import 'package:royal_next_app/widgets/items/stock_item.dart';

class StocksItemLarge extends StatefulWidget {
  final int idx;
  final Stock stock;
  const StocksItemLarge({super.key, required this.idx, required this.stock});

  @override
  State<StocksItemLarge> createState() => _StocksItemLargeState();
}

class _StocksItemLargeState extends State<StocksItemLarge> {
  List<(DateTime, double)> points = [];

  @override
  void initState() {
    for (int i = 0; i < widget.stock.priceHistory.length; i++) {
      points.add((
        DateTime.parse(widget.stock.priceHistory[i].timestamp),
        widget.stock.priceHistory[i].price
      ));
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        // backgroundColor: Colors.amber,
        appBar: AppBar(
          title: Text(widget.stock.code),
          backgroundColor: Colors.transparent,
        ),
        body: Stack(
          children: [
            BGAnimatedNotBlured(
              background: Theme.of(context).colorScheme.background,
              alignment: Alignment.topLeft,
            ),
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: StockItem(
                    idx: widget.idx,
                    stock: widget.stock,
                    section: getSection(context),
                  ),
                ),
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      SliverPersistentHeader(
                        delegate: StocksNewsSliverAppBar(
                            idx: widget.idx, stock: widget.stock),
                        pinned: true,
                      ),
                      const SliverToBoxAdapter(
                        child: SizedBox(
                          height: 16,
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        sliver: FilteredNewsList(
                            filter: HomeSection.AppliedIPO,
                            //item_type: NewsItemType.Short,
                            navigatorKey: GlobalKey<NavigatorState>()),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ));
  }

  String getSection(BuildContext context) {
    return context.read<StocksSectionProvider>().finance_app_stocks_section == 0
        ? "All"
        : (context.read<StocksSectionProvider>().finance_app_stocks_section == 1
            ? "Hot"
            : "Favorite");
  }
}
