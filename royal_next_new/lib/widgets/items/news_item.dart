import 'package:flutter/material.dart';
import 'package:royal_next_app/routes/route_utils.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/utils/string_utils.dart';
import 'package:royal_next_app/widgets/content/article.dart';

class NewsItem extends StatelessWidget {
  final int idx;
  final GlobalKey<NavigatorState> navigatorKey;
  final Article article;
  const NewsItem({
    super.key,
    required this.idx,
    required this.navigatorKey,
    required this.article,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      margin: const EdgeInsets.symmetric(vertical: 16),
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        // boxShadow: [
        //   BoxShadow(
        //     offset: Offset(0, 20),
        //     blurRadius: 20,
        //     color: Colors.grey.shade300,
        //   )
        // ],
        borderRadius: BorderRadius.circular(25),
        color: Theme.of(context).colorScheme.secondary,
      ),
      child: Column(
        children: [
          Expanded(
            flex: 7,
            child: Hero(
              tag: newsImagHero + idx.toString(),
              child: Material(
                color: Theme.of(context).colorScheme.secondary,
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                      constraints: const BoxConstraints.expand(),
                      clipBehavior: Clip.hardEdge,
                      child: Image(
                        fit: BoxFit.cover,
                        alignment: Alignment.topLeft,
                        image: AssetImage(article.picture),
                      ),
                    ),
                    Container(
                      constraints: const BoxConstraints.expand(),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          stops: [0, 0.75],
                          colors: [
                            Colors.black87,
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 16.0, bottom: 16.0),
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
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onPrimary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15),
                                ),
                              ),
                              const SizedBox(
                                height: 4,
                              ),
                              FittedText(
                                child: Text(
                                  "— ${article.writer}",
                                  style: TextStyle(
                                    color:
                                        Theme.of(context).colorScheme.onPrimary,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          )),
                    ),
                    Positioned(
                      top: 16,
                      right: 0,
                      child: SizedBox(
                        height: 100,
                        width: 100,
                        child: ListTile(
                          trailing: IconButton(
                            onPressed: () {},
                            icon: Icon(
                              Icons.favorite_border,
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Center(
              child: Hero(
                tag: newsContentHero + idx.toString(),
                child: Material(
                  color: Theme.of(context).colorScheme.secondary,
                  child: ListTile(
                    leading: SizedBox(
                        width: 56,
                        height: 56,
                        child: CircleAvatar(
                          radius: 25,
                          backgroundImage: AssetImage(article.avatar),
                        )),
                    title: FittedText(
                      child: Text(
                        article.subtitle,
                        maxLines: 2,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSecondary,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    subtitle: FittedText(
                      child: Text(
                        article.date,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                    trailing: IconButton(
                      onPressed: () {
                        navigatorKey.currentState!
                            .push(createNewsRoute(idx, article));
                      },
                      icon: Icon(
                        Icons.read_more,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
