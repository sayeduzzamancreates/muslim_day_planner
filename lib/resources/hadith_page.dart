import 'package:flutter/material.dart';

class HadithPage extends StatelessWidget {
  const HadithPage({super.key});

  // 20 Hadiths with references
  static const List<Map<String, String>> hadiths = [
    {
      "title": "1. Intentions",
      "text":
          "Actions are judged by intentions, and every person will get the reward according to what he has intended.",
      "ref": "Sahih al-Bukhari & Sahih Muslim",
    },
    {
      "title": "2. Kindness",
      "text":
          "Kindness is a mark of faith, and whoever is not kind has no faith.",
      "ref": "Sahih Muslim",
    },
    {
      "title": "3. Speak Good",
      "text":
          "Whoever believes in Allah and the Last Day should speak good or remain silent.",
      "ref": "Sahih al-Bukhari & Sahih Muslim",
    },
    {
      "title": "4. Cleanliness",
      "text": "Cleanliness is half of faith.",
      "ref": "Sahih Muslim",
    },
    {
      "title": "5. Brotherhood",
      "text":
          "None of you truly believes until he loves for his brother what he loves for himself.",
      "ref": "Sahih al-Bukhari & Sahih Muslim",
    },
    {
      "title": "6. Mercy",
      "text": "Those who show mercy will be shown mercy by the Most Merciful.",
      "ref": "Sunan al-Tirmidhi",
    },
    {
      "title": "7. Ease",
      "text": "Make things easy and do not make them difficult.",
      "ref": "Sahih al-Bukhari",
    },
    {
      "title": "8. Patience",
      "text": "Whoever remains patient, Allah will make him patient.",
      "ref": "Sahih al-Bukhari",
    },
    {
      "title": "9. Truthfulness",
      "text":
          "Truthfulness leads to righteousness, and righteousness leads to Paradise.",
      "ref": "Sahih al-Bukhari & Sahih Muslim",
    },
    {
      "title": "10. Smiling",
      "text": "Your smile for your brother is charity.",
      "ref": "Sunan al-Tirmidhi",
    },
    {
      "title": "11. Good Manners",
      "text": "The best among you are those who have the best manners.",
      "ref": "Sahih al-Bukhari",
    },
    {
      "title": "12. Gratitude",
      "text": "He who does not thank people does not thank Allah.",
      "ref": "Sunan Abu Dawood",
    },
    {
      "title": "13. Humility",
      "text": "Whoever humbles himself for Allah, Allah will raise him.",
      "ref": "Sahih Muslim",
    },
    {
      "title": "14. Trust in Allah",
      "text":
          "If you rely upon Allah with true reliance, He would provide for you.",
      "ref": "Sunan al-Tirmidhi",
    },
    {
      "title": "15. Avoid Harm",
      "text": "There should be neither harming nor reciprocating harm.",
      "ref": "Sunan Ibn Majah",
    },
    {
      "title": "16. Charity",
      "text": "Charity does not decrease wealth.",
      "ref": "Sahih Muslim",
    },
    {
      "title": "17. Forgiveness",
      "text": "Allah increases a servant in honor when he forgives.",
      "ref": "Sahih Muslim",
    },
    {
      "title": "18. Love",
      "text": "Love for others what you love for yourself.",
      "ref": "Sahih al-Bukhari",
    },
    {
      "title": "19. Sincerity",
      "text": "Religion is sincerity.",
      "ref": "Sahih Muslim",
    },
    {
      "title": "20. Remember Allah",
      "text": "Keep your tongue moist with the remembrance of Allah.",
      "ref": "Sunan al-Tirmidhi",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 222, 206, 250),
      appBar: AppBar(
        title: const Text("Hadiths"),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 190, 133, 255),
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: hadiths.length,
        itemBuilder: (context, index) {
          final h = hadiths[index];
          return _hadithCard(
            title: h["title"]!,
            text: h["text"]!,
            reference: h["ref"]!,
          );
        },
      ),
    );
  }

  // ---- Hadith Card ----
  Widget _hadithCard({
    required String title,
    required String text,
    required String reference,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            blurRadius: 6,
            offset: Offset(0, 3),
            color: Colors.black12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "“$text”",
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "– $reference",
            style: TextStyle(
              fontSize: 11,
              fontStyle: FontStyle.italic,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }
}
