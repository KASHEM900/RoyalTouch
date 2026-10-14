import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/providers/app_providers.dart';

class AppBarCustomWidget extends StatelessWidget
    implements PreferredSizeWidget {
  const AppBarCustomWidget(
      {super.key,
      required this.pageTitle,
      required this.bottomWidget,
      required this.height});

  final String pageTitle;
  final Widget bottomWidget;
  final double height;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: height,
      elevation: 0,
      centerTitle: true,
      backgroundColor: Theme.of(context).primaryColor,
      title: Column(
        children: [
          Text(
            pageTitle,
            style: const TextStyle(
              fontSize: 20,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${AppConstants.sharedPreference.read("selectedUserName")} '
            '(${AppConstants.sharedPreference.read("aCode")})',
            style: const TextStyle(
                fontSize: 14,
                color: Colors.white,
                fontWeight: FontWeight.normal),
          ),
        ],
      ),
      leading: Container(
        margin: const EdgeInsets.only(top: 32.0, left: 16.0),
        child: MaterialButton(
          onPressed: () {
            // Navigate back
            Navigator.of(context).pop();

            // Try to set the news section to CodeList (index 0) when returning to home
            try {
              // Set the page index to Home (0)
              Provider.of<PageIndexProvider>(context, listen: false)
                  .set_finance_app_page_index(0);
              // Set the news section to CodeList (0)
              Provider.of<NewsSectionProvider>(context, listen: false)
                  .set_finance_app_news_section(0);
            } catch (e) {
              // Provider might not be available in this context
              debugPrint("Could not set news section: $e");
            }
          },
          color: Colors.white,
          textColor: Theme.of(context).primaryColor,
          padding: const EdgeInsets.all(8),
          shape: const CircleBorder(),
          child: const Icon(
            Icons.arrow_back,
            size: 18,
          ),
        ),
      ),

      /*GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: Container(
          margin: EdgeInsets.only(top: 32.0, left: 16.0),
          child: Transform.scale(
            scale: 2.2,
            child: SvgPicture.asset(
              'assets/ic_back.svg',
            ),
          ),
        ),
      ),*/
      excludeHeaderSemantics: false,
      automaticallyImplyLeading: true,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          margin: const EdgeInsets.only(left: 0.0, right: 0.0),
          /*decoration: BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
                colors: [Colors.grey[300], Colors.grey[200]]),
            borderRadius: BorderRadius.circular(25.0),
          ),*/
          child: bottomWidget,
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(115);
}
