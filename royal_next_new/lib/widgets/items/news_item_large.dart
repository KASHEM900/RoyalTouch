import 'package:flutter/material.dart';
import 'package:royal_next_app/utils/defines.dart';
import 'package:royal_next_app/widgets/backgrounds/bg_animated_no_blur.dart';
import 'package:royal_next_app/widgets/content/article.dart';

class NewsItemLarge extends StatelessWidget {
  final int idx;
  final Article article;

  const NewsItemLarge({
    super.key,
    required this.idx,
    required this.article,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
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
              Expanded(
                flex: 2,
                child: Hero(
                  tag: newsImagHero + idx.toString(),
                  child: Material(
                    color: Theme.of(context).colorScheme.secondary,
                    child: Stack(
                      children: [
                        Container(
                          decoration: const BoxDecoration(
                              // borderRadius: const BorderRadius.only(
                              //   topRight: Radius.circular(25),
                              //   topLeft: Radius.circular(25),
                              // ),
                              color: Colors.white),
                          constraints: const BoxConstraints.expand(),
                          clipBehavior: Clip.antiAlias,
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
                                  stops: [
                                0,
                                0.75
                              ],
                                  colors: [
                                Colors.black87,
                                Colors.transparent
                              ])),
                        ),
                        Padding(
                          padding:
                              const EdgeInsets.only(left: 16.0, bottom: 16.0),
                          child: Align(
                              alignment: Alignment.bottomLeft,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    article.title,
                                    style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onPrimary,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15),
                                  ),
                                  const SizedBox(
                                    height: 4,
                                  ),
                                  Text(
                                    "— ${article.writer}",
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onPrimary,
                                      fontSize: 14,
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
                                  color:
                                      Theme.of(context).colorScheme.onPrimary,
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
                child: Container(
                  constraints: const BoxConstraints.expand(),
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  child: Center(
                    child: Hero(
                      tag: newsContentHero + idx.toString(),
                      child: Material(
                        color: Theme.of(context).colorScheme.secondary,
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: RichText(
                                text: TextSpan(
                                    text: article.subtitle,
                                    style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onBackground,
                                        fontSize: 18),
                                    children: [
                                  const TextSpan(text: '\n\n'),
                                  TextSpan(
                                      style: TextStyle(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSecondary,
                                          fontSize: 14),
                                      text: article.content),
                                  const TextSpan(text: '\n\n'),
                                  TextSpan(
                                      style: TextStyle(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSecondary,
                                          fontSize: 14),
                                      text: article.date),
                                ])),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
