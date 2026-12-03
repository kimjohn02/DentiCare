import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'services/firebase_service.dart';
import 'models/dental_data.dart';
import 'screens/admin_screen.dart';
import 'screens/auth_screens.dart';
import 'screens/appointments_screen.dart';
import 'screens/booking_flow_screen.dart';
import 'screens/clinic_staff_screen.dart';
import 'screens/home_screen.dart';
import 'screens/patient_account_view.dart';
import 'widgets/dentibot_dialog.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // Automatically populate Firestore tables/collections if database is empty
    await DentiFirebaseService.autoSeedIfEmpty();
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }
  runApp(const DentiCareApp());
}

class DentiCareApp extends StatefulWidget {
  const DentiCareApp({super.key});

  @override
  State<DentiCareApp> createState() => _DentiCareAppState();
}

class _DentiCareAppState extends State<DentiCareApp> {
  bool _isDarkMode = false;
  bool _isLargeFont = false;

  void _toggleDarkMode(bool value) {
    setState(() {
      _isDarkMode = value;
    });
  }

  void _toggleLargeFont(bool value) {
    setState(() {
      _isLargeFont = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF003B81);
    const accentCyan = Color(0xFF00A8CC);

    return MaterialApp(
      title: 'DentiCare',
      debugShowCheckedModeBanner: false,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryBlue,
          primary: primaryBlue,
          secondary: accentCyan,
          surface: Colors.white,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F9FD),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: primaryBlue,
          elevation: 0.5,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          elevation: 1.5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: Colors.white,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryBlue,
          primary: const Color(0xFF3B82F6),
          secondary: accentCyan,
          surface: const Color(0xFF1E293B),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1E293B),
          foregroundColor: Colors.white,
          elevation: 0.5,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: const Color(0xFF1E293B),
        ),
      ),
      builder: (context, child) {
        // Accessibility: Large font multiplier for elderly & student persona (Figure 14)
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(_isLargeFont ? 1.22 : 1.0),
          ),
          child: child!,
        );
      },
      home: DentiCareRootShell(
        isDarkMode: _isDarkMode,
        isLargeFont: _isLargeFont,
        onToggleDarkMode: _toggleDarkMode,
        onToggleLargeFont: _toggleLargeFont,
      ),
    );
  }
}

class DentiCareRootShell extends StatefulWidget {
  final bool isDarkMode;
  final bool isLargeFont;
  final ValueChanged<bool> onToggleDarkMode;
  final ValueChanged<bool> onToggleLargeFont;

  const DentiCareRootShell({
    super.key,
    required this.isDarkMode,
    required this.isLargeFont,
    required this.onToggleDarkMode,
    required this.onToggleLargeFont,
  });

  @override
  State<DentiCareRootShell> createState() => _DentiCareRootShellState();
}

class _DentiCareRootShellState extends State<DentiCareRootShell> {
  // Current logged in user (starts with Patient Kim Macpao Lupogan)
  UserAccount? _currentUser = DentalClinicData.sampleUsers[0];
  String _activeRole = 'Patient'; // 'Patient', 'Clinic Staff', 'Administrator'
  int _navIndex = 0; // 0: Home, 1: Book, 2: My Appointments, 3: Account
  String? _lastRegisteredUsername;

  // In-memory Shared State
  final List<UserAccount> _users = List.from(DentalClinicData.sampleUsers);
  final List<DentalService> _services = List.from(DentalClinicData.services);
  final List<Dentist> _dentists = List.from(DentalClinicData.dentists);

