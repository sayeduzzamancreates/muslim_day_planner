import 'package:flutter/material.dart';

class ZikrPage extends StatelessWidget {
  const ZikrPage({super.key});

  static const Color _primaryGreen = Color.fromARGB(255, 197, 178, 243);
  static const Color _bgColor = Color.fromARGB(255, 231, 219, 250);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text("Daily Zikr"),
        centerTitle: true,
        backgroundColor: _primaryGreen,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8),
        child: GridView.builder(
          itemCount: _zikrList.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            childAspectRatio: 1.99, 
          ),
          itemBuilder: (context, index) {
            final z = _zikrList[index];
            return _zikrCard(index + 1, z);
          },
        ),
      ),
    );
  }

 

  Widget _zikrCard(int number, ZikrItem z) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            blurRadius: 3,
            offset: Offset(0, 1),
            color: Colors.black12,
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Number badge
          Align(
            alignment: Alignment.topRight,
            child: CircleAvatar(
              radius: 9,
              backgroundColor: _primaryGreen.withOpacity(.15),
              child: Text(
                "$number",
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: _primaryGreen,
                ),
              ),
            ),
          ),

          
          Text(
            z.arabic,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 2),

          // English
          Text(
            z.english,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 2),

          // Meaning (1 line)
          Text(
            z.meaning,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 20,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }
}



class ZikrItem {
  final String arabic;
  final String english;
  final String meaning;

  const ZikrItem({
    required this.arabic,
    required this.english,
    required this.meaning,
  });
}



const List<ZikrItem> _zikrList = [
  ZikrItem(
    arabic: "سُبْحَانَ اللَّهِ",
    english: "SubhanAllah",
    meaning: "Glory be to Allah",
  ),
  ZikrItem(
    arabic: "الْحَمْدُ لِلَّهِ",
    english: "Alhamdulillah",
    meaning: "All praise is for Allah",
  ),
  ZikrItem(
    arabic: "اللَّهُ أَكْبَرُ",
    english: "Allahu Akbar",
    meaning: "Allah is the Greatest",
  ),
  ZikrItem(
    arabic: "لَا إِلٰهَ إِلَّا اللَّهُ",
    english: "La ilaha illallah",
    meaning: "There is no god worthy of worship except Allah",
  ),
  ZikrItem(
    arabic: "أَسْتَغْفِرُ اللَّهَ",
    english: "Astaghfirullah",
    meaning: "I seek forgiveness from Allah",
  ),
  ZikrItem(
    arabic: "سُبْحَانَ اللَّهِ وَبِحَمْدِهِ",
    english: "SubhanAllahi wa bihamdihi",
    meaning: "Glory and praise be to Allah",
  ),
  ZikrItem(
    arabic: "سُبْحَانَ اللَّهِ الْعَظِيمِ",
    english: "SubhanAllahil ‘Azim",
    meaning: "Glory be to Allah, the Most Great",
  ),
  ZikrItem(
    arabic: "لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ",
    english: "La hawla wa la quwwata illa billah",
    meaning: "There is no power nor strength except with Allah",
  ),
  ZikrItem(
    arabic: "حَسْبِيَ اللَّهُ لَا إِلٰهَ إِلَّا هُوَ",
    english: "HasbiyAllahu la ilaha illa Huwa",
    meaning: "Allah is sufficient for me; there is no god but Him",
  ),
  ZikrItem(
    arabic: "اللَّهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ",
    english: "Allahumma salli ‘ala Muhammad",
    meaning: "O Allah, send blessings upon Muhammad ﷺ",
  ),
];
