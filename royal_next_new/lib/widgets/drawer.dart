import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/providers/app_providers.dart';
import 'package:royal_next_app/routes/route_utils.dart';

import 'package:royal_next_app/widgets/backgrounds/bg_card.dart';
import 'package:royal_next_app/widgets/settings/settings_screen.dart';

class App4Drawer extends StatelessWidget {
  final GlobalKey<NavigatorState> bgNavigatorKey;

  const App4Drawer({super.key, required this.bgNavigatorKey});
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Stack(
        children: [
          const BackgroundCard(
            padding: EdgeInsets.all(0),
          ),
          Column(
            // crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              /// Header of the Drawer
              Padding(
                padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top, bottom: 24),
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 52,
                      backgroundImage:
                          AssetImage('assets/avatars/Royal_Touch_App_Icon.jpg'),
                    ),
                    const SizedBox(
                      height: 12,
                    ),
                    Text(
                      AppConstants.sharedPreference.read("selectedUserName"),
                      style: TextStyle(
                          fontSize: 28,
                          color: Theme.of(context).colorScheme.onSurface),
                    ),
                    Text(
                      AppConstants.sharedPreference.read("selectedUserCode"),
                      style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.onSurface),
                    ),
                  ],
                ),
              ),

              // /// Header Menu items
              Column(
                children: [
                  ListTile(
                    leading: Icon(firstRoute.$2),
                    title: Text(firstRoute.$1),
                    onTap: () {
                      /// Close Navigation drawer before
                      Navigator.pop(context);
                      if (context
                              .read<PageIndexProvider>()
                              .finance_app_bg_index !=
                          0) {}
                      context
                          .read<PageIndexProvider>()
                          .set_finance_app_page_index(0);

                      // Set the news section to CodeList (index 0)
                      try {
                        context
                            .read<NewsSectionProvider>()
                            .set_finance_app_news_section(0);
                      } catch (e) {
                        // Provider might not be available in this context
                        debugPrint("Could not set news section: $e");
                      }
                    },
                  ),
                  ListTile(
                    leading: Icon(secondRoute.$2),
                    title: Text(secondRoute.$1),
                    onTap: () {
                      /// Close Navigation drawer before
                      Navigator.pop(context);
                      if (context
                              .read<PageIndexProvider>()
                              .finance_app_bg_index !=
                          1) {}
                      context
                          .read<PageIndexProvider>()
                          .set_finance_app_page_index(1);
                    },
                  ),
                  ListTile(
                    leading: Icon(thirdRoute.$2),
                    title: Text(thirdRoute.$1),
                    onTap: () {
                      /// Close Navigation drawer before
                      Navigator.pop(context);
                      if (context
                              .read<PageIndexProvider>()
                              .finance_app_bg_index !=
                          2) {}
                      context
                          .read<PageIndexProvider>()
                          .set_finance_app_page_index(2);
                    },
                  ),
                  ListTile(
                    leading: Icon(forthRoute.$2),
                    title: Text(forthRoute.$1),
                    onTap: () {
                      /// Close Navigation drawer before
                      Navigator.pop(context);
                      if (context
                              .read<PageIndexProvider>()
                              .finance_app_bg_index !=
                          3) {}
                      context
                          .read<PageIndexProvider>()
                          .set_finance_app_page_index(3);
                    },
                  ),
                  ListTile(
                    leading: Icon(fifthRoute.$2),
                    title: Text(fifthRoute.$1),
                    onTap: () {
                      /// Close Navigation drawer before
                      Navigator.pop(context);

                      if (context
                              .read<PageIndexProvider>()
                              .finance_app_bg_index !=
                          4) {}
                      context
                          .read<PageIndexProvider>()
                          .set_finance_app_page_index(4);
                    },
                  ),
                  Divider(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  ListTile(
                    leading: const Icon(Icons.settings),
                    title: const Text('Settings'),
                    onTap: () {
                      /// Close Navigation drawer before
                      Navigator.pop(context);

                      // Navigate to settings screen
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SettingsScreen(),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.logout),
                    title: const Text('Logout'),
                    onTap: () {
                      /// Close Navigation drawer before
                      Navigator.popUntil(context, ModalRoute.withName('/'));
                    },
                  ),
                ],
              )
            ],
          ),
        ],
      ),
    );
  }
}
