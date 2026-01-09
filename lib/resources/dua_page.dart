import 'package:flutter/material.dart';

class DuaPage extends StatelessWidget {
  const DuaPage({super.key});

  static const Color _primaryGreen = Color.fromARGB(255, 238, 225, 255);
  static const Color _bgColor = Color.fromARGB(255, 156, 158, 167);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 230, 205, 250),
      appBar: AppBar(
        title: const Text("Daily Essential Duas"),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 196, 145, 245),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _duas.length,
        itemBuilder: (context, index) {
          final d = _duas[index];
          return Card(
            elevation: 3,
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: const Color.fromARGB(255, 229, 200, 253).withOpacity(.12),
                        child: Text(
                          "${index + 1}",
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Color.fromARGB(255, 199, 134, 243),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          d.title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Transliteration
                  if (d.transliteration != null &&
                      d.transliteration!.trim().isNotEmpty) ...[
                    Text(
                      d.transliteration!,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontStyle: FontStyle.italic,
                        color: Colors.grey.shade800,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],

                  // Meaning
                  Text(
                    "“${d.meaning}”",
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Reference
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: _primaryGreen.withOpacity(.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      d.reference,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Colors.grey.shade800,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ------------------ DATA MODEL ------------------

class DuaItem {
  final String title;
  final String? transliteration;
  final String meaning;
  final String reference;

  const DuaItem({
    required this.title,
    this.transliteration,
    required this.meaning,
    required this.reference,
  });
}

// ------------------ DUAS LIST ------------------

const List<DuaItem> _duas = [
  DuaItem(
    title: "Before Sleep",
    transliteration: "Allahumma bismika amootu wa ahya",
    meaning: "O Allah, in Your Name I die and I live.",
    reference: "Sahih Muslim 4/2083 | Fath al-Bari 11/113",
  ),
  DuaItem(
    title: "Waking Up",
    transliteration:
        "Alhamdu lillahil-ladhi ahyana ba’da ma amatana wa ilayhin-nushoor",
    meaning:
        "All praise is for Allah Who gave us life after death, and to Him is the return.",
    reference: "Sahih Muslim 4/2083 | Fath al-Bari 11/113",
  ),
  DuaItem(
    title: "Entering the Toilet",
    transliteration:
        "Bismillah. Allahumma inni a’udhu bika minal-khubthi wal-khaba’ith",
    meaning:
        "In the name of Allah. O Allah, I seek refuge in You from evil and evil spirits.",
    reference: "Sahih al-Bukhari 1/45 | Sahih Muslim 1/283",
  ),
  DuaItem(
    title: "Leaving the Toilet",
    transliteration: "Ghufranak",
    meaning: "I seek Your forgiveness.",
    reference: "Sunan Abu Dawood 30 | At-Tirmidhi 7",
  ),
  DuaItem(
    title: "After Wudu",
    transliteration:
        "Ash-hadu alla ilaha illallahu wahdahu la sharika lah, wa ash-hadu anna Muhammadan ‘abduhu wa rasuluh",
    meaning:
        "I testify that none has the right to be worshipped except Allah alone, and Muhammad is His servant and Messenger.",
    reference: "Sahih Muslim 1/209",
  ),
  DuaItem(
    title: "Entering the Masjid",
    transliteration: "Allahumma iftah li abwaba rahmatik",
    meaning: "O Allah, open for me the doors of Your mercy.",
    reference: "Sahih Muslim 2/116",
  ),
  DuaItem(
    title: "Leaving the Masjid",
    transliteration: "Allahumma inni as’aluka min fadlik",
    meaning: "O Allah, I ask You from Your bounty.",
    reference: "Sahih Muslim 2/117",
  ),
  DuaItem(
    title: "Before Eating",
    transliteration: "Bismillah",
    meaning: "In the name of Allah.",
    reference: "Sunan Abu Dawood 3767 | At-Tirmidhi 1858",
  ),
  DuaItem(
    title: "If You Forget Bismillah",
    transliteration: "Bismillahi fi awwalihi wa akhirihi",
    meaning: "In the name of Allah, at its beginning and at its end.",
    reference: "Sunan Abu Dawood 3767 | At-Tirmidhi 1858",
  ),
  DuaItem(
    title: "After Eating",
    transliteration:
        "Alhamdu lillahil-ladhi at‘amani hadha wa razaqanihi min ghayri hawlin minni wa la quwwah",
    meaning:
        "All praise is for Allah Who fed me this and provided it without any strength or power from me.",
    reference: "Sunan Abu Dawood 4023 | At-Tirmidhi 3458",
  ),
  DuaItem(
    title: "Breaking the Fast",
    transliteration:
        "Dhahaba adh-dhama’u wabtallatil-‘urooq wa thabatal-ajru in sha Allah",
    meaning:
        "The thirst has gone, the veins are moistened, and the reward is confirmed, if Allah wills.",
    reference: "Sunan Abu Dawood 2357",
  ),
  DuaItem(
    title: "For Forgiveness (Laylatul Qadr Dua)",
    transliteration: "Allahumma innaka ‘afuwwun tuhibbul-‘afwa fa‘fu ‘anni",
    meaning:
        "O Allah, You are Most Forgiving, and You love forgiveness, so forgive me.",
    reference: "Sunan At-Tirmidhi 3513",
  ),
];
