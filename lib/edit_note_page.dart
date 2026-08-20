import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class EditNotePage extends StatefulWidget {
  final int noteId;
  final String initialTitle;
  final String initialContent;
  final String initialCategory;

  EditNotePage({
    required this.noteId,
    required this.initialTitle,
    required this.initialContent,
    this.initialCategory = 'Other',
  });

  @override
  State<EditNotePage> createState() => _EditNotePageState();
}

class _EditNotePageState extends State<EditNotePage> {
  late TextEditingController titleController;
  late TextEditingController contentController;
  bool isLoading = false;
  late String selectedCategory;

  final List<Map<String, dynamic>> categories = [
    {
      "name": "Work",
      "icon": Icons.work_outline,
      "color": const Color(0xFF2A9D8F)
    },
    {
      "name": "Personal",
      "icon": Icons.person_outline,
      "color": const Color(0xFFE76F51)
    },
    {
      "name": "Ideas",
      "icon": Icons.lightbulb_outline,
      "color": const Color(0xFFE9C46A)
    },
    {
      "name": "Study",
      "icon": Icons.school_outlined,
      "color": const Color(0xFF6C5CE7)
    },
    {
      "name": "Other",
      "icon": Icons.folder_outlined,
      "color": const Color(0xFF264653)
    },
  ];

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.initialTitle);
    contentController = TextEditingController(text: widget.initialContent);
    selectedCategory = widget.initialCategory;
  }

  Future<void> editNote() async {
    if (titleController.text.trim().isEmpty ||
        contentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Title and Content cannot be empty')),
      );
      return;
    }

    setState(() => isLoading = true);

    final String apiUrl =
        "http://mynewnotes.atwebpages.com/backend/edit_note.php";

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        body: {
          "note_id": widget.noteId.toString(),
          "title": titleController.text.trim(),
          "content": contentController.text.trim(),
          "category": selectedCategory,
        },
      );

      final data = json.decode(response.body);

      if (data['status'] == 'success') {
        if (!mounted) return;
        Navigator.pop(context, {
          'title': titleController.text.trim(),
          'content': contentController.text.trim(),
          'category': selectedCategory,
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? 'Failed to update note')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDarkMode ? const Color(0xFF121212) : const Color(0xFFF8F9FC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              color: isDarkMode ? Colors.grey[850] : Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
              ],
            ),
            child: IconButton(
              icon: Icon(Icons.close,
                  color: isDarkMode ? Colors.white : Colors.black87, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: Text('Edit Note',
            style: TextStyle(
                color: isDarkMode ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: SizedBox(
                height: 84,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final cat = categories[index];
                    final bool isSelected = selectedCategory == cat['name'];
                    return GestureDetector(
                      onTap: () =>
                          setState(() => selectedCategory = cat['name']),
                      child: Column(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? cat['color']
                                  : (isDarkMode
                                      ? Colors.grey[900]
                                      : Colors.white),
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: isSelected
                                      ? cat['color']
                                      : (isDarkMode
                                          ? Colors.grey[700]!
                                          : Colors.grey.shade300),
                                  width: 1.5),
                            ),
                            child: Icon(cat['icon'],
                                color: isSelected ? Colors.white : cat['color'],
                                size: 22),
                          ),
                          const SizedBox(height: 6),
                          Text(cat['name'],
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isSelected
                                      ? cat['color']
                                      : (isDarkMode
                                          ? Colors.grey[400]
                                          : Colors.grey.shade600))),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: isDarkMode ? Colors.grey[900] : Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 20,
                          offset: const Offset(0, 10))
                    ],
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: titleController,
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: isDarkMode ? Colors.white : Colors.black87),
                        decoration: InputDecoration(
                          hintText: 'Title',
                          hintStyle: TextStyle(
                              color: isDarkMode
                                  ? Colors.grey[600]
                                  : Colors.grey.shade400,
                              fontSize: 20,
                              fontWeight: FontWeight.bold),
                          border: InputBorder.none,
                        ),
                      ),
                      Divider(
                          color: isDarkMode
                              ? Colors.grey[800]
                              : Colors.grey.shade100,
                          thickness: 1.5),
                      TextField(
                        controller: contentController,
                        maxLines: 12,
                        style: TextStyle(
                            fontSize: 16,
                            color: isDarkMode
                                ? Colors.grey[300]
                                : Colors.grey.shade700,
                            height: 1.6),
                        decoration: InputDecoration(
                          hintText: 'Type something...',
                          hintStyle: TextStyle(
                              color: isDarkMode
                                  ? Colors.grey[600]
                                  : Colors.grey.shade400,
                              fontSize: 16),
                          border: InputBorder.none,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: isLoading ? null : editNote,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2A9D8F),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Save Changes',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
