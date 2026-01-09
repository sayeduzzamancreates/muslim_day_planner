import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const Color _primaryGreen = Color.fromARGB(255, 173, 123, 253);
  static const Color _bgColor = Color.fromARGB(255, 228, 208, 253);

  final _client = Supabase.instance.client;

  bool _loading = true;
  bool _uploading = false;

  String? _name;
  String? _email;
  String? _createdAt;

  String? _avatarUrl;

  String? get _uid => _client.auth.currentUser?.id;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final u = _uid;
    if (u == null) return;

    setState(() => _loading = true);
    try {
      final res =
          await _client.from('profiles').select().eq('id', u).maybeSingle();

      final authEmail = _client.auth.currentUser?.email;

      setState(() {
        _name = (res?['name'] ?? '').toString().trim().isEmpty
            ? "User"
            : (res?['name'] ?? '').toString();

        _email = (res?['email'] ?? authEmail ?? "Unknown").toString();
        _createdAt = (res?['created_at'] ?? '').toString();
        _avatarUrl = (res?['avatar_url'] ?? '').toString().trim().isEmpty
            ? null
            : (res?['avatar_url'] ?? '').toString();
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Profile load failed: $e")),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickAndUploadAvatar() async {
    final u = _uid;
    if (u == null) return;

    try {
      setState(() => _uploading = true);

      final picked = await FilePicker.platform.pickFiles(
        type: FileType.image,
        withData: true, 
      );

      if (picked == null || picked.files.isEmpty) return;

      final file = picked.files.single;
      final Uint8List? bytes = file.bytes;
      if (bytes == null) {
        throw Exception("Could not read image bytes.");
      }

      final ext = (file.extension ?? 'jpg').toLowerCase();
      final filePath =
          "$u/avatar_${DateTime.now().millisecondsSinceEpoch}.$ext";

      
      await _client.storage.from('avatars').uploadBinary(
            filePath,
            bytes,
            fileOptions: FileOptions(
              upsert: true,
              contentType: "image/$ext",
            ),
          );

      
      final publicUrl = _client.storage.from('avatars').getPublicUrl(filePath);

      
      await _client.from('profiles').update({
        'avatar_url': publicUrl,
      }).eq('id', u);

      if (!mounted) return;
      setState(() => _avatarUrl = publicUrl);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile photo updated ✅")),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Upload failed: $e")),
      );
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _editNameDialog() async {
    final u = _uid;
    if (u == null) return;

    final controller = TextEditingController(text: _name ?? "");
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

              setDState(() => saving = true);
              try {
                await _client.from('profiles').update({
                  'name': controller.text.trim(),
                }).eq('id', u);

                if (!mounted) return;
                Navigator.pop(context);
                _loadProfile();

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Name updated ✅")),
                );
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Update failed: $e")),
                );
              } finally {
                setDState(() => saving = false);
              }
            }

            return AlertDialog(
              title: const Text("Edit Name"),
              content: Form(
                key: formKey,
                child: TextFormField(
                  controller: controller,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return "Name required";
                    if (!RegExp(r'^[A-Za-z .]+$').hasMatch(v.trim())) {
                      return "Invalid format";
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    labelText: "Name",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text("Profile"),
        centerTitle: true,
        backgroundColor: _primaryGreen,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 45,
                          backgroundColor: Colors.white,
                          backgroundImage: (_avatarUrl != null)
                              ? NetworkImage(_avatarUrl!)
                              : null,
                          child: (_avatarUrl == null)
                              ? const Icon(Icons.person, size: 40)
                              : null,
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryGreen,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: _uploading ? null : _pickAndUploadAvatar,
                          icon: _uploading
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color.fromARGB(255, 255, 255, 255),
                                  ),
                                )
                              : const Icon(Icons.photo_camera),
                          label: Text(
                              _uploading ? "Uploading..." : "Change Photo"),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          _name ?? "User",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _email ?? "Unknown",
                          style: TextStyle(
                            fontSize: 12,
                            color: const Color.fromARGB(255, 10, 10, 10),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 14),
                        ListTile(
                          leading: const Icon(Icons.edit),
                          title: const Text("Edit Name"),
                          onTap: _editNameDialog,
                        ),
                        if ((_createdAt ?? '').isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              "Joined: $_createdAt",
                              style: TextStyle(
                                fontSize: 11,
                                color: const Color.fromARGB(255, 0, 0, 0),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
