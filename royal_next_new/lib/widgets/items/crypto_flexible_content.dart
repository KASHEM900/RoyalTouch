import 'package:flutter/material.dart';
import 'package:royal_next_app/utils/string_utils.dart';
import 'package:royal_next_app/widgets/content/crypto.dart';
import 'package:royal_next_app/widgets/items/crypto_price_table.dart';

class CryptoNewsSliverAppBar extends SliverPersistentHeaderDelegate {
  final int idx;
  final CryptoCurrency crypto;
  CryptoNewsSliverAppBar({required this.idx, required this.crypto});
  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    double flexibleOffset = 0 - shrinkOffset;
    double newsHeaderOffset =
        (226 - shrinkOffset) > 0 ? (226 - shrinkOffset) : 0;
    return Stack(
      children: [
        Positioned(
          top: flexibleOffset,
          child: AnimatedOpacity(
            opacity: ((maxExtent - shrinkOffset) / maxExtent) > 0.4
                ? ((maxExtent - shrinkOffset) / maxExtent)
                : 0,
            duration: const Duration(microseconds: 300),
            child: CryptoPriceTable(
              idx: idx,
              crypto: crypto,
            ),
          ),
        ),
        Positioned(
          top: newsHeaderOffset,
          left: 8,
          right: 8,
          child: Container(
            // decoration: BoxDecoration(
            //   color: Theme.of(context).colorScheme.secondary,
            //   borderRadius: BorderRadius.circular(50),
            // ),
            child: Center(
              child: PreferredSize(
                  preferredSize: const Size.fromHeight(80),
                  child: SizedBox(
                    height: 80,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.secondary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      margin: const EdgeInsets.all(0),
                      child: Center(
                        child: ListTile(
                          title: const FittedText(
                            child: Text(
                              "Crypto News",
                              style: TextStyle(fontSize: 18),
                            ),
                          ),
                          trailing: IconButton(
                            onPressed: () {},
                            icon: const Icon(
                              Icons.sort,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )),
            ),
          ),
        )
      ],
    );
  }

  @override
  double get maxExtent => 305;

  @override
  double get minExtent => 80;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return oldDelegate.maxExtent != maxExtent ||
        oldDelegate.minExtent != minExtent;
  }
}