  final List<AppointmentRecord> _appointments = [
    const AppointmentRecord(
      id: 'apt_init_pending',
      patientName: 'Lupogan, Kim Macpao',
      serviceName: 'Dental Bracing',
      dentistName: 'Dr. Grace Cabilles',
      date: '09/11/2026',
      time: '8:00 AM',
      contact: '0987-654-3210',
      email: 'kim@gmail.com',
      status: 'Pending',
      notes: 'New booking via Patient Web Portal',
    ),
    const AppointmentRecord(
      id: 'apt_init_confirmed',
      patientName: 'Cagabhion, Ryza',
      serviceName: 'Teeth Whitening',
      dentistName: 'Dr. Joana Plewa',
      date: '09/11/2026',
      time: '1:00 PM',
      contact: '0912-345-6789',
      email: 'ryza@gmail.com',
      status: 'Confirmed',
      notes: 'Confirmed by clinic reception',
    ),
    const AppointmentRecord(
      id: 'apt_init_completed',
      patientName: 'Nuez, Mark',
      serviceName: 'Teeth Cleaning',
      dentistName: 'Dr. Ryan Luza',
      date: '08/20/2026',
      time: '10:00 AM',
      contact: '0922-888-9999',
      email: 'mark.nuez@gmail.com',
      status: 'Completed',
      notes: 'Routine plaque removal performed',
    ),
  ];

  // Patient Notifications State
  List<PatientNotification> _notifications =
      List.from(DentalClinicData.sampleNotifications);

  bool _isCurrentPatientAppointment(AppointmentRecord apt, UserAccount user) {
    final userEmail = user.email.trim().toLowerCase();
    final aptEmail = apt.email.trim().toLowerCase();
    if (userEmail.isNotEmpty && aptEmail.isNotEmpty) {
      return aptEmail == userEmail;
    }
    return apt.patientName.trim().toLowerCase() ==
        user.fullName.trim().toLowerCase();
  }

  void _markNotificationAsRead(String id) {
    setState(() {
      final idx = _notifications.indexWhere((n) => n.id == id);
      if (idx != -1) {
        _notifications[idx] = _notifications[idx].copyWith(isRead: true);
      }
    });
  }

  void _markAllNotificationsAsRead() {
    final currentEmail = _currentUser?.email.trim().toLowerCase();
    if (currentEmail == null || currentEmail.isEmpty) return;
    setState(() {
      _notifications = _notifications.map((n) {
        if (n.patientEmail?.trim().toLowerCase() == currentEmail) {
          return n.copyWith(isRead: true);
        }
        return n;
      }).toList();
    });
  }

  // Appointment Actions
  void _addAppointment(AppointmentRecord record) {
    // Save live appointment directly to Firebase Firestore
    DentiFirebaseService.createAppointment(record).catchError((e) {
      debugPrint('Firestore appointment sync error: $e');
    });

    setState(() {
      _appointments.insert(0, record);
      _notifications.insert(
        0,
        PatientNotification(
          id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
          title: 'Booking Submitted',
          message:
              'Your request for ${record.serviceName} on ${record.date} at ${record.time} has been submitted for clinic confirmation.',
          timeAgo: 'Just now',
          icon: Icons.bookmark_added_rounded,
          color: const Color(0xFF2563EB),
          isRead: false,
          routeAction: 'bookings',
          patientEmail: record.email.trim(),
        ),
      );
      if (_activeRole == 'Patient') {
        _navIndex = 2; // Jump to "My Bookings"
      }
    });
  }

  void _updateAppointmentStatus(String aptId, String newStatus,
      {String? notes}) {
    setState(() {
      final idx = _appointments.indexWhere((a) => a.id == aptId);
      if (idx != -1) {
        final apt = _appointments[idx];
        _appointments[idx] = apt.copyWith(
          status: newStatus,
          notes: notes,
        );

        if (newStatus == 'Confirmed') {
          _notifications.insert(
            0,
            PatientNotification(
              id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
              title: 'Appointment Approved',
              message:
                  'Your visit for ${apt.serviceName} on ${apt.date} at ${apt.time} has been confirmed by the clinic staff.',
              timeAgo: 'Just now',
              icon: Icons.check_circle_rounded,
              color: const Color(0xFF10B981),
              isRead: false,
              routeAction: 'bookings',
              patientEmail: apt.email.trim(),
            ),
          );
        }
      }
    });
  }

