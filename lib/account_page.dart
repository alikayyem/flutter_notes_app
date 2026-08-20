import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'login.dart';

class AccountPage extends StatefulWidget {
  final int userId;
  AccountPage({required this.userId});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  bool isLoading = true;
  bool isEditing = false;
  bool isSaving = false;
  bool isChangingPassword = false;
  bool isDeletingAccount = false;
  bool showPasswordSection = false;

  String firstName = '';
  String lastName = '';
  String email = '';
  DateTime? birthday;
  int totalNotes = 0;
  int totalFavorites = 0;

  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController currentPasswordController =
      TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchAccount();
  }

  int calculateAge(DateTime b) {
    final now = DateTime.now();
    int age = now.year - b.year;
    if (now.month < b.month || (now.month == b.month && now.day < b.day)) {
      age--;
    }
    return age;
  }

  Future<void> fetchAccount() async {
    setState(() => isLoading = true);
    try {
      final response = await http.post(
        Uri.parse("http://mynewnotes.atwebpages.com/backend/get_account.php"),
        body: {"user_id": widget.userId.toString()},
      );
      final data = json.decode(response.body);
      if (data['status'] == 'success') {
        setState(() {
          firstName = data['first_name'] ?? '';
          lastName = data['last_name'] ?? '';
          email = data['email'] ?? '';
          totalNotes = data['total_notes'] ?? 0;
          totalFavorites = data['total_favorites'] ?? 0;
          if (data['birthday'] != null &&
              data['birthday'].toString().isNotEmpty) {
            birthday = DateTime.parse(data['birthday']);
          }
          firstNameController.text = firstName;
          lastNameController.text = lastName;
          emailController.text = email;
        });
      }
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> selectBirthday() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: birthday ?? DateTime(2005),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF2A9D8F),
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => birthday = picked);
    }
  }

  Future<void> saveChanges() async {
    if (firstNameController.text.trim().isEmpty ||
        lastNameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        birthday == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    setState(() => isSaving = true);

    try {
      final response = await http.post(
        Uri.parse(
            "http://mynewnotes.atwebpages.com/backend/update_account.php"),
        body: {
          "user_id": widget.userId.toString(),
          "first_name": firstNameController.text.trim(),
          "last_name": lastNameController.text.trim(),
          "email": emailController.text.trim(),
          "birthday": "${birthday!.year}-${birthday!.month}-${birthday!.day}",
        },
      );
      final data = json.decode(response.body);
      if (data['status'] == 'success') {
        setState(() {
          firstName = firstNameController.text.trim();
          lastName = lastNameController.text.trim();
          email = emailController.text.trim();
          isEditing = false;
        });
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Account updated')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['message'] ?? 'Failed to update')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => isSaving = false);
    }
  }

  Future<void> changePassword() async {
    if (currentPasswordController.text.isEmpty ||
        newPasswordController.text.isEmpty ||
        confirmPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill all password fields')));
      return;
    }
    if (newPasswordController.text != confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('New passwords do not match')));
      return;
    }

    setState(() => isChangingPassword = true);

    try {
      final response = await http.post(
        Uri.parse(
            "http://mynewnotes.atwebpages.com/backend/change_password.php"),
        body: {
          "user_id": widget.userId.toString(),
          "current_password": currentPasswordController.text,
          "new_password": newPasswordController.text,
        },
      );
      final data = json.decode(response.body);
      if (data['status'] == 'success') {
        currentPasswordController.clear();
        newPasswordController.clear();
        confirmPasswordController.clear();
        setState(() => showPasswordSection = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Password updated')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(data['message'] ?? 'Failed to update password')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => isChangingPassword = false);
    }
  }

  Future<void> deleteAccount() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
            'This will permanently delete your account and all your notes. This cannot be undone.'),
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

    setState(() => isDeletingAccount = true);

    try {
      final response = await http.post(
        Uri.parse(
            "http://mynewnotes.atwebpages.com/backend/delete_account.php"),
        body: {"user_id": widget.userId.toString()},
      );
      final data = json.decode(response.body);
      if (data['status'] == 'success') {
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(context,
            MaterialPageRoute(builder: (_) => LoginPage()), (route) => false);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(data['message'] ?? 'Failed to delete account')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => isDeletingAccount = false);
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
        title: Text('My Account',
            style: TextStyle(
                color: isDarkMode ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
        centerTitle: true,
        actions: [
          if (!isLoading)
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
                  icon: Icon(isEditing ? Icons.close : Icons.edit_outlined,
                      color: isDarkMode ? Colors.white : Colors.black87,
                      size: 20),
                  onPressed: () {
                    setState(() {
                      if (isEditing) {
                        firstNameController.text = firstName;
                        lastNameController.text = lastName;
                        emailController.text = email;
                      }
                      isEditing = !isEditing;
                    });
                  },
                ),
              ),
            ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF2A9D8F)))
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 44,
                      backgroundColor: const Color(0xFF2A9D8F),
                      child: Text(
                        firstName.isNotEmpty ? firstName[0].toUpperCase() : "U",
                        style: const TextStyle(
                            fontSize: 36,
                            color: Colors.white,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (!isEditing)
                      Text('$firstName $lastName',
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color:
                                  isDarkMode ? Colors.white : Colors.black87)),
                    const SizedBox(height: 20),
                    if (!isEditing)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _statCard('Notes', totalNotes.toString(),
                              Icons.description_rounded, isDarkMode),
                          const SizedBox(width: 12),
                          _statCard('Favorites', totalFavorites.toString(),
                              Icons.star_rounded, isDarkMode),
                        ],
                      ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.grey[900] : Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 20,
                              offset: const Offset(0, 10))
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (isEditing) ...[
                            _fieldLabel('First Name', isDarkMode),
                            TextField(
                              controller: firstNameController,
                              style: TextStyle(
                                  color: isDarkMode
                                      ? Colors.white
                                      : Colors.black87),
                              decoration: const InputDecoration(
                                  border: UnderlineInputBorder()),
                            ),
                            const SizedBox(height: 16),
                            _fieldLabel('Last Name', isDarkMode),
                            TextField(
                              controller: lastNameController,
                              style: TextStyle(
                                  color: isDarkMode
                                      ? Colors.white
                                      : Colors.black87),
                              decoration: const InputDecoration(
                                  border: UnderlineInputBorder()),
                            ),
                            const SizedBox(height: 16),
                            _fieldLabel('Email', isDarkMode),
                            TextField(
                              controller: emailController,
                              keyboardType: TextInputType.emailAddress,
                              style: TextStyle(
                                  color: isDarkMode
                                      ? Colors.white
                                      : Colors.black87),
                              decoration: const InputDecoration(
                                  border: UnderlineInputBorder()),
                            ),
                            const SizedBox(height: 16),
                            _fieldLabel('Birthday', isDarkMode),
                            GestureDetector(
                              onTap: selectBirthday,
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  border: Border(
                                      bottom: BorderSide(
                                          color: isDarkMode
                                              ? Colors.grey[700]!
                                              : Colors.grey.shade400)),
                                ),
                                child: Text(
                                  birthday == null
                                      ? 'Select date'
                                      : '${birthday!.day}/${birthday!.month}/${birthday!.year}',
                                  style: TextStyle(
                                      color: isDarkMode
                                          ? Colors.white
                                          : Colors.black87),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: isSaving ? null : saveChanges,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2A9D8F),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14)),
                                ),
                                child: isSaving
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2))
                                    : const Text('Save Changes',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ] else ...[
                            _infoRow(Icons.email_outlined, 'Email', email,
                                isDarkMode),
                            const Divider(height: 30),
                            _infoRow(
                                Icons.cake_outlined,
                                'Birthday',
                                birthday == null
                                    ? '-'
                                    : '${birthday!.day}/${birthday!.month}/${birthday!.year}',
                                isDarkMode),
                            const Divider(height: 30),
                            _infoRow(
                                Icons.person_outline,
                                'Age',
                                birthday == null
                                    ? '-'
                                    : '${calculateAge(birthday!)} years old',
                                isDarkMode),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.grey[900] : Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 20,
                              offset: const Offset(0, 10))
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () => setState(() =>
                                showPasswordSection = !showPasswordSection),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Change Password',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: isDarkMode
                                            ? Colors.white
                                            : Colors.black87)),
                                Icon(
                                    showPasswordSection
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    color: isDarkMode
                                        ? Colors.white
                                        : Colors.black87),
                              ],
                            ),
                          ),
                          if (showPasswordSection) ...[
                            const SizedBox(height: 16),
                            _fieldLabel('Current Password', isDarkMode),
                            TextField(
                              controller: currentPasswordController,
                              obscureText: true,
                              style: TextStyle(
                                  color: isDarkMode
                                      ? Colors.white
                                      : Colors.black87),
                              decoration: const InputDecoration(
                                  border: UnderlineInputBorder()),
                            ),
                            const SizedBox(height: 16),
                            _fieldLabel('New Password', isDarkMode),
                            TextField(
                              controller: newPasswordController,
                              obscureText: true,
                              style: TextStyle(
                                  color: isDarkMode
                                      ? Colors.white
                                      : Colors.black87),
                              decoration: const InputDecoration(
                                  border: UnderlineInputBorder()),
                            ),
                            const SizedBox(height: 16),
                            _fieldLabel('Confirm New Password', isDarkMode),
                            TextField(
                              controller: confirmPasswordController,
                              obscureText: true,
                              style: TextStyle(
                                  color: isDarkMode
                                      ? Colors.white
                                      : Colors.black87),
                              decoration: const InputDecoration(
                                  border: UnderlineInputBorder()),
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed:
                                    isChangingPassword ? null : changePassword,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2A9D8F),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14)),
                                ),
                                child: isChangingPassword
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2))
                                    : const Text('Update Password',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (_) => LoginPage()),
                            (route) => false),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE74C3C),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        icon: const Icon(Icons.logout),
                        label: const Text('Logout'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: isDeletingAccount ? null : deleteAccount,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFE74C3C),
                          side: const BorderSide(color: Color(0xFFE74C3C)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        icon: isDeletingAccount
                            ? const SizedBox(
                                height: 16,
                                width: 16,
                                child: CircularProgressIndicator(
                                    color: Color(0xFFE74C3C), strokeWidth: 2))
                            : const Icon(Icons.delete_outline),
                        label: const Text('Delete Account'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, bool isDarkMode) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isDarkMode ? Colors.grey[900] : Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 5))
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF2A9D8F), size: 20),
            const SizedBox(height: 6),
            Text(value,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: isDarkMode ? Colors.white : Colors.black87)),
            Text(label,
                style: TextStyle(
                    fontSize: 11,
                    color:
                        isDarkMode ? Colors.grey[400] : Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }

  Widget _fieldLabel(String text, bool isDarkMode) {
    return Text(text,
        style: TextStyle(
            fontSize: 12,
            color: isDarkMode ? Colors.grey[400] : Colors.grey.shade600));
  }

  Widget _infoRow(IconData icon, String label, String value, bool isDarkMode) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF2A9D8F), size: 22),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(
                      fontSize: 12,
                      color: isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey.shade600)),
              const SizedBox(height: 2),
              Text(value,
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isDarkMode ? Colors.white : Colors.black87)),
            ],
          ),
        ),
      ],
    );
  }
}
