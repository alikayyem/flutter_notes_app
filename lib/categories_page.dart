import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'view_note_page.dart';

class CategoriesPage extends StatefulWidget {
  final int userId;
  CategoriesPage({required this.userId});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  List<dynamic> allNotes = [];
  bool isLoading = true;
  String selectedCategory = 'Work';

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
    fetchNotes();
  }

  Future<void> fetchNotes() async {
    setState(() => isLoading = true);
    try {
      final response = await http.post(
        Uri.parse("http://mynewnotes.atwebpages.com/backend/get_notes.php"),
        body: {"user_id": widget.userId.toString()},
      );
      final data = json.decode(response.body);
      if (data['status'] == 'success') {
        setState(() => allNotes = data['data'] ?? []);
      }
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  int countFor(String cat) {
    return allNotes.where((n) => (n['category'] ?? 'Other') == cat).length;
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final filtered = allNotes
        .where((n) => (n['category'] ?? 'Other') == selectedCategory)
        .toList();
    final activeStyle =
        categories.firstWhere((c) => c['name'] == selectedCategory);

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
              icon: Icon(Icons.arrow_back,
                  color: isDarkMode ? Colors.white : Colors.black87, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: Text('Categories',
            style: TextStyle(
                color: isDarkMode ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF2A9D8F)))
          : Column(
              children: [
                SizedBox(
                  height: 100,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      final bool isSelected = selectedCategory == cat['name'];
                      return GestureDetector(
                        onTap: () =>
                            setState(() => selectedCategory = cat['name']),
                        child: Container(
                          width: 90,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? cat['color']
                                : (isDarkMode
                                    ? Colors.grey[900]
                                    : Colors.white),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4))
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(cat['icon'],
                                  color:
                                      isSelected ? Colors.white : cat['color'],
                                  size: 22),
                              const SizedBox(height: 6),
                              Text(cat['name'],
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: isSelected
                                          ? Colors.white
                                          : (isDarkMode
                                              ? Colors.grey[300]
                                              : Colors.black87))),
                              const SizedBox(height: 2),
                              Text('${countFor(cat['name'])}',
                                  style: TextStyle(
                                      fontSize: 10,
                                      color: isSelected
                                          ? Colors.white.withOpacity(0.8)
                                          : (isDarkMode
                                              ? Colors.grey[500]
                                              : Colors.grey.shade500))),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Text('No notes in $selectedCategory',
                              style: TextStyle(
                                  color: isDarkMode
                                      ? Colors.grey[500]
                                      : Colors.grey.shade400)))
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final note = filtered[index];
                            return GestureDetector(
                              onTap: () async {
                                await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => ViewNotePage(
                                            noteId: int.parse(
                                                note['id'].toString()),
                                            title: note['title'],
                                            content: note['content'],
                                            category: selectedCategory,
                                            isFavorite: note['is_favorite']
                                                    .toString() ==
                                                '1')));
                                fetchNotes();
                              },
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: isDarkMode
                                      ? Colors.grey[900]
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border(
                                      left: BorderSide(
                                          color: activeStyle['color'],
                                          width: 4)),
                                  boxShadow: [
                                    BoxShadow(
                                        color: Colors.black.withOpacity(0.04),
                                        blurRadius: 10,
                                        offset: const Offset(0, 5))
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(note['title'] ?? '',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: isDarkMode
                                                ? Colors.white
                                                : Colors.black87)),
                                    const SizedBox(height: 4),
                                    Text(note['content'] ?? '',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            fontSize: 13,
                                            color: isDarkMode
                                                ? Colors.grey[400]
                                                : Colors.grey.shade600)),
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
