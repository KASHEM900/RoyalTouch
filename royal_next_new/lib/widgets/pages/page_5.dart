import 'package:flutter/material.dart';
import 'package:royal_next_app/widgets/backgrounds/bg_animated_no_blur.dart';
import 'package:royal_next_app/widgets/content/notification.dart';
import 'package:royal_next_app/widgets/items/notification_item.dart';

class Page5 extends StatelessWidget {
  final GlobalKey<NavigatorState> navigatorKey;

  const Page5({super.key, required this.navigatorKey});

  static final List<NotificationItemData> _milestones = [
    NotificationItemData(
      date: '1996',
      title: 'যাত্রা শুরু',
      subtitle:
          'চট্টগ্রামের আগ্রাবাদে ফিনলে হাউসে মাত্র ৩ জন সদস্য (ব্যবস্থাপনা পরিচালকসহ) নিয়ে যাত্রা শুরু। ডিএসই ও সিএসই-র সদস্যপদ নিয়ে বাংলাদেশের পুঁজিবাজারে এক নতুন দিগন্ত।',
    ),
    NotificationItemData(
      date: '1998',
      title: 'সিএসই-তে ইলেকট্রনিক ট্রেডিং শুরু',
      subtitle:
          'শেয়ার ও সিকিউরিটিজ ডিজিটাল ফরম্যাটে সংরক্ষণের জন্য ডিমেট অ্যাকাউন্ট (Demat) খোলার মাধ্যমে সহজ ট্রেডিং সুবিধা চালু।',
    ),
    NotificationItemData(
      date: '2001',
      title: 'প্রথম শাখা উদ্বোধন',
      subtitle:
          'চট্টগ্রামের এনায়েত বাজারে রয়্যাল ক্যাপিটালের প্রথম শাখা অফিস চালুর মাধ্যমে দেশব্যাপী শাখা নেটওয়ার্ক সম্প্রসারণের শুভ সূচনা।',
    ),
    NotificationItemData(
      date: '2004',
      title: 'সিডিবিএল-এর ডিপি (DP) অনুমোদন',
      subtitle:
          'সেন্ট্রাল ডিপোজিটরি বাংলাদেশ লিমিটেড (CDBL)-এর ডিপোজিটরি পার্টিসিপেন্ট (DP) হিসেবে অনুমোদন ও আধুনিক ট্রেড সেটেলমেন্ট সেবা শুরু।',
    ),
    NotificationItemData(
      date: '2008',
      title: '১২ বছর পূর্তি ও দেশজুড়ে ১১ শাখা',
      subtitle:
          'পুঁজিবাজারে সফল ১২ বছর পূর্তিতে দেশব্যাপী ১১টি শাখা সম্প্রসারণ করে সেবা পৌঁছে দেওয়া হয় বিনিয়োগকারীদের দোরগোড়ায়।',
    ),
    NotificationItemData(
      date: '2013',
      title: 'ইলেকট্রনিক ফান্ড ট্রান্সফার (EFT) চালু',
      subtitle:
          'লেনদেন দ্রুত ও নিরাপদ করতে Electronic Fund Transfer (EFT) এবং BEFTN প্ল্যাটফর্মের মাধ্যমে সরাসরি ফান্ড ট্রান্সফার সুবিধা চালু।',
    ),
    NotificationItemData(
      date: '2014',
      title: 'রিসার্চ অ্যান্ড ইনোভেশন ল্যাব (RIL) প্রতিষ্ঠা',
      subtitle:
          'পুঁজিবাজারের গবেষণা, মানসম্পন্ন অ্যানালিসিস রিপোর্ট ও বিনিয়োগ শিক্ষা প্রসারে প্রতিষ্ঠিত হয় Research and Innovation Lab (RIL)।',
    ),
    NotificationItemData(
      date: '2015',
      title: '১ লক্ষ সক্রিয় গ্রাহকের মাইলফলক',
      subtitle:
          'দেশের অন্যতম শীর্ষ ব্রোকারেজ হিসেবে ১,০০,০০০ (১ লক্ষ) সক্রিয় গ্রাহক পরিবারে পৌঁছানোর অনন্য গৌরব অর্জন।',
    ),
    NotificationItemData(
      date: '2016',
      title: 'Royal Touch মোবাইল অ্যাপ উন্মোচন',
      subtitle:
          'গ্রাহকদের জন্য সর্বাধুনিক Royal Touch মোবাইল অ্যাপ চালু—সহজে পোর্টফোলিও পর্যবেক্ষণ, লেজার দেখা ও ট্রেডিং অ্যালার্ট।',
    ),
    NotificationItemData(
      date: '2017',
      title: 'সর্বোচ্চ BEFTN ব্যবহারের সম্মাননা',
      subtitle:
          'ব্যাংকিং পার্টনার Standard Chartered Bank কর্তৃক সর্বোচ্চ BEFTN লেনদেনের জন্য বিশেষ সম্মাননা পুরস্কার লাভ।',
    ),
    NotificationItemData(
      date: '2019',
      title: '৪ লক্ষ ২০ হাজার আইপিও আবেদন',
      subtitle:
          'এক বছরে ৪,২০,০০০-এর বেশি আইপিও আবেদন সফলভাবে প্রক্রিয়াকরণ করে রয়্যাল ক্যাপিটাল স্থাপন করে নতুন ঐতিহাসিক রেকর্ড।',
    ),
    NotificationItemData(
      date: '2020',
      title: 'প্রথম ডিজিটাল বুথ উদ্বোধন',
      subtitle:
          'কক্সবাজারে দেশের প্রথম ডিজিটাল বুথ উদ্বোধন—স্থানীয় বিনিয়োগকারীদের জন্য DSE ও CSE উভয় প্ল্যাটফর্মে আধুনিক ট্রেডিং সুবিধা।',
    ),
    NotificationItemData(
      date: '2022',
      title: 'ফাইন্যান্সিয়াল পোর্টাল ও TradeFast',
      subtitle:
          'বিনিয়োগকারী ও গবেষকদের জন্য রয়্যাল ক্যাপিটালের অত্যাধুনিক ফাইন্যান্সিয়াল পোর্টাল এবং উচ্চগতির অনলাইন প্ল্যাটফর্ম TradeFast চালু।',
    ),
    NotificationItemData(
      date: '2023–25',
      title: 'টানা তিন বছর A+ CRISL রেটিং',
      subtitle:
          '২০২৩, ২০২৪, ২০২৫—শিল্পের সর্বোচ্চ A+ ক্রেডিট রেটিং অর্জন, যা রয়্যাল ক্যাপিটালের আর্থিক স্থায়িত্ব ও সুশাসনের প্রমাণ। (সূত্র: CRISL রেটিং পত্র)',
    ),
    NotificationItemData(
      date: '2026',
      title: 'গৌরবের ৩০ বছর পূর্ণ',
      subtitle:
          '১৫টি শাখা, ২২টি ডিজিটাল বুথ। সারা বাংলাদেশে ৩ দশক ধরে বিনিয়োগকারীদের পাশে বিশ্বস্ত সঙ্গী হয়ে চলার মহোৎসব।',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          BGAnimatedNotBlured(
            background: colorScheme.surface,
            alignment: Alignment.topLeft,
          ),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 30),
              children: [
                _TimelineHeader(milestoneCount: _milestones.length),
                const SizedBox(height: 26),
                ..._milestones.asMap().entries.map(
                      (entry) => NotificationItem(
                        notif: entry.value,
                        index: entry.key,
                        isLast: entry.key == _milestones.length - 1,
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

class _TimelineHeader extends StatelessWidget {
  final int milestoneCount;

  const _TimelineHeader({required this.milestoneCount});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primary,
            colorScheme.primary.withValues(alpha: 0.78),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.22),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: colorScheme.onPrimary.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(17),
            ),
            child: Icon(
              Icons.workspace_premium_rounded,
              color: colorScheme.onPrimary,
              size: 29,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'আমাদের পথচলা',
                  style: TextStyle(
                    color: colorScheme.onPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '১৯৯৬–২০২৬  •  $milestoneCountটি গৌরবময় মাইলফলক',
                  style: TextStyle(
                    color: colorScheme.onPrimary.withValues(alpha: 0.84),
                    fontSize: 12,
                    height: 1.45,
                    fontWeight: FontWeight.w500,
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
