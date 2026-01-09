import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReflectionPage extends StatefulWidget {
  const ReflectionPage({super.key});

  @override
  State<ReflectionPage> createState() => _ReflectionPageState();
}

class _ReflectionPageState extends State<ReflectionPage> {
  static const Color _primaryGreen = Color.fromARGB(255, 165, 105, 243);
  static const Color _bgColor = Color.fromARGB(255, 236, 219, 255);

  final _client = Supabase.instance.client;

  DateTime _selectedDate = DateTime.now();
  bool _loading = false;

  List<Map<String, dynamic>> _items = [];

  String? get _uid => _client.auth.currentUser?.id;

  @override
  void initState() {
    super.initState();
    _loadReflections();
  }

  String _dateOnly(DateTime d) {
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
    _loadReflections();
  }

  Future<void> _loadReflections() async {
    final u = _uid;
    if (u == null) return;

    setState(() => _loading = true);
    try {
      final dateStr = _dateOnly(_selectedDate);

      final res = await _client
          .from('daily_reflections')
          .select()
          .eq('user_id', u)
          .eq('reflection_date', dateStr)
          .order('created_at', ascending: false);

      setState(() => _items = (res as List).cast<Map<String, dynamic>>());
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
        TextEditingController(text: (existing?['title'] ?? "").toString());
    final noteController =
        TextEditingController(text: (existing?['note'] ?? "").toString());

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
                  'reflection_date': _dateOnly(_selectedDate),
                  'title': titleController.text.trim().isEmpty
                      ? null
                      : titleController.text.trim(),
                  'note': noteController.text.trim(),
                  'updated_at': DateTime.now().toIso8601String(),
                };

                if (existing == null) {
                  await _client.from('daily_reflections').insert(data);
                } else {
                  await _client
                      .from('daily_reflections')
                      .update(data)
                      .eq('id', existing['id']);
                }

                if (!mounted) return;
                Navigator.pop(context);
                _loadReflections();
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
              title:
                  Text(existing == null ? "Add Reflection" : "Edit Reflection"),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: titleController,
                        decoration: InputDecoration(
                          labelText: "Title (optional)",
                          prefixIcon: const Icon(Icons.title),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: noteController,
                        maxLines: 5,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return "Note cannot be empty";
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          labelText: "Your reflection",
                          prefixIcon: const Icon(Icons.edit_note),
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
                    backgroundColor: _primaryGreen,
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

  Future<void> _deleteItem(String id) async {
    try {
      await _client.from('daily_reflections').delete().eq('id', id);
      _loadReflections();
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
        title: const Text("Daily Reflection"),
        centerTitle: true,
        backgroundColor: _primaryGreen,
        actions: [
          IconButton(
            tooltip: "Pick date",
            icon: const Icon(Icons.calendar_month),
            onPressed: _pickDate,
          ),
          IconButton(
            tooltip: "Refresh",
            icon: const Icon(Icons.refresh),
            onPressed: _loadReflections,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _primaryGreen,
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
                    "Reflections for $dateLabel",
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
                : _items.isEmpty
                    ? const Center(
                        child: Text(
                          "No reflections yet.\nTap + to add one.",
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                        itemCount: _items.length,
                        itemBuilder: (context, i) {
                          final r = _items[i];
                          final title = (r['title'] ?? "").toString();
                          final note = (r['note'] ?? "").toString();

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
                                            _primaryGreen.withOpacity(.12),
                                        child: Icon(
                                          Icons.edit,
                                          size: 14,
                                          color: _primaryGreen,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          title.trim().isEmpty
                                              ? "Reflection"
                                              : title,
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
                                            _openAddEditDialog(existing: r),
                                      ),
                                      IconButton(
                                        tooltip: "Delete",
                                        icon: const Icon(Icons.delete,
                                            size: 18, color: Colors.red),
                                        onPressed: () => _deleteItem(r['id']),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    note,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      height: 1.35,
                                      color: Colors.grey.shade800,
                                    ),
                                  ),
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
