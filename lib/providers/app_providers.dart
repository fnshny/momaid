import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/reminder_model.dart';
import '../services/notification_service.dart';

// ─── ReminderProvider ────────────────────────────────────────────────────────
class ReminderProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  String _selectedFilter = 'All';

  List<ReminderModel> _reminders = [];

  // IP Asli Server VPS Web Puskesmas
  final String apiUrl = 'http://34.128.88.89/momaid_api/api.php';

  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedFilter => _selectedFilter;

  List<ReminderModel> get reminders {
    if (_selectedFilter == 'All') return _reminders;
    return _reminders.where((r) => r.categoryLabel.toLowerCase() == _selectedFilter.toLowerCase()).toList();
  }

  List<ReminderModel> get todayReminders => _reminders.where((r) => r.status != ReminderStatus.done).toList();

  void setFilter(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  // P1 READ: Ambil pengingat sesuai user yang sedang login
  Future<void> fetchReminders() async {
    final prefs = await SharedPreferences.getInstance();
    final uid = prefs.getInt('user_id') ?? 0;
    if (uid == 0) return; // Jangan jalankan jika belum login

    _isLoading = true;
    notifyListeners();
    try {
      // Menambahkan &user_id agar PHP tau ini data milik siapa
      final response = await http.get(Uri.parse('$apiUrl?action=get_reminders&user_id=$uid'));
      if (response.statusCode == 200 && response.body.isNotEmpty) {
        final List<dynamic> data = json.decode(response.body);
        _reminders = data.map((item) {
          ReminderCategory cat = ReminderCategory.vitamin;
          switch(item['category'].toString().toLowerCase()) {
            case 'medical': cat = ReminderCategory.medical; break;
            case 'hydration': cat = ReminderCategory.hydration; break;
            case 'nutrition': cat = ReminderCategory.nutrition; break;
            case 'rest': cat = ReminderCategory.rest; break;
          }
          ReminderStatus stat = ReminderStatus.pending;
          if (item['status'] == 'done') stat = ReminderStatus.done;
          if (item['status'] == 'urgent') stat = ReminderStatus.urgent;

          return ReminderModel(
            id: item['id'].toString(),
            title: item['title'],
            time: item['time'],
            category: cat,
            status: stat,
          );
        }).toList();
      }
    } catch (e) {
      if (kDebugMode) print('Error Fetch Reminders: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // P1 CREATE: Menambah pengingat ke VPS
Future<void> addReminder(ReminderModel reminder) async {
    final prefs = await SharedPreferences.getInstance();
    final uid = prefs.getInt('user_id') ?? 0;
    if (uid == 0) return;

    _reminders.add(reminder);
    notifyListeners();

    // -- JADWALKAN ALARM NOTIFIKASI (P4) --
    // Kita gunakan waktu milliseconds sebagai ID notifikasi agar unik
    int notifId = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    await NotificationService().scheduleReminder(
      notifId, 
      "Pengingat Momaid: ${reminder.categoryLabel}", 
      "Waktunya untuk: ${reminder.title}", 
      reminder.time
    );

    try {
      await http.post(
        Uri.parse('$apiUrl?action=add_reminder&user_id=$uid'),
        body: json.encode({'title': reminder.title, 'time': reminder.time, 'category': reminder.categoryLabel}),
        headers: {'Content-Type': 'application/json'}
      );
      await fetchReminders(); // Refresh data dari server
    } catch (e) {
      if (kDebugMode) print('Error Add Reminder: $e');
    }
  }

  // P1 UPDATE: Ceklis selesai/belum
  Future<void> toggleDone(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final uid = prefs.getInt('user_id') ?? 0;
    if (uid == 0) return;

    final index = _reminders.indexWhere((r) => r.id == id);
    if (index != -1) {
      // Update UI langsung biar terasa cepat
      _reminders[index].status = _reminders[index].status == ReminderStatus.done ? ReminderStatus.pending : ReminderStatus.done;
      notifyListeners();
      try {
        await http.post(
          Uri.parse('$apiUrl?action=toggle_reminder&user_id=$uid'), 
          body: json.encode({'id': id})
        );
      } catch (e) {
        if (kDebugMode) print('Error Toggle Reminder: $e');
      }
    }
  }

  // P1 DELETE: Menghapus pengingat
  Future<void> deleteReminder(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final uid = prefs.getInt('user_id') ?? 0;
    if (uid == 0) return;

    final index = _reminders.indexWhere((r) => r.id == id);
    if (index != -1) {
      _reminders.removeAt(index);
      notifyListeners();
      try {
        await http.post(
          Uri.parse('$apiUrl?action=delete_reminder&user_id=$uid'), 
          body: json.encode({'id': id})
        );
      } catch (e) {
        if (kDebugMode) print('Error Delete Reminder: $e');
      }
    }
  }
}

// ─── UserProvider ────────────────────────────────────────────────────────────
class UserProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool _isLoggedIn = false; // Awalnya false sampai berhasil checkSession
  int? currentUserId; // Menyimpan ID sesi saat ini

  String name = 'Memuat...';
  String hpht = 'Memuat...';
  int totalVisits = 0;

  // Variabel kalkulasi otomatis untuk UI Claude
  int weekPregnancy = 0;
  int daysLeft = 0;

  // IP Asli Server VPS Web Puskesmas
  final String apiUrl = 'http://34.128.88.89/momaid_api/api.php';

  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  
  // Ambil inisial nama pertama
  String get initials => name.isNotEmpty && name != 'Memuat...' ? name[0].toUpperCase() : 'M';
  
  // Data statis untuk UI
  String get role => 'Ibu Hamil';
  String get clinicName => 'Puskesmas Harapan';

  // --- P3: LOGIN ---
  Future<bool> login(String email, String password) async {
    _isLoading = true; notifyListeners();
    try {
      final res = await http.post(Uri.parse('$apiUrl?action=login'),
          body: json.encode({'email': email, 'password': password}));
      
      if (res.body.isEmpty) return false;
      
      final data = json.decode(res.body);
      if (data['success'] == true) {
        currentUserId = int.parse(data['user_id'].toString());
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('user_id', currentUserId!);
        
        _isLoggedIn = true;
        await fetchProfile(); // Tarik profil langsung setelah login
        return true;
      }
    } catch (e) {
      if (kDebugMode) print('Login Error: $e'); 
    } 
    finally { 
      _isLoading = false; notifyListeners(); 
    }
    return false;
  }

  // --- P3: REGISTER ---
  Future<bool> register(String name, String email, String password, String hpht) async {
    _isLoading = true; notifyListeners();
    try {
      final res = await http.post(Uri.parse('$apiUrl?action=register'),
          body: json.encode({'name': name, 'email': email, 'password': password, 'hpht': hpht}));
      
      if (res.body.isEmpty) return false;

      final data = json.decode(res.body);
      if (data['success'] == true) {
        currentUserId = int.parse(data['user_id'].toString());
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('user_id', currentUserId!);
        
        _isLoggedIn = true;
        await fetchProfile();
        return true;
      }
    } catch (e) { 
      if (kDebugMode) print('Register Error: $e');
    } 
    finally { 
      _isLoading = false; notifyListeners(); 
    }
    return false;
  }

  // --- CEK SESI (Dipanggil di Splash Screen) ---
  Future<void> checkSession() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('user_id')) {
      currentUserId = prefs.getInt('user_id');
      _isLoggedIn = true;
      await fetchProfile();
    } else {
      _isLoggedIn = false;
    }
    notifyListeners();
  }

  // --- P1 READ: AMBIL PROFIL & KALKULASI ---
  Future<void> fetchProfile() async {
    if (currentUserId == null) {
      final prefs = await SharedPreferences.getInstance();
      currentUserId = prefs.getInt('user_id');
      if (currentUserId == null) return; // Batal jika belum login
    }

    _isLoading = true;
    notifyListeners();
    try {
      final response = await http.get(Uri.parse('$apiUrl?action=profile&user_id=$currentUserId'));
      
      if (response.statusCode == 200 && response.body.isNotEmpty) {
        final data = json.decode(response.body);
        name = data['name'] ?? 'Bunda';
        hpht = data['hpht'] ?? '';
        totalVisits = int.tryParse(data['totalVisits'].toString()) ?? 0;
        
        _calculatePregnancy(hpht); // Hitung usia kandungan dari HPHT
      }
    } catch (e) {
      if (kDebugMode) print('Error Fetch Profile: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- FUNGSI KALKULATOR CERDAS ---
  void _calculatePregnancy(String hphtString) {
    try {
      if (hphtString.isEmpty) return;
      DateTime hphtDate = DateTime.parse(hphtString);
      DateTime now = DateTime.now();
      
      int daysPassed = now.difference(hphtDate).inDays;
      
      weekPregnancy = (daysPassed / 7).floor();
      if (weekPregnancy < 0) weekPregnancy = 0;
      if (weekPregnancy > 40) weekPregnancy = 40;

      daysLeft = 280 - daysPassed;
      if (daysLeft < 0) daysLeft = 0;
    } catch (e) {
      weekPregnancy = 0;
      daysLeft = 0;
    }
  }

  // --- P3: LOGOUT ---
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    
    _isLoggedIn = false;
    currentUserId = null;
    name = 'Memuat...';
    hpht = 'Memuat...';
    weekPregnancy = 0;
    daysLeft = 0;
    
    notifyListeners();
  }
}