import 'package:flutter/material.dart';
import '../models/dental_data.dart';

class ClinicStaffScreen extends StatefulWidget {
  final List<AppointmentRecord> appointments;
  final Function(AppointmentRecord) onAddAppointment;
  final Function(String id, String newStatus, {String? notes})
      onUpdateAppointmentStatus;
  final VoidCallback? onLogout;

  const ClinicStaffScreen({
    super.key,
    required this.appointments,
    required this.onAddAppointment,
    required this.onUpdateAppointmentStatus,
    this.onLogout,
  });

  @override
  State<ClinicStaffScreen> createState() => _ClinicStaffScreenState();
}

class _ClinicStaffScreenState extends State<ClinicStaffScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentIndex = 0;

  // Schedule Filters
  String _selectedDoctorFilter = 'All Dentists';
  String _selectedStatusFilter = 'All';
  final String _scheduleDate = '09/11/2026';

  // Patient Records Search
  String _patientSearchQuery = '';
  final List<PatientProfile> _patients = List.from(DentalClinicData.samplePatients);

  // Clinic Operatory Chairs State (TC-11)
  final Map<int, String?> _chairAssignments = {1: null, 2: null};

  // Synchronize chairs with current in-treatment appointments
  void _syncChairs() {
    for (int c = 1; c <= 2; c++) {
      final aptId = _chairAssignments[c];
      if (aptId != null) {
        final exists = widget.appointments.any(
            (a) => a.id == aptId && a.status == 'In Treatment');
        if (!exists) {
          _chairAssignments[c] = null;
        }
      }
    }

    // Auto-place any 'In Treatment' appointments that are not yet assigned to a chair
    final unassigned = widget.appointments
        .where((a) =>
            a.status == 'In Treatment' &&
            _chairAssignments[1] != a.id &&
            _chairAssignments[2] != a.id)
        .toList();

    for (final apt in unassigned) {
      if (_chairAssignments[1] == null) {
        _chairAssignments[1] = apt.id;
      } else if (_chairAssignments[2] == null) {
        _chairAssignments[2] = apt.id;
      }
    }
  }

  AppointmentRecord? _getChairOccupant(int chairNum) {
    final aptId = _chairAssignments[chairNum];
    if (aptId != null) {
      try {
        final apt = widget.appointments.firstWhere((a) => a.id == aptId);
        if (apt.status == 'In Treatment') return apt;
      } catch (_) {}
    }
    return null;
  }

  // Lookup patient allergy for clinical alerts (TC-12)
  String? _getPatientAllergy(AppointmentRecord apt) {
    final cleanName = apt.patientName.toLowerCase().replaceAll(',', '').trim();
    for (final p in _patients) {
      final pClean = p.name.toLowerCase().replaceAll(',', '').trim();
      if (pClean == cleanName ||
          (apt.email.isNotEmpty &&
              p.email.toLowerCase() == apt.email.toLowerCase()) ||
          cleanName.contains(pClean) ||
          pClean.contains(cleanName)) {
        if (p.allergies.isNotEmpty && p.allergies.toLowerCase() != 'none') {
          return p.allergies;
        }
      }
    }
    if (apt.notes != null && apt.notes!.toLowerCase().contains('allerg')) {
      return apt.notes;
    }
    return null;
  }

  void _handleCallPatient(AppointmentRecord apt) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.phone_in_talk, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text('Dialing ${apt.patientName} (${apt.contact})...'),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF10B981),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleSmsPatient(AppointmentRecord apt) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.sms, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text('Sent SMS reminder template to ${apt.contact}.'),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF2563EB),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showCallToChairDialog(AppointmentRecord apt) {
    int selectedChair = 1;
    if (_chairAssignments[1] != null && _chairAssignments[2] == null) {
      selectedChair = 2;
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final chair1Occupant = _getChairOccupant(1);
          final chair2Occupant = _getChairOccupant(2);

          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: const [
                Icon(Icons.chair_alt_rounded, color: Color(0xFF003B81)),
                SizedBox(width: 10),
                Text('Assign Operatory Chair',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Patient: ${apt.patientName}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${apt.serviceName} • ${apt.dentistName}',
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  const Text('Select Operatory Dental Chair (TC-11):',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 10),
                  _buildChairSelectTile(
                    chairNum: 1,
                    occupant: chair1Occupant,
                    isSelected: selectedChair == 1,
                    onTap: chair1Occupant != null && chair1Occupant.id != apt.id
                        ? null
                        : () => setDialogState(() => selectedChair = 1),
                  ),
                  const SizedBox(height: 8),
                  _buildChairSelectTile(
                    chairNum: 2,
                    occupant: chair2Occupant,
                    isSelected: selectedChair == 2,
                    onTap: chair2Occupant != null && chair2Occupant.id != apt.id
                        ? null
                        : () => setDialogState(() => selectedChair = 2),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF003B81),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.check, size: 16),
                label: const Text('Seat Patient in Chair'),
                onPressed: () {
                  setState(() {
                    _chairAssignments[selectedChair] = apt.id;
                    final otherChair = selectedChair == 1 ? 2 : 1;
                    if (_chairAssignments[otherChair] == apt.id) {
                      _chairAssignments[otherChair] = null;
                    }
                  });
                  widget.onUpdateAppointmentStatus(
                    apt.id,
                    'In Treatment',
                    notes: 'Seated at Operatory Chair $selectedChair',
                  );
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          '${apt.patientName} seated in Chair $selectedChair! Live board updated.'),
                      backgroundColor: const Color(0xFF2563EB),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  void _handleFinishProcedure(AppointmentRecord apt) {
    setState(() {
      if (_chairAssignments[1] == apt.id) _chairAssignments[1] = null;
      if (_chairAssignments[2] == apt.id) _chairAssignments[2] = null;
    });
    widget.onUpdateAppointmentStatus(
      apt.id,
      'Completed',
      notes: 'Procedure finished & chair released for sanitization',
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            '${apt.patientName}\'s procedure completed! Chair released and ready for sanitization.'),
        backgroundColor: Colors.purple,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging &&
          _currentIndex != _tabController.index) {
        setState(() {
          _currentIndex = _tabController.index;
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Quick Walk-In Booking Dialog
  void _showWalkInDialog() {
    final nameCtrl = TextEditingController();
    final contactCtrl = TextEditingController();
    DentalService selectedSrv = DentalClinicData.services[0];
    Dentist selectedDoc = DentalClinicData.dentists[1];
    String dateStr = _scheduleDate;
    String timeStr = '11:30 AM';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Row(
              children: const [
                Icon(Icons.person_add_alt_1_rounded,
                    color: Color(0xFF003B81)),
                SizedBox(width: 10),
                Text('New Walk-In Booking',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            content: SingleChildScrollView(
              child: SizedBox(
                width: 440,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Patient Full Name',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: contactCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Contact Number',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<DentalService>(
                      initialValue: selectedSrv,
                      decoration: const InputDecoration(labelText: 'Dental Service'),
                      items: DentalClinicData.services.map((s) {
                        return DropdownMenuItem(
                          value: s,
                          child: Text(s.name, style: const TextStyle(fontSize: 13)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setDialogState(() => selectedSrv = val);
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<Dentist>(
                      initialValue: selectedDoc,
                      decoration: const InputDecoration(labelText: 'Assigned Dentist'),
                      items: DentalClinicData.dentists.map((d) {
                        return DropdownMenuItem(
                          value: d,
                          child: Text(d.name, style: const TextStyle(fontSize: 13)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setDialogState(() => selectedDoc = val);
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            initialValue: dateStr,
                            decoration: const InputDecoration(labelText: 'Date'),
                            onChanged: (v) => dateStr = v,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            initialValue: timeStr,
                            decoration: const InputDecoration(labelText: 'Time'),
                            onChanged: (v) => timeStr = v,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF003B81),
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  if (nameCtrl.text.trim().isEmpty) return;
                  final walkInApt = AppointmentRecord(
                    id: 'walkin_${DateTime.now().millisecondsSinceEpoch}',
                    patientName: nameCtrl.text.trim(),
                    serviceName: selectedSrv.name,
                    dentistName: selectedDoc.name,
                    date: dateStr,
                    time: timeStr,
                    contact: contactCtrl.text.trim().isEmpty
                        ? 'Walk-in'
                        : contactCtrl.text.trim(),
                    email: 'walkin@clinic.local',
                    status: 'Confirmed',
                    notes: 'Registered as clinic walk-in by Staff',
                  );
                  widget.onAddAppointment(walkInApt);
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Walk-in patient added to schedule!'),
                      backgroundColor: Color(0xFF10B981),
                    ),
                  );
                },
                child: const Text('Book & Confirm'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount =
        widget.appointments.where((a) => a.status == 'Pending').length;
    final confirmedCount =
        widget.appointments.where((a) => a.status == 'Confirmed').length;
    final inTreatmentCount =
        widget.appointments.where((a) => a.status == 'In Treatment').length;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Clinic Staff Portal',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Text(
              'DentiCare Administrative Desk',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          if (widget.onLogout != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color(0xFFFEF2F2),
                  foregroundColor: const Color(0xFFDC2626),
                  side: const BorderSide(color: Color(0xFFFECACA), width: 1.2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                ),
                icon: const Icon(Icons.logout_rounded, size: 16),
                label: const Text(
                  'Log Out',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                onPressed: widget.onLogout,
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // KPI Quick Metrics Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: const Color(0xFFEFF6FF),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMetricChip(
                    'Pending Review', '$pendingCount', const Color(0xFFF59E0B)),
                _buildMetricChip(
                    'Confirmed Visits', '$confirmedCount', const Color(0xFF10B981)),
                _buildMetricChip(
                    'In Chair Now', '$inTreatmentCount', const Color(0xFF2563EB)),
              ],
            ),
          ),

          // Live Clinic Chair Occupancy Board (TC-11)
          _buildChairBoardWidget(),

          // Main Tabs
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildApprovalQueueTab(),
                _buildDailyScheduleTab(),
                _buildPatientRecordsTab(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) {
          setState(() {
            _currentIndex = idx;
            _tabController.animateTo(idx);
          });
        },
        destinations: [
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(Icons.inbox_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(Icons.inbox_rounded, color: Color(0xFF003B81)),
            ),
            label: 'Approval Queue',
          ),
          const NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon:
                Icon(Icons.calendar_month_rounded, color: Color(0xFF003B81)),
            label: 'Schedule',
          ),
          const NavigationDestination(
            icon: Icon(Icons.folder_shared_outlined),
            selectedIcon:
                Icon(Icons.folder_shared_rounded, color: Color(0xFF003B81)),
            label: 'Patient Records',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF003B81),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Walk-in Patient'),
        onPressed: _showWalkInDialog,
      ),
    );
  }

  Widget _buildMetricChip(String label, String value, Color color) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 12, color: Colors.black87),
        ),
        Text(
          value,
          style: TextStyle(
              fontSize: 13, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }

  // -------------------------------------------------------------
  // OPERATORY CHAIR OCCUPANCY MONITOR (TC-11)
  // -------------------------------------------------------------
  Widget _buildChairBoardWidget() {
    _syncChairs();
    final chair1 = _getChairOccupant(1);
    final chair2 = _getChairOccupant(2);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF003B81).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(Icons.chair_alt_rounded,
                        size: 16, color: Color(0xFF003B81)),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'CLINIC CHAIR OCCUPANCY (TC-11)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.4,
                      color: Color(0xFF003B81),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.circle, size: 6, color: Color(0xFF10B981)),
                    SizedBox(width: 4),
                    Text(
                      'Live Operatory',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF10B981),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildChairCard(chairNumber: 1, occupant: chair1)),
              const SizedBox(width: 10),
              Expanded(child: _buildChairCard(chairNumber: 2, occupant: chair2)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChairCard(
      {required int chairNumber, required AppointmentRecord? occupant}) {
    final isOccupied = occupant != null;
    final accentColor =
        isOccupied ? const Color(0xFF2563EB) : const Color(0xFF10B981);
    final bgColor =
        isOccupied ? const Color(0xFFEFF6FF) : const Color(0xFFF0FDF4);
    final borderColor =
        isOccupied ? const Color(0xFFBFDBFE) : const Color(0xFFBBF7D0);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.chair_outlined,
                    size: 15,
                    color: accentColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Chair $chairNumber',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: accentColor,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isOccupied ? 'Occupied' : 'Available',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: accentColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (isOccupied) ...[
            Text(
              occupant.patientName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              '${occupant.serviceName} • ${occupant.dentistName}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10, color: Colors.black54),
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              height: 26,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                onPressed: () => _handleFinishProcedure(occupant),
                child: const Text(
                  'Finish & Release',
                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ] else ...[
            const Text(
              'Operatory Ready',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 11,
                color: Color(0xFF047857),
              ),
            ),
            const SizedBox(height: 1),
            const Text(
              'Sanitized for next patient',
              style: TextStyle(fontSize: 10, color: Colors.black54),
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              height: 26,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF047857),
                  side: const BorderSide(color: Color(0xFF6EE7B7)),
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                onPressed: () {
                  final confirmed = widget.appointments
                      .where((a) => a.status == 'Confirmed')
                      .toList();
                  if (confirmed.isNotEmpty) {
                    _showCallToChairDialog(confirmed.first);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'Chair is sanitized and available for upcoming appointments.'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                },
                child: const Text(
                  'Ready / Clean',
                  style:
                      TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildChairSelectTile({
    required int chairNum,
    required AppointmentRecord? occupant,
    required bool isSelected,
    required VoidCallback? onTap,
  }) {
    final isOccupied = occupant != null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF003B81).withValues(alpha: 0.08)
              : (isOccupied ? Colors.grey.shade100 : Colors.white),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF003B81)
                : (isOccupied
                    ? Colors.grey.shade300
                    : const Color(0xFF10B981)),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.chair_alt_rounded,
              color: isSelected
                  ? const Color(0xFF003B81)
                  : (isOccupied ? Colors.grey : const Color(0xFF10B981)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Operatory Chair $chairNum',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color:
                          isSelected ? const Color(0xFF003B81) : Colors.black87,
                    ),
                  ),
                  Text(
                    isOccupied
                        ? 'Occupied by ${occupant.patientName}'
                        : 'Available (Sanitized & Ready)',
                    style: TextStyle(
                      fontSize: 11,
                      color: isOccupied
                          ? Colors.red.shade700
                          : const Color(0xFF059669),
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle,
                  color: Color(0xFF003B81), size: 20)
            else if (isOccupied)
              const Icon(Icons.lock_clock, color: Colors.grey, size: 18),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // CLINICAL ALLERGY ALERT BANNER (TC-12)
  // -------------------------------------------------------------
  Widget _buildAllergyBanner(String allergyText) {
    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFCA5A5), width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded,
              color: Color(0xFFDC2626), size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CLINICAL ALERT: Medical / Drug Allergy Disclosed (TC-12)',
                  style: TextStyle(
                    color: Color(0xFF991B1B),
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  allergyText,
                  style: const TextStyle(
                    color: Color(0xFFDC2626),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Verify contraindications before prescribing antibiotics or treatment.',
                  style: TextStyle(
                    color: Color(0xFF7F1D1D),
                    fontSize: 10.5,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Quick Call / SMS Contact Pill
  Widget _buildContactActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // TAB 1: PENDING APPROVAL QUEUE
  // -------------------------------------------------------------
  Widget _buildApprovalQueueTab() {
    final pendingList =
        widget.appointments.where((a) => a.status == 'Pending').toList();

    if (pendingList.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.check_circle_outline_rounded,
                  size: 64, color: Color(0xFF10B981)),
              SizedBox(height: 16),
              Text(
                'Queue is Clear!',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 6),
              Text(
                'No pending online appointment requests awaiting staff approval.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: pendingList.length,
      itemBuilder: (context, index) {
        final apt = pendingList[index];
        final allergy = _getPatientAllergy(apt);

        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 14),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      apt.patientName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF003B81),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Awaiting Approval',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFB45309),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Clinical Allergy Warning Banner (TC-12)
                if (allergy != null) _buildAllergyBanner(allergy),

                Text(
                  'Service: ${apt.serviceName}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text('Requested Dentist: ${apt.dentistName}',
                    style: const TextStyle(color: Colors.black87)),
                Text('Slot: ${apt.date} at ${apt.time}',
                    style: const TextStyle(color: Colors.black87)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.phone_outlined,
                        size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(apt.contact,
                        style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black87,
                            fontWeight: FontWeight.w500)),
                    const SizedBox(width: 8),
                    _buildContactActionButton(
                      icon: Icons.call,
                      label: 'Call',
                      color: const Color(0xFF10B981),
                      onTap: () => _handleCallPatient(apt),
                    ),
                    const SizedBox(width: 6),
                    _buildContactActionButton(
                      icon: Icons.sms_outlined,
                      label: 'SMS',
                      color: const Color(0xFF2563EB),
                      onTap: () => _handleSmsPatient(apt),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text('Email: ${apt.email}',
                    style: const TextStyle(fontSize: 11, color: Colors.grey)),
                const Divider(height: 20),

                // Approval Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                      ),
                      icon: const Icon(Icons.close, size: 16),
                      label: const Text('Decline'),
                      onPressed: () {
                        widget.onUpdateAppointmentStatus(
                            apt.id, 'Cancelled',
                            notes: 'Declined by clinic staff');
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Appointment request declined.'),
                            backgroundColor: Colors.redAccent,
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.check, size: 16),
                      label: const Text('Approve & Confirm'),
                      onPressed: () {
                        widget.onUpdateAppointmentStatus(
                            apt.id, 'Confirmed',
                            notes: 'Approved by desk receptionist');
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Appointment approved! Patient notified via SMS/Email.'),
                            backgroundColor: Color(0xFF10B981),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // -------------------------------------------------------------
  // TAB 2: DAILY SCHEDULE & CLINIC QUEUE
  // -------------------------------------------------------------
  Widget _buildDailyScheduleTab() {
    // Filter appointments
    final filtered = widget.appointments.where((a) {
      if (_selectedDoctorFilter != 'All Dentists' &&
          a.dentistName != _selectedDoctorFilter) {
        return false;
      }
      if (_selectedStatusFilter != 'All' &&
          a.status != _selectedStatusFilter) {
        return false;
      }
      return true;
    }).toList();

    return Column(
      children: [
        // Filter Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: Colors.white,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedDoctorFilter,
                      decoration: const InputDecoration(
                        labelText: 'Filter by Doctor',
                        isDense: true,
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      ),
                      items: [
                        'All Dentists',
                        'Dr. Grace Cabilles',
                        'Dr. Joana Plewa',
                        'Dr. Ryan Luza',
                        'Dr. Niere Lupmac',
                        'Any Available Dentist',
                      ]
                          .map((d) => DropdownMenuItem(
                              value: d,
                              child: Text(d,
                                  style: const TextStyle(fontSize: 12))))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedDoctorFilter = val);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedStatusFilter,
                      decoration: const InputDecoration(
                        labelText: 'Filter Status',
                        isDense: true,
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      ),
                      items: [
                        'All',
                        'Pending',
                        'Confirmed',
                        'In Treatment',
                        'Completed',
                        'Cancelled',
                      ]
                          .map((s) => DropdownMenuItem(
                              value: s,
                              child: Text(s,
                                  style: const TextStyle(fontSize: 12))))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedStatusFilter = val);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Divider(height: 1),

        // Filtered Schedule List
        Expanded(
          child: filtered.isEmpty
              ? const Center(
                  child: Text('No appointments match current filters.',
                      style: TextStyle(color: Colors.grey)),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(14),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final apt = filtered[i];
                    final allergy = _getPatientAllergy(apt);

                    int? seatedChair;
                    if (apt.status == 'In Treatment') {
                      if (_chairAssignments[1] == apt.id) seatedChair = 1;
                      if (_chairAssignments[2] == apt.id) seatedChair = 2;
                    }

                    Color statusColor = Colors.grey;
                    if (apt.status == 'Pending') {
                      statusColor = const Color(0xFFF59E0B);
                    }
                    if (apt.status == 'Confirmed') {
                      statusColor = const Color(0xFF10B981);
                    }
                    if (apt.status == 'In Treatment') {
                      statusColor = const Color(0xFF2563EB);
                    }
                    if (apt.status == 'Completed') statusColor = Colors.purple;
                    if (apt.status == 'Cancelled') statusColor = Colors.red;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.access_time_rounded,
                                        size: 16, color: Color(0xFF003B81)),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${apt.time} • ${apt.date}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: statusColor.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    apt.status,
                                    style: TextStyle(
                                      color: statusColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Clinical Allergy Warning Banner (TC-12)
                            if (allergy != null) _buildAllergyBanner(allergy),

                            Text(
                              apt.patientName,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            Text(
                                '${apt.serviceName} | Doctor: ${apt.dentistName}',
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 12)),
                            const SizedBox(height: 4),

                            // Contact Row with Call & SMS
                            Row(
                              children: [
                                const Icon(Icons.phone_outlined,
                                    size: 13, color: Colors.grey),
                                const SizedBox(width: 4),
                                Text(apt.contact,
                                    style: const TextStyle(
                                        fontSize: 12, color: Colors.black87)),
                                const SizedBox(width: 8),
                                _buildContactActionButton(
                                  icon: Icons.call,
                                  label: 'Call',
                                  color: const Color(0xFF10B981),
                                  onTap: () => _handleCallPatient(apt),
                                ),
                                const SizedBox(width: 6),
                                _buildContactActionButton(
                                  icon: Icons.sms_outlined,
                                  label: 'SMS',
                                  color: const Color(0xFF2563EB),
                                  onTap: () => _handleSmsPatient(apt),
                                ),
                              ],
                            ),

                            // Seated Chair Badge
                            if (seatedChair != null) ...[
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                      color: const Color(0xFF93C5FD), width: 1),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.chair_alt_rounded,
                                        size: 13, color: Color(0xFF2563EB)),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Currently Seated: Operatory Chair $seatedChair',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1D4ED8),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            if (apt.notes != null) ...[
                              const SizedBox(height: 4),
                              Text('Notes: ${apt.notes}',
                                  style: const TextStyle(
                                      fontSize: 11,
                                      fontStyle: FontStyle.italic)),
                            ],
                            const Divider(height: 16),

                            // Queue Progression Flow Buttons
                            Wrap(
                              spacing: 8,
                              children: [
                                if (apt.status == 'Confirmed')
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF2563EB),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                    ),
                                    icon: const Icon(Icons.chair_alt_rounded,
                                        size: 14),
                                    label: const Text('Call to Chair',
                                        style: TextStyle(fontSize: 11)),
                                    onPressed: () =>
                                        _showCallToChairDialog(apt),
                                  ),
                                if (apt.status == 'In Treatment')
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.purple,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                    ),
                                    icon: const Icon(Icons.check_circle,
                                        size: 14),
                                    label: const Text(
                                        'Finish Procedure (Release Chair)',
                                        style: TextStyle(fontSize: 11)),
                                    onPressed: () =>
                                        _handleFinishProcedure(apt),
                                  ),
                                TextButton.icon(
                                  icon: const Icon(Icons.note_add_outlined,
                                      size: 14),
                                  label: const Text('Add Note',
                                      style: TextStyle(fontSize: 11)),
                                  onPressed: () {
                                    _showAddNoteDialog(context, apt.id);
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _showAddNoteDialog(BuildContext context, String aptId) {
    final noteCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Treatment / Clinic Note'),
        content: TextField(
          controller: noteCtrl,
          decoration: const InputDecoration(
            hintText: 'Enter clinical note (e.g. Tooth #14 cavity filling completed)',
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (noteCtrl.text.isNotEmpty) {
                widget.onUpdateAppointmentStatus(aptId, 'Confirmed',
                    notes: noteCtrl.text.trim());
              }
              Navigator.of(ctx).pop();
            },
            child: const Text('Save Note'),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // TAB 3: PATIENT DIRECTORY & CHARTS
  // -------------------------------------------------------------
  Widget _buildPatientRecordsTab() {
    final filteredPatients = _patients.where((p) {
      final q = _patientSearchQuery.toLowerCase();
      return p.name.toLowerCase().contains(q) || p.contact.contains(q);
    }).toList();

    return Column(
      children: [
        // Search Header
        Padding(
          padding: const EdgeInsets.all(14),
          child: TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'Search patients by name or contact number...',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
            onChanged: (val) {
              setState(() {
                _patientSearchQuery = val;
              });
            },
          ),
        ),

        // Patient Cards List
        Expanded(
          child: filteredPatients.isEmpty
              ? const Center(
                  child: Text('No patient records found matching query.',
                      style: TextStyle(color: Colors.grey)),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  itemCount: filteredPatients.length,
                  itemBuilder: (context, i) {
                    final patient = filteredPatients[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ExpansionTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              const Color(0xFF003B81).withValues(alpha: 0.1),
                          child: const Icon(Icons.person,
                              color: Color(0xFF003B81)),
                        ),
                        title: Text(patient.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                            'DOB: ${patient.birthday} • Sex: ${patient.sex} • Blood: ${patient.bloodType}'),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.phone,
                                        size: 16, color: Colors.grey),
                                    const SizedBox(width: 6),
                                    Text(patient.contact),
                                    const SizedBox(width: 16),
                                    const Icon(Icons.email,
                                        size: 16, color: Colors.grey),
                                    const SizedBox(width: 6),
                                    Text(patient.email),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEF2F2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.warning_amber_rounded,
                                          color: Colors.red, size: 16),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Allergies / Flags: ${patient.allergies}',
                                        style: const TextStyle(
                                            color: Colors.red,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Treatment History & Procedures:',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12),
                                ),
                                const SizedBox(height: 6),
                                ...patient.treatmentHistory.map((t) => Padding(
                                      padding: const EdgeInsets.only(
                                          left: 8, bottom: 4),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.check,
                                              size: 14,
                                              color: Color(0xFF10B981)),
                                          const SizedBox(width: 6),
                                          Text(t,
                                              style: const TextStyle(
                                                  fontSize: 12)),
                                        ],
                                      ),
                                    )),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

