import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../planner/day_planner_page.dart';
import '../prayer/daily_prayer_page.dart';
import '../profile/profile_page.dart';
import '../reflection/reflection_page.dart';

import '../resources/quran_page.dart';
import '../resources/hadith_page.dart';
import '../resources/dua_page.dart';
import '../resources/zikr_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Color primarySwatch = const Color.fromARGB(255, 151, 85, 204);
  final Color bgColor = const Color.fromARGB(255, 241, 229, 253);

  String? _drawerName; 
  String? _avatarUrl; 
  bool _headerLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDrawerHeader(); 
  }

  Future<void> _loadDrawerHeader() async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) return;

    setState(() => _headerLoading = true);

    try {
      final profile = await client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      final name = (profile?['name'] ?? '').toString().trim();
      final avatar = (profile?['avatar_url'] ?? '').toString().trim();

      if (!mounted) return;
      setState(() {
        _drawerName = name.isEmpty ? "Assalamu Alaikum" : name;
        _avatarUrl = avatar.isEmpty ? null : avatar;
        _headerLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _drawerName = "Assalamu Alaikum";
        _avatarUrl = null;
        _headerLoading = false;
      });
    }
  }

  Future<void> _logout() async {
    await Supabase.instance.client.auth.signOut();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  
  Future<void> _goTo(Widget page, {bool refreshHeader = false}) async {
    Navigator.pop(context);
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    if (refreshHeader) {
      await _loadDrawerHeader();
    }
  }

  String _todayString() {
    final now = DateTime.now();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return "${now.day} ${months[now.month - 1]} ${now.year}";
  }

  @override
  Widget build(BuildContext context) {
    final email = Supabase.instance.client.auth.currentUser?.email ?? "Unknown";

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text("Muslim Day Planner"),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 218, 186, 255),
        elevation: 4,
      ),
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: BoxDecoration(color: primarySwatch),
              accountName: Text(
                _drawerName ?? "Assalamu Alaikum",
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              accountEmail: Text(email),

              //  (avatar image)
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                backgroundImage:
                    _avatarUrl != null ? NetworkImage(_avatarUrl!) : null,
                child: _headerLoading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : (_avatarUrl == null ? const Icon(Icons.person) : null),
              ),
            ),

            ListTile(
              leading: const Icon(Icons.event_note),
              title: const Text("Day Planner"),
              onTap: () => _goTo(const DayPlannerPage()),
            ),
            ListTile(
              leading: const Icon(Icons.mosque),
              title: const Text("Daily Prayer"),
              onTap: () => _goTo(const DailyPrayerPage()),
            ),

            // refresh drawer header after returning from profile
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text("Profile"),
              onTap: () => _goTo(const ProfilePage(), refreshHeader: true),
            ),

            ListTile(
              leading: const Icon(Icons.edit_note),
              title: const Text("Daily Reflection"),
              onTap: () => _goTo(const ReflectionPage()),
            ),

            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Logout"),
              onTap: _logout,
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            _headerCard(),
            const SizedBox(height: 12),
            _quoteCard(
              quote:
                  "The world is but a moment, so make it a moment of obedience.",
                  
              source: "Iman Shafi'i",
              
            ),
            const SizedBox(height: 14),
            _sectionTitle("Resources"),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.3,
              children: [
                _resourceTile(
                  title: "Qur’an",
                  
                  icon: Icons.menu_book,
                  color: const Color.fromARGB(255, 176, 202, 250),
                  onTap: () => _open(const QuranPage()),
                ),
                _resourceTile(
                  title: "Hadith",
                  icon: Icons.library_books,
                  color: const Color.fromARGB(255, 200, 185, 255),
                  onTap: () => _open(const HadithPage()),
                ),
                _resourceTile(
                  title: "Dua",
                  icon: Icons.volunteer_activism,
                  color: const Color.fromARGB(255, 253, 179, 222),
                  onTap: () => _open(const DuaPage()),
                ),
                _resourceTile(
                  title: "Zikr",
                  icon: Icons.favorite,
                  color: const Color.fromARGB(255, 173, 192, 255),
                  onTap: () => _open(const ZikrPage()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _open(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  Widget _sectionTitle(String text) {
    return Align(
      alignment: Alignment.center,
      child: Text(
        text,

        style: const TextStyle(
          fontSize: 18,
          decoration: TextDecoration.underline,
          fontWeight: FontWeight.w800,
        ),
      ),
      
    );
  }

  Widget _headerCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: primarySwatch,
            child: const Icon(Icons.waving_hand, size: 16, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Assalamu Alaikum",
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              Text(
                _todayString(),
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _resourceTile({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Icon(icon, size: 18, color: Colors.black87),
            const SizedBox(width: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quoteCard({
    required String quote,
    required String source,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 208, 159, 248),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            quote,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              
            ),
          ),
          const SizedBox(height: 6),
          Text(
            source,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: Color.fromARGB(255, 0, 0, 0)),
          ),
        ],
      ),
    );
  }
}
