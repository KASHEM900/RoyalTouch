import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:royal_next_app/utils/string_utils.dart';
import 'package:royal_next_app/widgets/content/article.dart';

class NewsItemShort extends StatelessWidget {
  final int idx;
  final GlobalKey<NavigatorState> navigatorKey;
  final Article article;
  const NewsItemShort({
    super.key,
    required this.idx,
    required this.navigatorKey,
    required this.article,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 130,
      width: MediaQuery.of(context).size.width,
      margin: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
          // boxShadow: const [
          //   BoxShadow(
          //     offset: Offset(0, 20),
          //     blurRadius: 20,
          //     color: Colors.white24,
          //   )
          // ],
          borderRadius: BorderRadius.circular(25),
          color: Colors.white),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Stack(
              children: [
                Container(
                  decoration: const BoxDecoration(
                      borderRadius: BorderRadius.all(
                        Radius.circular(25),
                      ),
                      color: Colors.white),
                  constraints: const BoxConstraints.expand(),
                  clipBehavior: Clip.antiAlias,
                  child: Image(
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    image: AssetImage(article.picture),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Column(
              children: [
                Expanded(
                  flex: 4,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16.0),
                    child: Align(
                        alignment: Alignment.bottomLeft,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FittedText(
                              child: Text(
                                article.title,
                                style: TextStyle(
                                    color: Colors.grey.shade900,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(
                              height: 4,
                            ),
                            FittedText(
                              child: Text(
                                "— ${article.writer}",
                                style: TextStyle(
                                  color: Colors.grey.shade900,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        )),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: ListTile(
                    // title: Text(
                    //   article.subtitle,
                    //   maxLines: 1,
                    //   overflow: TextOverflow.ellipsis,
                    //   style: const TextStyle(
                    //     color: Colors.black,
                    //     fontSize: 14,
                    //     fontWeight: FontWeight.w400,
                    //   ),
                    // ),
                    title: FittedText(
                      child: Text(
                        article.date,
                        style: TextStyle(
                            color: Colors.grey.shade900, fontSize: 14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
