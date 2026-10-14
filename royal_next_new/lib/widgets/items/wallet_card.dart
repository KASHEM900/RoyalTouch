import 'package:flutter/material.dart';
import 'package:royal_next_app/widgets/items/balance_card.dart';

class WalletCard extends StatelessWidget {
  const WalletCard({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Padding(
          padding: EdgeInsets.all(16.0),
          child: BalanceCard(),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            height: 56,
            width: 300,
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: FloatingActionButton.extended(
                      heroTag: null,
                      onPressed: () {},
                      icon: const Icon(Icons.replay),
                      label: const Text(
                        "Sell",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  Expanded(
                    child: FloatingActionButton.extended(
                      heroTag: null,
                      onPressed: () {},
                      icon: Transform.flip(
                          flipY: true, child: const Icon(Icons.replay)),
                      label: const Text(
                        "Buy",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  Expanded(
                    child: FloatingActionButton.extended(
                      heroTag: null,
                      onPressed: () {},
                      icon: const Icon(Icons.repeat),
                      label: const Text(
                        "Swap",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ]),
          ),
        )
      ],
    );
  }
}
