import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DailyPrayerPage extends StatefulWidget {
  const DailyPrayerPage({super.key});

  @override
  State<DailyPrayerPage> createState() => _DailyPrayerPageState();
}

class _DailyPrayerPageState extends State<DailyPrayerPage> {
  static const Color _primaryGreen = Color.fromARGB(255, 207, 186, 255);
  static const Color _bgColor = Color.fromARGB(255, 156, 158, 167);

  final _client = Supabase.instance.client;

  DateTime _selectedDate = DateTime.now();
  bool _loading = false;

  bool fajr = false;
  bool dhuhr = false;
  bool asr = false;
  bool maghrib = false;
  bool isha = false;

  final TextEditingController _noteController = TextEditingController();

  String? get _uid => _client.auth.currentUser?.id;

  @override
  void initState() {
    super.initState();
    _loadPrayerForDay();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  String _dateOnly(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return "$y-$m-$day";
  }

  int _completedCount() {
    int c = 0;
    if (fajr) c++;
    if (dhuhr) c++;
    if (asr) c++;
    if (maghrib) c++;
    if (isha) c++;
    return c;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() => _selectedDate = picked);
    _loadPrayerForDay();
  }

  Future<void> _loadPrayerForDay() async {
    final u = _uid;
    if (u == null) return;

    setState(() => _loading = true);
    try {
      final dateStr = _dateOnly(_selectedDate);

      final res = await _client
          .from('daily_prayers')
          .select()
          .eq('user_id', u)
          .eq('prayer_date', dateStr)
          .maybeSingle();

      if (res == null) {
        // no row yet (fresh day)
        setState(() {
          fajr = false;
          dhuhr = false;
          asr = false;
          maghrib = false;
          isha = false;
          _noteController.text = "";
        });
        return;
      }

      setState(() {
        fajr = (res['fajr'] ?? false) as bool;
        dhuhr = (res['dhuhr'] ?? false) as bool;
        asr = (res['asr'] ?? false) as bool;
        maghrib = (res['maghrib'] ?? false) as bool;
        isha = (res['isha'] ?? false) as bool;
        _noteController.text = (res['note'] ?? "").toString();
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Load failed: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _savePrayerForDay() async {
    final u = _uid;
    if (u == null) return;

    setState(() => _loading = true);
    try {
      final dateStr = _dateOnly(_selectedDate);

      final data = {
        'user_id': u,
        'prayer_date': dateStr,
        'fajr': fajr,
        'dhuhr': dhuhr,
        'asr': asr,
        'maghrib': maghrib,
        'isha': isha,
        'note': _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      // Upsert ensures unique (user_id, prayer_date)
      await _client.from('daily_prayers').upsert(
            data,
            onConflict: 'user_id,prayer_date',
          );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Saved ✅"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Save failed: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = _dateOnly(_selectedDate);
    final done = _completedCount();

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 227, 217, 255),
      appBar: AppBar(
        title: const Text("Daily Prayer"),
        centerTitle: true,
        backgroundColor: _primaryGreen,
        actions: [
          IconButton(
            tooltip: "Pick date",
            icon: const Icon(Icons.calendar_month),
            onPressed: _pickDate,
          ),
          IconButton(
            tooltip: "Save",
            icon: const Icon(Icons.save),
            onPressed: _loading ? null : _savePrayerForDay,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                // Header card
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        blurRadius: 6,
                        offset: Offset(0, 3),
                        color: Colors.black12,
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: _primaryGreen.withOpacity(.12),
                        child: Icon(
                          Icons.mosque,
                          color: _primaryGreen,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Prayer Tracker",
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "Date: $dateLabel",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: _primaryGreen.withOpacity(.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "$done / 5",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: _primaryGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                _prayerTile(
                  title: "Fajr",
                  value: fajr,
                  onChanged: (v) => setState(() => fajr = v),
                ),
                _prayerTile(
                  title: "Dhuhr",
                  value: dhuhr,
                  onChanged: (v) => setState(() => dhuhr = v),
                ),
                _prayerTile(
                  title: "Asr",
                  value: asr,
                  onChanged: (v) => setState(() => asr = v),
                ),
                _prayerTile(
                  title: "Maghrib",
                  value: maghrib,
                  onChanged: (v) => setState(() => maghrib = v),
                ),
                _prayerTile(
                  title: "Isha",
                  value: isha,
                  onChanged: (v) => setState(() => isha = v),
                ),

                const SizedBox(height: 12),

                // Notes
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Note (optional)",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _noteController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: "Write something about your day...",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryGreen,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _loading ? null : _savePrayerForDay,
                            child: const Text(
                              "Save Today",
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _prayerTile({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: CheckboxListTile(
        value: value,
        onChanged: (v) => onChanged(v ?? false),
        activeColor: _primaryGreen,
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w900,
          ),
        ),
        subtitle: Text(
          value ? "Completed ✅" : "Not yet",
          style: TextStyle(
            fontSize: 12,
            color: value ? Colors.green.shade700 : Colors.grey.shade700,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
