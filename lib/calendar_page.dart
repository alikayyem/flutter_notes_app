import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'view_note_page.dart';

class CalendarPage extends StatefulWidget {
  final int userId;
  CalendarPage({required this.userId});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  List<dynamic> allNotes = [];
  bool isLoading = true;
  DateTime currentMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? selectedDay;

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

  DateTime? parseDate(dynamic note) {
    try {
      final raw = note['created_at'].toString();
      return DateTime.parse(raw);
    } catch (e) {
      return null;
    }
  }

  bool hasNotesOn(DateTime day) {
    return allNotes.any((n) {
      final d = parseDate(n);
      return d != null &&
          d.year == day.year &&
          d.month == day.month &&
          d.day == day.day;
    });
  }

  List<dynamic> notesOn(DateTime day) {
    return allNotes.where((n) {
      final d = parseDate(n);
      return d != null &&
          d.year == day.year &&
          d.month == day.month &&
          d.day == day.day;
    }).toList();
  }

  void changeMonth(int delta) {
    setState(() {
      currentMonth = DateTime(currentMonth.year, currentMonth.month + delta);
      selectedDay = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final firstDayOfMonth = DateTime(currentMonth.year, currentMonth.month, 1);
    final daysInMonth =
        DateTime(currentMonth.year, currentMonth.month + 1, 0).day;
    final startWeekday = firstDayOfMonth.weekday % 7;

    List<Widget> dayCells = [];
    for (int i = 0; i < startWeekday; i++) {
      dayCells.add(const SizedBox());
    }
    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(currentMonth.year, currentMonth.month, day);
      final bool hasNotes = hasNotesOn(date);
      final bool isSelected = selectedDay != null &&
          selectedDay!.year == date.year &&
          selectedDay!.month == date.month &&
          selectedDay!.day == date.day;
      final bool isToday = DateTime.now().year == date.year &&
          DateTime.now().month == date.month &&
          DateTime.now().day == date.day;

      dayCells.add(
        GestureDetector(
          onTap: () => setState(() => selectedDay = date),
          child: Container(
            margin: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFFDDDDDF)
                  : (isToday
                      ? const Color(0xFF2A9D8F).withOpacity(0.15)
                      : Colors.transparent),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('$day',
                      style: TextStyle(
                          fontWeight: isToday || isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isSelected
                              ? Colors.white
                              : (isDarkMode ? Colors.white : Colors.black87))),
                  if (hasNotes)
                    Container(
                      width: 5,
                      height: 5,
                      margin: const EdgeInsets.only(top: 2),
                      decoration: BoxDecoration(
                        color:
                            isSelected ? Colors.white : const Color(0xFFE76F51),
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final selectedNotes = selectedDay != null ? notesOn(selectedDay!) : [];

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
        title: Text('Calendar',
            style: TextStyle(
                color: isDarkMode ? Colors.red : Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF2A9D8F)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDarkMode ? Colors.grey[900] : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 16,
                            offset: const Offset(0, 8))
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                                icon: const Icon(Icons.chevron_left_rounded),
                                color: const Color(0xFF2A9D8F),
                                onPressed: () => changeMonth(-1)),
                            Text(
                                '${_monthName(currentMonth.month)} ${currentMonth.year}',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: isDarkMode
                                        ? Colors.white
                                        : Colors.black87)),
                            IconButton(
                                icon: const Icon(Icons.chevron_right_rounded),
                                color: const Color(0xFF2A9D8F),
                                onPressed: () => changeMonth(1)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                              .map((d) => Expanded(
                                    child: Center(
                                      child: Text(d,
                                          style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: isDarkMode
                                                  ? Colors.grey[500]
                                                  : Colors.grey.shade500)),
                                    ),
                                  ))
                              .toList(),
                        ),
                        const SizedBox(height: 8),
                        GridView.count(
                          crossAxisCount: 7,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: dayCells,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (selectedDay != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            'Notes on ${selectedDay!.day}/${selectedDay!.month}/${selectedDay!.year}',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: isDarkMode
                                    ? Colors.white
                                    : Colors.black87)),
                        const SizedBox(height: 12),
                        selectedNotes.isEmpty
                            ? Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 20),
                                child: Center(
                                  child: Text('No notes on this day',
                                      style: TextStyle(
                                          color: isDarkMode
                                              ? Colors.grey[500]
                                              : Colors.grey.shade400)),
                                ),
                              )
                            : Column(
                                children: selectedNotes.map((note) {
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
                                                  category: note['category'] ??
                                                      'Other',
                                                  isFavorite:
                                                      note['is_favorite']
                                                              .toString() ==
                                                          '1')));
                                      fetchNotes();
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 10),
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: isDarkMode
                                            ? Colors.grey[900]
                                            : Colors.white,
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: [
                                          BoxShadow(
                                              color: Colors.black
                                                  .withOpacity(0.04),
                                              blurRadius: 8,
                                              offset: const Offset(0, 4))
                                        ],
                                      ),
                                      child: Text(note['title'] ?? '',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: isDarkMode
                                                  ? Colors.white
                                                  : Colors.black87)),
                                    ),
                                  );
                                }).toList(),
                              ),
                      ],
                    ),
                ],
              ),
            ),
    );
  }

  String _monthName(int month) {
    const names = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return names[month - 1];
  }
}
