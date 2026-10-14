import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/widgets/backgrounds/bg_animated_no_blur.dart';
import 'package:royal_next_app/widgets/content/crypto.dart';
import 'package:royal_next_app/widgets/items/crypto_flexible_content.dart';
import 'package:royal_next_app/widgets/items/crypto_item.dart';
import 'package:royal_next_app/widgets/items/home.dart';

class CryptoItemLarge extends StatefulWidget {
  final int idx;
  final CryptoCurrency crypto;
  const CryptoItemLarge({super.key, required this.idx, required this.crypto});

  @override
  State<CryptoItemLarge> createState() => _CryptoItemLargeState();
}

class _CryptoItemLargeState extends State<CryptoItemLarge> {
  List<(DateTime, double)> points = [];

  @override
  void initState() {
    for (int i = 0; i < widget.crypto.priceHistory.length; i++) {
      points.add((
        DateTime.parse(widget.crypto.priceHistory[i].timestamp),
        widget.crypto.priceHistory[i].price
      ));
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        // backgroundColor: Colors.amber,
        appBar: AppBar(
          title: Text(widget.crypto.code),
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
                  child: ChangeNotifierProvider(
                    create: (context) => CryptoFavoriteProvider(),
                    child: CryptoItem(
                      section: getSection(context),
                      idx: widget.idx,
                      crypto: widget.crypto,
                    ),
                  ),
                ),
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      SliverPersistentHeader(
                        delegate: CryptoNewsSliverAppBar(
                            idx: widget.idx, crypto: widget.crypto),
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
                            filter: HomeSection.Acknowledgement,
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
    return context.read<CryptoSectionProvider>().finance_app_crypto_section == 0
        ? "All"
        : (context.read<CryptoSectionProvider>().finance_app_crypto_section == 1
            ? "Hot"
            : "Favorite");
  }
}
