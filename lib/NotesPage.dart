import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'add_note_page.dart';
import 'view_note_page.dart';
import 'account_page.dart';
import 'favorites_page.dart';
import 'categories_page.dart';
import 'calendar_page.dart';
import 'animations.dart';
import 'main.dart';

class NotesPage extends StatefulWidget {
  final int userId;
  final String userName;
  NotesPage({required this.userId, required this.userName});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  List<dynamic> notes = [];
  List<dynamic> filteredNotes = [];
  bool isLoading = true;
  final TextEditingController searchController = TextEditingController();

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
    fetchNotes();
  }

  String get greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  Future<void> fetchNotes() async {
    setState(() => isLoading = true);
    try {
      final response = await http.post(
        Uri.parse("http://mynewnotes.atwebpages.com/backend/get_notes.php"),
        body: {"user_id": widget.userId.toString()},
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          setState(() {
            notes = data['data'] ?? [];
            applyFilters();
          });
        }
      }
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  void applyFilters() {
    List<dynamic> result = notes
        .where((note) => (note['title'] ?? "")
            .toString()
            .toLowerCase()
            .contains(searchController.text.toLowerCase()))
        .toList();
    result.sort((a, b) =>
        (b['id'] ?? 0).toString().compareTo((a['id'] ?? 0).toString()));
    setState(() => filteredNotes = result);
  }

  void filterNotes(String query) {
    applyFilters();
  }

  Future<void> toggleFavoriteQuick(dynamic note) async {
    setState(() {
      note['is_favorite'] = note['is_favorite'].toString() == '1' ? 0 : 1;
    });
    try {
      await http.post(
        Uri.parse(
            "http://mynewnotes.atwebpages.com/backend/toggle_favorite.php"),
        body: {"note_id": note['id'].toString()},
      );
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDarkMode ? const Color(0xFF121212) : const Color(0xFFF8F9FC),
      body: SafeArea(
        child: RefreshIndicator(
          color: const Color(0xFF2A9D8F),
          onRefresh: fetchNotes,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(isDarkMode)),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
                sliver: isLoading
                    ? SliverFillRemaining(
                        child: const Center(
                            child: CircularProgressIndicator(
                                color: Color(0xFF2A9D8F))),
                      )
                    : filteredNotes.isEmpty
                        ? SliverFillRemaining(
                            child: _buildEmptyState(isDarkMode))
                        : SliverToBoxAdapter(child: _buildMasonry(isDarkMode)),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 10,
        color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        elevation: 12,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
                icon: Icon(Icons.home_rounded,
                    size: 26, color: const Color(0xFF2A9D8F)),
                onPressed: () {}),
            IconButton(
                icon: Icon(Icons.star_rounded,
                    size: 26,
                    color: isDarkMode ? Colors.grey[500] : Colors.grey),
                onPressed: () async {
                  await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              FavoritesPage(userId: widget.userId)));
                  fetchNotes();
                }),
            const SizedBox(width: 40),
            IconButton(
                icon: Icon(Icons.category_rounded,
                    size: 24,
                    color: isDarkMode ? Colors.grey[500] : Colors.grey),
                onPressed: () async {
                  await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              CategoriesPage(userId: widget.userId)));
                  fetchNotes();
                }),
            IconButton(
                icon: Icon(Icons.calendar_month_rounded,
                    size: 24,
                    color: isDarkMode ? Colors.grey[500] : Colors.grey),
                onPressed: () async {
                  await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => CalendarPage(userId: widget.userId)));
                  fetchNotes();
                }),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF2A9D8F),
        elevation: 6,
        onPressed: () async {
          final result = await Navigator.push(
              context, fadeSlideRoute(AddNotePage(userId: widget.userId)));
          if (result == true) fetchNotes();
        },
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New Note',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildHeader(bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2A9D8F), Color(0xFF264653)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(36),
          bottomRight: Radius.circular(36),
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
              top: -60,
              right: -40,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.07),
                    shape: BoxShape.circle),
              )),
          Positioned(
              top: 30,
              right: 40,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    shape: BoxShape.circle),
              )),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    AccountPage(userId: widget.userId)));
                      },
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: Colors.white.withOpacity(0.2),
                            child: Text(
                              widget.userName.isNotEmpty
                                  ? widget.userName[0].toUpperCase()
                                  : "U",
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(greeting,
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        letterSpacing: 0.5,
                                        color: Colors.white.withOpacity(0.75))),
                                const SizedBox(height: 2),
                                Text(widget.userName,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: Icon(
                          isDarkMode
                              ? Icons.light_mode_rounded
                              : Icons.dark_mode_rounded,
                          color: Colors.white,
                          size: 22),
                      onPressed: () {
                        themeNotifier.value =
                            isDarkMode ? ThemeMode.light : ThemeMode.dark;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.grey[900] : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 16,
                        offset: const Offset(0, 8))
                  ],
                ),
                child: TextField(
                  controller: searchController,
                  onChanged: filterNotes,
                  style: TextStyle(
                      color: isDarkMode ? Colors.white : Colors.black87),
                  decoration: InputDecoration(
                    hintText: 'Search your notes...',
                    hintStyle: TextStyle(
                        color: isDarkMode
                            ? Colors.grey[500]
                            : Colors.grey.shade400),
                    icon: const Icon(Icons.search_rounded,
                        color: Color(0xFF2A9D8F)),
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.description_rounded,
                        size: 14, color: Colors.white.withOpacity(0.9)),
                    const SizedBox(width: 6),
                    Text('${notes.length} notes saved',
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.9),
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isDarkMode) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: const Color(0xFF2A9D8F).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.note_add_rounded,
                  size: 56, color: Color(0xFF2A9D8F)),
            ),
            const SizedBox(height: 24),
            Text('No notes yet',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87)),
            const SizedBox(height: 8),
            Text('Start capturing your ideas, tasks and memories in one place.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 14,
                    color:
                        isDarkMode ? Colors.grey[400] : Colors.grey.shade600)),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: () async {
                final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => AddNotePage(userId: widget.userId)));
                if (result == true) fetchNotes();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2A9D8F),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Create your first note',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMasonry(bool isDarkMode) {
    List<dynamic> left = [];
    List<dynamic> right = [];
    for (int i = 0; i < filteredNotes.length; i++) {
      if (i % 2 == 0) {
        left.add(filteredNotes[i]);
      } else {
        right.add(filteredNotes[i]);
      }
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: left
                .asMap()
                .entries
                .map((e) => FadeSlideIn(
                    index: e.key * 2,
                    child: _buildNoteCard(e.value, isDarkMode)))
                .toList(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            children: right
                .asMap()
                .entries
                .map((e) => FadeSlideIn(
                    index: e.key * 2 + 1,
                    child: _buildNoteCard(e.value, isDarkMode)))
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildNoteCard(dynamic note, bool isDarkMode) {
    final catName = note['category'] ?? 'Other';
    final style = categoryStyles[catName] ?? categoryStyles['Other']!;
    final color = style['color'] as Color;
    final title = note['title'] ?? '';
    final content = note['content'] ?? '';
    final isFav = note['is_favorite'].toString() == '1';

    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => ViewNotePage(
                    noteId: int.parse(note['id'].toString()),
                    title: title,
                    content: content,
                    category: catName,
                    isFavorite: isFav)));
        if (result == true) fetchNotes();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDarkMode ? Colors.grey[900] : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border(left: BorderSide(color: color, width: 4)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 12,
                offset: const Offset(0, 6))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(style['icon'], color: color, size: 18),
                ),
                BounceStar(
                  isFavorite: isFav,
                  onTap: () => toggleFavoriteQuick(note),
                  inactiveColor:
                      isDarkMode ? Colors.grey[600]! : Colors.grey.shade400,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: isDarkMode ? Colors.white : Colors.black87)),
            const SizedBox(height: 6),
            Text(content,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color:
                        isDarkMode ? Colors.grey[400] : Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }
}
