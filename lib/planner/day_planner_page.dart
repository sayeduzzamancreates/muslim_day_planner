import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DayPlannerPage extends StatefulWidget {
  const DayPlannerPage({super.key});

  @override
  State<DayPlannerPage> createState() => _DayPlannerPageState();
}

class _DayPlannerPageState extends State<DayPlannerPage> {
  static const Color _primaryPurple = Color.fromARGB(255, 201, 119, 255);
  static const Color _bgColor = Color.fromARGB(255, 235, 203, 253);

  final _client = Supabase.instance.client;

  DateTime _selectedDate = DateTime.now();
  bool _loading = false;

  List<Map<String, dynamic>> _plans = [];

  String? get _uid => _client.auth.currentUser?.id;

  @override
  void initState() {
    super.initState();
    _loadPlans();
  }

  String _dateOnly(DateTime d) {
    // yyyy-mm-dd
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return "$y-$m-$day";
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
    _loadPlans();
  }

  Future<void> _loadPlans() async {
    final u = _uid;
    if (u == null) return;

    setState(() => _loading = true);
    try {
      final dateStr = _dateOnly(_selectedDate);

      final res = await _client
          .from('day_plans')
          .select()
          .eq('user_id', u)
          .eq('plan_date', dateStr)
          .order('plan_time', ascending: true)
          .order('created_at', ascending: true);

      setState(() => _plans = (res as List).cast<Map<String, dynamic>>());
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Load failed: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openAddEditDialog({Map<String, dynamic>? existing}) async {
    final titleController =
        TextEditingController(text: existing?['title'] ?? "");
    final timeController =
        TextEditingController(text: existing?['plan_time'] ?? "");
    final noteController = TextEditingController(text: existing?['note'] ?? "");

    final formKey = GlobalKey<FormState>();
    bool saving = false;

    await showDialog(
      context: context,
      barrierDismissible: !saving,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setDState) {
            Future<void> save() async {
              if (!formKey.currentState!.validate()) return;

              final u = _uid;
              if (u == null) return;

              setDState(() => saving = true);

              try {
                final data = {
                  'user_id': u,
                  'plan_date': _dateOnly(_selectedDate),
                  'plan_time': timeController.text.trim().isEmpty
                      ? null
                      : timeController.text.trim(),
                  'title': titleController.text.trim(),
                  'note': noteController.text.trim().isEmpty
                      ? null
                      : noteController.text.trim(),
                };

                if (existing == null) {
                  await _client.from('day_plans').insert(data);
                } else {
                  await _client
                      .from('day_plans')
                      .update(data)
                      .eq('id', existing['id']);
                }

                if (!mounted) return;
                Navigator.pop(context);
                _loadPlans();
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text("Save failed: $e"),
                      backgroundColor: Colors.red),
                );
              } finally {
                setDState(() => saving = false);
              }
            }

            return AlertDialog(
              title: Text(existing == null ? "Add Plan" : "Edit Plan"),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      TextFormField(
                        controller: titleController,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return "Title required";
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          labelText: "Title",
                          prefixIcon: const Icon(Icons.checklist),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: timeController,
                        decoration: InputDecoration(
                          labelText: "Time (optional) e.g. 05:30",
                          prefixIcon: const Icon(Icons.access_time),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: noteController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: "Note (optional)",
                          prefixIcon: const Icon(Icons.notes),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving ? null : () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: saving ? null : save,
                  child: saving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text("Save"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _deletePlan(String id) async {
    try {
      await _client.from('day_plans').delete().eq('id', id);
      _loadPlans();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text("Delete failed: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = _dateOnly(_selectedDate);

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text("Day Planner"),
        centerTitle: true,
        backgroundColor: _primaryPurple,
        actions: [
          IconButton(
            tooltip: "Pick date",
            icon: const Icon(Icons.calendar_month),
            onPressed: _pickDate,
          ),
          IconButton(
            tooltip: "Refresh",
            icon: const Icon(Icons.refresh),
            onPressed: _loadPlans,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _primaryPurple,
        onPressed: () => _openAddEditDialog(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          // Date header
          Container(
            margin: const EdgeInsets.all(10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [
                BoxShadow(
                  blurRadius: 5,
                  offset: Offset(0, 2),
                  color: Colors.black12,
                )
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.today, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "Plans for $dateLabel",
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _pickDate,
                  child: const Text("Change"),
                ),
              ],
            ),
          ),

          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _plans.isEmpty
                    ? const Center(
                        child: Text(
                          "No plans yet.\nTap + to add one.",
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                        itemCount: _plans.length,
                        itemBuilder: (context, i) {
                          final p = _plans[i];
                          final time = (p['plan_time'] ?? "").toString();
                          final title = (p['title'] ?? "").toString();
                          final note = (p['note'] ?? "").toString();

                          return Card(
                            elevation: 3,
                            margin: const EdgeInsets.only(bottom: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 12,
                                        backgroundColor:
                                            _primaryPurple.withOpacity(.12),
                                        child: Icon(
                                          Icons.check,
                                          size: 14,
                                          color: _primaryPurple,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          title,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: "Edit",
                                        icon: const Icon(Icons.edit, size: 18),
                                        onPressed: () =>
                                            _openAddEditDialog(existing: p),
                                      ),
                                      IconButton(
                                        tooltip: "Delete",
                                        icon: const Icon(Icons.delete,
                                            size: 18, color: Colors.red),
                                        onPressed: () => _deletePlan(p['id']),
                                      ),
                                    ],
                                  ),
                                  if (time.trim().isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      "Time: $time",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade700,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                  if (note.trim().isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      note,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade800,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
