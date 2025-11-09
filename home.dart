import 'package:flutter/material.dart';
import 'dart:async';
import 'package:geolocator/geolocator.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Guardians Girls App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: const Color(0xFFE9E3F9),
        scaffoldBackgroundColor: const Color(0xFFF3EFFA),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Color(0xFF8265A7)),
          bodyMedium: TextStyle(color: Color(0xFF8265A7)),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  double _fillPercent = 0.0;
  Timer? _fillTimer;
  bool _sosActivated = false;
  bool _slideAvailable = false;
  bool _showCentralSOS = false;
  String? _openedPanel;

  late AnimationController _slideRightController;
  late Animation<Offset> _slideRightAnimation;

  late AnimationController _slideLeftController;
  late Animation<Offset> _slideLeftAnimation;

  late AnimationController _slideUpController;
  late Animation<Offset> _slideUpAnimation;

  Offset _sosOffset = Offset.zero;

  @override
  void initState() {
    super.initState();

    _slideRightController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideRightAnimation = Tween<Offset>(
      begin: const Offset(1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideRightController,
      curve: Curves.easeInOut,
    ));

    _slideLeftController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideLeftAnimation = Tween<Offset>(
      begin: const Offset(-1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideLeftController,
      curve: Curves.easeInOut,
    ));

    _slideUpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideUpAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideUpController,
      curve: Curves.easeInOut,
    ));
  }

  void _onSOSPressed() {
    setState(() {
      _fillPercent = 0.0;
      _sosActivated = false;
      _slideAvailable = false;
      _showCentralSOS = false;
    });
    _closeAllPanels();
    _fillTimer?.cancel();
    _fillTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      setState(() {
        _fillPercent += 0.05;
        if (_fillPercent >= 1) {
          timer.cancel();
          _activateSOS();
        }
      });
    });
  }

  void _onSOSReleased() {
    _fillTimer?.cancel();
    setState(() {
      if (_fillPercent >= 1) {
        _activateSOS();
      } else {
        _fillPercent = 0.0;
      }
    });
  }

  void _activateSOS() {
    setState(() {
      _sosActivated = true;
      _slideAvailable = true;
      _showCentralSOS = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Emergency message sent!')),
    );
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (!_slideAvailable) return;
    setState(() {
      _sosOffset += details.delta;
      _sosOffset = Offset(
        _sosOffset.dx.clamp(-100.0, 100.0),
        _sosOffset.dy.clamp(-100.0, 100.0),
      );
    });
  }

  void _onDragEnd(DragEndDetails details) {
    if (!_slideAvailable) return;

    final dx = _sosOffset.dx;
    final dy = _sosOffset.dy;

    const slideThreshold = 50;
    if (dy < -slideThreshold) {
      _showPanel('up');
    } else if (dx > slideThreshold) {
      _showPanel('right');
    } else if (dx < -slideThreshold) {
      _showPanel('left');
    } else if (dy > slideThreshold) {
      _cancelSOS();
    } else if (_openedPanel != null) {
      _openSelectedPanel();
    } else {
      _closeAllPanels();
    }
    setState(() {
      _sosOffset = Offset.zero;
    });
  }

  void _showPanel(String direction) {
    _closeAllPanels();
    setState(() {
      _openedPanel = direction;
    });

    if (direction == 'up') {
      _slideUpController.forward();
    } else if (direction == 'right') {
      _slideRightController.forward();
    } else if (direction == 'left') {
      _slideLeftController.forward();
    }
  }

  void _openSelectedPanel() {
    if (_openedPanel == 'up') {
      _slideUpController.forward();
    } else if (_openedPanel == 'right') {
      _slideRightController.forward();
    } else if (_openedPanel == 'left') {
      _slideLeftController.forward();
    }
  }

  void _closeAllPanels() {
    _slideRightController.reset();
    _slideLeftController.reset();
    _slideUpController.reset();
    setState(() {
      _openedPanel = null;
    });
  }

  void _cancelSOS() {
    setState(() {
      _sosActivated = false;
      _slideAvailable = false;
      _showCentralSOS = false;
      _fillPercent = 0.0;
      _openedPanel = null;
    });
    _closeAllPanels();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('SOS Cancelled')),
    );
  }

  void _onMedicalServicesSelected() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Medical services alert sent to all contacts!')),
    );
  }

  Widget _contactTile(String label, IconData icon) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFF8265A7)),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: Color(0xFF8265A7))),
      ],
    );
  }

  Widget _navButton({required IconData icon, required String label, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: const Color(0xFFB8A9D9), size: 32),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFB8A9D9),
              fontWeight: FontWeight.w600,
              fontSize: 13,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Center(
            child: Text(
              !_sosActivated
                  ? 'Home Content Here'
                  : 'SOS Activated!\nSlide the SOS ball\n(up: Medical, right: Contacts, left: Emergency, down: Cancel)',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF8265A7),
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
          ),
          // RIGHT Slide: Contacts
          SlideTransition(
            position: _slideRightAnimation,
            child: Align(
              alignment: Alignment.centerRight,
              child: Container(
                width: 140,
                height: 180,
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9E3F9),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    const Text(
                      'Contacts',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFF8265A7),
                      ),
                    ),
                    _contactTile('Lady Rep', Icons.female),
                    _contactTile('Hostel Warden', Icons.home),
                  ],
                ),
              ),
            ),
          ),
          // LEFT Slide: Emergency
          SlideTransition(
            position: _slideLeftAnimation,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 120,
                height: 150,
                margin: const EdgeInsets.only(left: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9E3F9),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Emergency',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF8265A7))),
                    IconButton(
                      onPressed: () {
                        // Add emergency call logic
                      },
                      icon: const Icon(Icons.call, color: Color(0xFF8265A7)),
                      iconSize: 32,
                    ),
                    const Text(
                      'Call Emergency',
                      style: TextStyle(color: Color(0xFF8265A7)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // UP Slide: Medical Services
          SlideTransition(
            position: _slideUpAnimation,
            child: Align(
              alignment: Alignment.topCenter,
              child: Container(
                width: 160,
                height: 150,
                margin: const EdgeInsets.only(top: 60),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9E3F9),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Medical Services',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF8265A7))),
                    ElevatedButton(
                      onPressed: _onMedicalServicesSelected,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8265A7),
                        minimumSize: const Size(double.infinity, 40),
                      ),
                      child: const Text('Send Medical Alert'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // SOS BALL
          AnimatedAlign(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
            alignment: _showCentralSOS ? Alignment.center : Alignment.bottomCenter,
            child: GestureDetector(
              onPanUpdate: _onDragUpdate,
              onPanEnd: _onDragEnd,
              onTapDown: (_) => _onSOSPressed(),
              onTapUp: (_) => _onSOSReleased(),
              child: Transform.translate(
                offset: _sosOffset,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFB8A9D9),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                      ),
                      width: 90,
                      height: 90,
                    ),
                    SizedBox(
                      width: 90,
                      height: 90,
                      child: CircularProgressIndicator(
                        value: _fillPercent,
                        strokeWidth: 9,
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(Color(0xFF8265A7)),
                        backgroundColor: const Color(0xFFE9E3F9),
                      ),
                    ),
                    const Text(
                      'SOS',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF8265A7),
                        fontSize: 28,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.only(bottom: 0),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFE9E3F9).withOpacity(0.85),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(32),
            topRight: Radius.circular(32),
          ),
        ),
        height: 100,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _navButton(icon: Icons.group, label: "Pals"),
            _navButton(
                icon: Icons.assignment_turned_in,
                label: "Attendance",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AttendanceScreen()),
                  );
                }),
            _navButton(icon: Icons.headset_mic, label: "Support"),
            _navButton(
                icon: Icons.location_on,
                label: "Location",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const LocationScreen()),
                  );
                }),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _slideRightController.dispose();
    _slideLeftController.dispose();
    _slideUpController.dispose();
    _fillTimer?.cancel();
    super.dispose();
  }
}

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  bool morningAttendanceGiven = false;
  bool eveningAttendanceGiven = false;
  bool leaveApplied = false;
  bool leaveApproved = false;

  Timer? reminderTimer;

  final TimeOfDay morningStart = const TimeOfDay(hour: 7, minute: 0);
  final TimeOfDay morningEnd = const TimeOfDay(hour: 9, minute: 0);
  final TimeOfDay eveningStart = const TimeOfDay(hour: 19, minute: 0);
  final TimeOfDay eveningEnd = const TimeOfDay(hour: 21, minute: 0);

  @override
  void initState() {
    super.initState();
    _startReminderIfNeeded();
  }

  bool _isCurrentTimeInRange(TimeOfDay start, TimeOfDay end) {
    final now = TimeOfDay.now();
    final nowMinutes = now.hour * 60 + now.minute;
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;
    return nowMinutes >= startMinutes && nowMinutes <= endMinutes;
  }

  void _startReminderIfNeeded() {
    reminderTimer?.cancel();

    if (leaveApproved) return;

    bool needReminder = false;
    if (_isCurrentTimeInRange(morningStart, morningEnd) && !morningAttendanceGiven) {
      needReminder = true;
    } else if (_isCurrentTimeInRange(eveningStart, eveningEnd) && !eveningAttendanceGiven) {
      needReminder = true;
    }

    if (needReminder) {
      reminderTimer = Timer.periodic(const Duration(minutes: 30), (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        if (leaveApproved) {
          timer.cancel();
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reminder: Please give your biometric attendance')),
        );
      });
    }
  }

  void _applyLeave() {
    setState(() {
      leaveApplied = true;
      leaveApproved = true;
      morningAttendanceGiven = true;
      eveningAttendanceGiven = true;
    });
    reminderTimer?.cancel();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Hostel leave approved. Attendance reminders disabled.')),
    );
  }

  void _markMorningAttendance() {
    setState(() {
      morningAttendanceGiven = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Morning attendance marked')),
    );
  }

  void _markEveningAttendance() {
    setState(() {
      eveningAttendanceGiven = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Evening attendance marked')),
    );
  }

  Widget _attendanceCard({
    required String title,
    required TimeOfDay start,
    required TimeOfDay end,
    required bool attendanceGiven,
    required VoidCallback onMarkAttendance,
  }) {
    bool inTimeSlot = _isCurrentTimeInRange(start, end);
    return Card(
      color: attendanceGiven ? Colors.green[100] : Colors.white,
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: ListTile(
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: attendanceGiven ? Colors.green[900] : Colors.black,
          ),
        ),
        subtitle: Text(
            'Time slot: ${start.format(context)} - ${end.format(context)}\nStatus: ${attendanceGiven ? 'Present' : inTimeSlot ? 'Pending' : 'Not in time slot'}'),
        trailing: attendanceGiven
            ? const Icon(Icons.check_circle, color: Colors.green)
            : inTimeSlot
                ? ElevatedButton(
                    onPressed: onMarkAttendance,
                    child: const Text('Mark Attendance'),
                  )
                : null,
      ),
    );
  }

  Widget _leaveCard() {
    return Card(
      color: leaveApplied ? Colors.orange[100] : Colors.white,
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: ListTile(
        title: const Text(
          'Hostel Leave Application',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          leaveApplied
              ? (leaveApproved ? 'Leave approved. Attendance reminders disabled.' : 'Leave request pending approval.')
              : 'Apply for hostel leave if going out',
        ),
        trailing: leaveApplied
            ? leaveApproved
                ? const Icon(Icons.check_circle, color: Colors.orange)
                : const CircularProgressIndicator()
            : ElevatedButton(
                onPressed: _applyLeave,
                child: const Text('Apply Leave'),
              ),
      ),
    );
  }

  @override
  void dispose() {
    reminderTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance'),
        backgroundColor: Colors.purple[200],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          _attendanceCard(
            title: 'Morning Biometric Attendance',
            start: morningStart,
            end: morningEnd,
            attendanceGiven: morningAttendanceGiven,
            onMarkAttendance: _markMorningAttendance,
          ),
          _attendanceCard(
            title: 'Evening Biometric Attendance',
            start: eveningStart,
            end: eveningEnd,
            attendanceGiven: eveningAttendanceGiven,
            onMarkAttendance: _markEveningAttendance,
          ),
          const SizedBox(height: 20),
          _leaveCard(),
        ],
      ),
    );
  }
}

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  Position? _currentPosition;
  final double hostelLat = 21.1458;
  final double hostelLng = 79.0882;

  double _distanceMeters = 0;
  int _notificationFrequencyMinutes = 5;
  Timer? _reminderTimer;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        return;
      }
    }
    Position pos =
        await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    setState(() {
      _currentPosition = pos;
      _distanceMeters = Geolocator.distanceBetween(
        pos.latitude,
        pos.longitude,
        hostelLat,
        hostelLng,
      );
    });
  }

  Duration _getEstimatedTime() {
    const walkingSpeedMps = 1.39;
    final seconds = _distanceMeters / walkingSpeedMps;
    return Duration(seconds: seconds.round());
  }

  void _startReminders() {
    final now = DateTime.now();
    final estimatedDuration = _getEstimatedTime();
    final latestLeaveTime = DateTime(now.year, now.month, now.day, 20, 30);
    final inTime = DateTime(now.year, now.month, now.day, 21, 0);

    if (now.isBefore(latestLeaveTime)) {
      final leaveAlertTime = DateTime(now.year, now.month, now.day, 20, 20);
      if (estimatedDuration > const Duration(minutes: 30) && now.isBefore(leaveAlertTime)) {
        _scheduleSingleReminder(leaveAlertTime, "You should start now to reach by in-time (9pm)!");
      }
    }
    var firstAlarmTime = latestLeaveTime;
    if (now.isAfter(firstAlarmTime)) firstAlarmTime = now.add(Duration(minutes: _notificationFrequencyMinutes));

    _reminderTimer?.cancel();
    _reminderTimer = Timer.periodic(Duration(minutes: _notificationFrequencyMinutes), (timer) {
      if (DateTime.now().isAfter(inTime)) {
        timer.cancel();
      } else {
        _showAlert("Reminder: Please start towards hostel, in-time is 9pm!");
      }
    });
  }

  void _scheduleSingleReminder(DateTime when, String message) {
    final delay = when.difference(DateTime.now());
    if (!delay.isNegative) {
      Timer(delay, () => _showAlert(message));
    }
  }

  void _showAlert(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _reminderTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final distanceKm = (_distanceMeters / 1000).toStringAsFixed(2);
    final durationMinutes = _getEstimatedTime().inMinutes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Location/Hostel'),
        backgroundColor: Colors.purple[200],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              _currentPosition != null
                  ? "Current Location: ${_currentPosition!.latitude}, ${_currentPosition!.longitude}"
                  : "Getting location...",
              style: const TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Text("Distance to Hostel: $distanceKm km", style: const TextStyle(fontSize: 22)),
            Text("Estimated walking time: $durationMinutes minutes", style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Alarm frequency (min): "),
                DropdownButton<int>(
                  value: _notificationFrequencyMinutes,
                  items: [5, 10, 15, 30].map((v) => DropdownMenuItem(value: v, child: Text('$v'))).toList(),
                  onChanged: (val) {
                    setState(() {
                      _notificationFrequencyMinutes = val!;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _startReminders,
              child: const Text("Start Hostel Reminders"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.purple[300]),
            ),
          ],
        ),
      ),
    );
  }
}
