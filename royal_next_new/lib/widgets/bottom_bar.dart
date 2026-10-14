import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/routes/route_utils.dart';
import 'package:royal_next_app/utils/color_utils.dart';
import 'package:royal_next_app/utils/defines.dart';

class FinanceBottomBar extends StatefulWidget {
  final GlobalKey<NavigatorState> bgNavigatorKey;
  final GlobalKey<NavigatorState> pageNavigatorKey;

  const FinanceBottomBar({
    super.key,
    required this.bgNavigatorKey,
    required this.pageNavigatorKey,
  });

  @override
  State<FinanceBottomBar> createState() => _FinanceBottomBarState();
}

class _FinanceBottomBarState extends State<FinanceBottomBar> {
  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      showUnselectedLabels: true,
      useLegacyColorScheme: true,
      currentIndex: context.watch<PageIndexProvider>().finance_app_bg_index,
      onTap: (value) {
        context.read<PageIndexProvider>().set_finance_app_page_index(value);

        // If navigating to Home page (index 0), set the news section to CodeList (index 0)
        if (value == 0) {
          try {
            context.read<NewsSectionProvider>().set_finance_app_news_section(0);
          } catch (e) {
            // Provider might not be available in this context
            debugPrint("Could not set news section: $e");
          }
        }
      },
      items: [
        BottomNavigationBarItem(
          //backgroundColor: Colors.grey.shade900,
          label: TabItem.Home.name,
          icon: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedIndicator(
                isActive:
                    context.watch<PageIndexProvider>().finance_app_bg_index ==
                        0,
              ),
              AnimatedNavIcon(
                isActive:
                    context.watch<PageIndexProvider>().finance_app_bg_index ==
                        0,
                icon: firstRoute.$2,
              ),
            ],
          ),
        ),
        BottomNavigationBarItem(
          //backgroundColor: Colors.grey.shade900,
          label: TabItem.Reports.name,
          icon: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedIndicator(
                isActive:
                    context.watch<PageIndexProvider>().finance_app_bg_index ==
                        1,
              ),
              AnimatedNavIcon(
                isActive:
                    context.watch<PageIndexProvider>().finance_app_bg_index ==
                        1,
                icon: secondRoute.$2,
              ),
            ],
          ),
        ),
        BottomNavigationBarItem(
          // backgroundColor: Colors.grey.shade900,
          label: TabItem.Service.name,
          icon: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedIndicator(
                isActive:
                    context.watch<PageIndexProvider>().finance_app_bg_index ==
                        2,
              ),
              AnimatedNavIcon(
                isActive:
                    context.watch<PageIndexProvider>().finance_app_bg_index ==
                        2,
                icon: thirdRoute.$2,
              ),
            ],
          ),
        ),
        BottomNavigationBarItem(
          // backgroundColor: Colors.grey.shade900,
          label: TabItem.Wallet.name,
          icon: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedIndicator(
                isActive:
                    context.watch<PageIndexProvider>().finance_app_bg_index ==
                        3,
              ),
              AnimatedNavIcon(
                isActive:
                    context.watch<PageIndexProvider>().finance_app_bg_index ==
                        3,
                icon: forthRoute.$2,
              ),
            ],
          ),
        ),
        BottomNavigationBarItem(
          // backgroundColor: Colors.grey.shade900,
          label: TabItem.Notifications.name,
          icon: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedIndicator(
                isActive:
                    context.watch<PageIndexProvider>().finance_app_bg_index ==
                        4,
              ),
              AnimatedNavIcon(
                isActive:
                    context.watch<PageIndexProvider>().finance_app_bg_index ==
                        4,
                icon: fifthRoute.$2,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class AnimatedNavIcon extends StatelessWidget {
  const AnimatedNavIcon(
      {super.key, required this.isActive, required this.icon});
  final bool isActive;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: isActive ? 1 : 0.5,
      child: SizedBox(
        width: 56,
        height: 46,
        child: Icon(
          icon,
        ),
      ),
    );
  }
}

class AnimatedIndicator extends StatelessWidget {
  const AnimatedIndicator({super.key, required this.isActive});
  final bool isActive;
  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 2),
      height: 4,
      width: isActive ? 20 : 0,
      decoration: BoxDecoration(
          color:
              getColor(context.watch<PageIndexProvider>().finance_app_bg_index),
          borderRadius: BorderRadius.circular(12)),
    );
  }
}
