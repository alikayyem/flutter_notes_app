import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'view_note_page.dart';

class FavoritesPage extends StatefulWidget {
  final int userId;
  FavoritesPage({required this.userId});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  List<dynamic> favorites = [];
  bool isLoading = true;

  final Map<String, Map<String, dynamic>> categoryStyles = {
    "Work": {"icon": Icons.work_outline, "color": const Color(0xFF2A9D8F)},
    "Personal": {
      "icon": Icons.person_outline,
      "color": const Color(0xFFE76F51)
    },
    "Ideas": {
      "icon": Icons.eighteen_mp_outlined,
      "color": const Color(0xFFE9C46A)
    },
    "Study": {"icon": Icons.school_outlined, "color": const Color(0xFF6C5CE7)},
    "Other": {"icon": Icons.folder_outlined, "color": const Color(0xFF264653)},
  };

  @override
  void initState() {
    super.initState();
    fetchFavorites();
  }

  Future<void> fetchFavorites() async {
    setState(() => isLoading = true);
    try {
      final response = await http.post(
        Uri.parse("http://mynewnotes.atwebpages.com/backend/get_notes.php"),
        body: {"user_id": widget.userId.toString()},
      );
      final data = json.decode(response.body);
      if (data['status'] == 'success') {
        List<dynamic> all = data['data'] ?? [];
        setState(() {
          favorites =
              all.where((n) => n['is_favorite'].toString() == '1').toList();
        });
      }
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      setState(() => isLoading = false);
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
              icon: Icon(Icons.arrow_back,
                  color: isDarkMode ? Colors.white : Colors.black87, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: Text('Favorites',
            style: TextStyle(
                color: isDarkMode ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF2A9D8F)))
          : favorites.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE9C46A).withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.star_border_sharp,
                              size: 48, color: Color(0xFFE9C46A)),
                        ),
                        const SizedBox(height: 20),
                        Text('No favorites yet',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isDarkMode
                                    ? Colors.white
                                    : Colors.black87)),
                        const SizedBox(height: 8),
                        Text('Tap the star on any note to save it here.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 13,
                                color: isDarkMode
                                    ? Colors.grey[400]
                                    : Colors.grey.shade600)),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: favorites.length,
                  itemBuilder: (context, index) {
                    final note = favorites[index];
                    final catName = note['category'] ?? 'Other';
                    final style =
                        categoryStyles[catName] ?? categoryStyles['Other']!;
                    final color = style['color'] as Color;

                    return GestureDetector(
                      onTap: () async {
                        await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => ViewNotePage(
                                    noteId: int.parse(note['id'].toString()),
                                    title: note['title'],
                                    content: note['content'],
                                    category: catName,
                                    isFavorite: true)));
                        fetchFavorites();
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDarkMode ? Colors.grey[900] : Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border:
                              Border(left: BorderSide(color: color, width: 4)),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 10,
                                offset: const Offset(0, 5))
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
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
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          fontSize: 13,
                                          color: isDarkMode
                                              ? Colors.grey[400]
                                              : Colors.grey.shade600)),
                                ],
                              ),
                            ),
                            const Icon(Icons.star_rounded,
                                color: Color(0xFFE9C46A), size: 22),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
