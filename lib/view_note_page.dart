import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'edit_note_page.dart';

class ViewNotePage extends StatefulWidget {
  final String title;
  final String content;
  final int noteId;
  final String category;
  final bool isFavorite;

  ViewNotePage({
    required this.title,
    required this.content,
    required this.noteId,
    this.category = 'Other',
    this.isFavorite = false,
  });

  @override
  State<ViewNotePage> createState() => _ViewNotePageState();
}

class _ViewNotePageState extends State<ViewNotePage> {
  late String currentTitle;
  late String currentContent;
  late String currentCategory;
  late bool isFav;
  bool isDeleting = false;
  bool wasEdited = false;

  final Map<String, Map<String, dynamic>> categoryStyles = {
    "Work": {"icon": Icons.work_outline, "color": const Color(0xFF2A9D8F)},
    "Personal": {
      "icon": Icons.person_outline,
      "color": const Color(0xFFE76F51)
    },
    "Ideas": {
      "icon": Icons.lightbulb_outline,
      "color": const Color(0xFFE9C46A)
    },
    "Study": {"icon": Icons.school_outlined, "color": const Color(0xFF6C5CE7)},
    "Other": {"icon": Icons.folder_outlined, "color": const Color(0xFF264653)},
  };

  @override
  void initState() {
    super.initState();
    currentTitle = widget.title;
    currentContent = widget.content;
    currentCategory = widget.category;
    isFav = widget.isFavorite;
  }

  Future<void> toggleFavorite() async {
    setState(() => isFav = !isFav);
    wasEdited = true;
    try {
      await http.post(
        Uri.parse(
            "http://mynewnotes.atwebpages.com/backend/toggle_favorite.php"),
        body: {"note_id": widget.noteId.toString()},
      );
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> deleteNote() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Note'),
        content: const Text('Are you sure you want to delete this note?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete',
                  style: TextStyle(color: Color(0xFFE74C3C)))),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => isDeleting = true);

    try {
      final response = await http.post(
        Uri.parse("http://mynewnotes.atwebpages.com/backend/delete_note.php"),
        body: {"note_id": widget.noteId.toString()},
      );
      final data = json.decode(response.body);
      if (data['status'] == 'success') {
        if (!mounted) return;
        Navigator.pop(context, true);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['message'] ?? 'Failed to delete')));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => isDeleting = false);
    }
  }

  Future<void> openEdit() async {
    final result = await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => EditNotePage(
                noteId: widget.noteId,
                initialTitle: currentTitle,
                initialContent: currentContent,
                initialCategory: currentCategory)));
    if (result is Map) {
      setState(() {
        currentTitle = result['title'];
        currentContent = result['content'];
        currentCategory = result['category'] ?? currentCategory;
        wasEdited = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final style = categoryStyles[currentCategory] ?? categoryStyles['Other']!;

    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, wasEdited);
        return false;
      },
      child: Scaffold(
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
                  BoxShadow(
                      color: Colors.black.withOpacity(0.05), blurRadius: 10)
                ],
              ),
              child: IconButton(
                icon: Icon(Icons.arrow_back,
                    color: isDarkMode ? Colors.white : Colors.black87,
                    size: 20),
                onPressed: () => Navigator.pop(context, wasEdited),
              ),
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.grey[850] : Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.05), blurRadius: 10)
                  ],
                ),
                child: IconButton(
                  icon: Icon(
                      isFav ? Icons.star_rounded : Icons.star_border_rounded,
                      color: isFav
                          ? const Color(0xFFE9C46A)
                          : (isDarkMode ? Colors.white : Colors.black87),
                      size: 22),
                  onPressed: toggleFavorite,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.grey[850] : Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.05), blurRadius: 10)
                  ],
                ),
                child: IconButton(
                  icon: Icon(Icons.edit_outlined,
                      color: isDarkMode ? Colors.white : Colors.black87,
                      size: 20),
                  onPressed: openEdit,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 8, 16, 8),
              child: Container(
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.grey[850] : Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.05), blurRadius: 10)
                  ],
                ),
                child: IconButton(
                  icon: isDeleting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Color(0xFFE74C3C)))
                      : const Icon(Icons.delete_outline,
                          color: Color(0xFFE74C3C), size: 20),
                  onPressed: isDeleting ? null : deleteNote,
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: (style['color'] as Color).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(style['icon'], size: 14, color: style['color']),
                      const SizedBox(width: 6),
                      Text(currentCategory,
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: style['color'])),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  currentTitle,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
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
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Text(
                        currentContent,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.8,
                          color: isDarkMode
                              ? Colors.grey[300]
                              : Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