  void _cancelAppointment(String aptId) {
    if (_activeRole == 'Patient' && _currentUser != null) {
      final idx = _appointments.indexWhere((a) => a.id == aptId);
      if (idx == -1 ||
          !_isCurrentPatientAppointment(_appointments[idx], _currentUser!)) {
        return;
      }
    }
    _updateAppointmentStatus(aptId, 'Cancelled',
        notes: 'Cancelled by patient');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Appointment has been cancelled.'),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  // Admin Actions
  void _addUser(UserAccount user) {
    setState(() {
      _users.insert(0, user);
    });
  }

  void _updateUser(UserAccount updated) {
    setState(() {
      if (_currentUser?.id == updated.id) {
        _currentUser = updated;
      }
      final idx = _users.indexWhere((u) => u.id == updated.id);
      if (idx != -1) {
        _users[idx] = updated;
      }
    });
  }

  void _deleteUser(String userId) {
    setState(() {
      _users.removeWhere((u) => u.id == userId);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('User account removed successfully.'),
        backgroundColor: Color(0xFFEF4444),
      ),
    );
  }

  void _toggleUserStatus(String userId, String newStatus) {
    setState(() {
      final idx = _users.indexWhere((u) => u.id == userId);
      if (idx != -1) {
        _users[idx] = _users[idx].copyWith(status: newStatus);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('User account status set to: $newStatus'),
        backgroundColor: const Color(0xFF10B981),
      ),
    );
  }

  void _addService(DentalService service) {
    setState(() {
      _services.add(service);
    });
  }

  void _updateService(DentalService service) {
    setState(() {
      final idx = _services.indexWhere((s) => s.id == service.id);
      if (idx != -1) {
        _services[idx] = service;
      }
    });
  }

  void _deleteService(String serviceId) {
    setState(() {
      _services.removeWhere((s) => s.id == serviceId);
    });
  }

  void _addDentist(Dentist dentist) {
    setState(() {
      _dentists.add(dentist);
    });
  }

  void _updateDentist(Dentist dentist) {
    setState(() {
      final idx = _dentists.indexWhere((d) => d.id == dentist.id);
      if (idx != -1) {
        _dentists[idx] = dentist;
      }
    });
  }

  void _deleteDentist(String dentistId) {
    setState(() {
      _dentists.removeWhere((d) => d.id == dentistId);
    });
  }

  void _logout() {
    DentiFirebaseService.signOut().catchError((e) {
      debugPrint('Firebase sign out error: $e');
    });
    setState(() {
      _currentUser = null;
      _navIndex = 0;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('You have been logged out.'),
        backgroundColor: Color(0xFF003B81),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // If not logged in, display the Unified Portal Login Gateway
    if (_currentUser == null) {
      return LoginScreen(
        users: _users,
        initialUsername: _lastRegisteredUsername,
        onLoginSuccess: (user) {
          setState(() {
            _currentUser = user;
            _activeRole = user.role;
            _navIndex = 0;
            _lastRegisteredUsername = null;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Welcome, ${user.fullName} (${user.role})!'),
              backgroundColor: const Color(0xFF10B981),
            ),
          );
        },
        onNavigateToRegister: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (ctx) => RegistrationScreen(
                onRegisterSuccess: (newPatient) {
                  _addUser(newPatient);
                  setState(() {
                    _currentUser = null;
                    _lastRegisteredUsername = newPatient.username;
                    _notifications.insert(
                      0,
                      PatientNotification(
                        id: 'notif_welcome_${DateTime.now().millisecondsSinceEpoch}',
                        title: 'Welcome to DentiCare!',
                        message:
                            'Your new patient account is ready. Tap "Book Now" anytime to schedule your first dental appointment.',
                        timeAgo: 'Just now',
                        icon: Icons.waving_hand_rounded,
                        color: const Color(0xFF003B81),
                        isRead: false,
                        patientEmail: newPatient.email.trim(),
                      ),
                    );
                  });
                  Navigator.of(ctx).pop();
                },
                onBackToLogin: () => Navigator.of(ctx).pop(),
              ),
            ),
          );
        },
        onBackToHome: () {
          setState(() {
            _currentUser = DentalClinicData.sampleUsers[0];
            _activeRole = 'Patient';
            _navIndex = 0;
          });
        },
      );
    }

    final isPatient = _activeRole == 'Patient';
    final isStaff = _activeRole == 'Clinic Staff';
    final isAdmin = _activeRole == 'Administrator';

    final currentPatientAppointments = _appointments
        .where((a) => _isCurrentPatientAppointment(a, _currentUser!))
        .toList();

    final currentEmail = _currentUser!.email.trim().toLowerCase();
    final currentPatientNotifications = _notifications
        .where((n) =>
            n.patientEmail != null &&
            n.patientEmail!.trim().toLowerCase() == currentEmail)
        .toList();

    final patientScreens = [
      DentiCareMainHomeScreen(
        isDarkMode: widget.isDarkMode,
        isLargeFont: widget.isLargeFont,
        onToggleDarkMode: widget.onToggleDarkMode,
        onToggleLargeFont: widget.onToggleLargeFont,
        onNavigateToBooking: () => setState(() => _navIndex = 1),
        onNavigateToAppointments: () => setState(() => _navIndex = 2),
        onNavigateToAuth: () => setState(() => _navIndex = 3),
        notifications: currentPatientNotifications,
        onMarkAsRead: _markNotificationAsRead,
        onMarkAllAsRead: _markAllNotificationsAsRead,
      ),
      BookingFlowScreen(
        key: ValueKey('booking_${_currentUser!.id}'),
        isDarkMode: widget.isDarkMode,
        isLargeFont: widget.isLargeFont,
        onToggleDarkMode: widget.onToggleDarkMode,
        onToggleLargeFont: widget.onToggleLargeFont,
        onAppointmentBooked: _addAppointment,
        services: _services,
        dentists: _dentists,
        currentUser: _currentUser,
      ),
      AppointmentsListScreen(
        appointments: currentPatientAppointments,
        onNavigateToBook: () => setState(() => _navIndex = 1),
        onCancelAppointment: _cancelAppointment,
      ),
      PatientAccountView(
        user: _currentUser!,
        isDarkMode: widget.isDarkMode,
        isLargeFont: widget.isLargeFont,
        onToggleDarkMode: widget.onToggleDarkMode,
        onToggleLargeFont: widget.onToggleLargeFont,
        onLogout: _logout,
        onUpdateUser: _updateUser,
      ),
    ];

    return Scaffold(
      body: isAdmin
          ? AdminScreen(
              users: _users,
              services: _services,
              dentists: _dentists,
              appointments: _appointments,
              onAddUser: _addUser,
              onUpdateUser: _updateUser,
              onDeleteUser: _deleteUser,
              onToggleUserStatus: _toggleUserStatus,
              onAddService: _addService,
              onUpdateService: _updateService,
              onDeleteService: _deleteService,
              onAddDentist: _addDentist,
              onUpdateDentist: _updateDentist,
              onDeleteDentist: _deleteDentist,
              isLargeFont: widget.isLargeFont,
              onToggleLargeFont: widget.onToggleLargeFont,
              onLogout: _logout,
            )
          : (isStaff
              ? ClinicStaffScreen(
                  appointments: _appointments,
                  onAddAppointment: _addAppointment,
                  onUpdateAppointmentStatus: _updateAppointmentStatus,
                  onLogout: _logout,
                )
              : patientScreens[_navIndex]),
      bottomNavigationBar: isPatient
          ? NavigationBar(
              selectedIndex: _navIndex,
              onDestinationSelected: (idx) => setState(() => _navIndex = idx),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home, color: Color(0xFF003B81)),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.add_circle_outline_rounded),
                  selectedIcon:
                      Icon(Icons.add_circle_rounded, color: Color(0xFF003B81)),
                  label: 'Book Now',
                ),
                NavigationDestination(
                  icon: Icon(Icons.calendar_month_outlined),
                  selectedIcon:
                      Icon(Icons.calendar_month, color: Color(0xFF003B81)),
                  label: 'Bookings',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon:
                      Icon(Icons.person, color: Color(0xFF003B81)),
                  label: 'Account',
                ),
              ],
            )
          : null,
      floatingActionButton: isPatient
          ? FloatingActionButton(
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
              tooltip: 'DentiBot Chatbot',
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => const DentiBotDialog(),
                );
              },
              child: const Icon(Icons.smart_toy_rounded),
            )
          : null,
    );
  }
}
