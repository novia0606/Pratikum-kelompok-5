import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class BookingScreen extends StatefulWidget {
  final Map<String, dynamic> doctor;

  const BookingScreen({
    super.key,
    required this.doctor,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final AuthService authService = AuthService();
  final FirestoreService firestoreService = FirestoreService();

  String selectedDate = 'Senin, 24 Juni 2026';
  String? selectedTime;
  bool isLoading = false;

  final List<String> dates = [
    'Senin, 24 Juni 2026',
    'Selasa, 25 Juni 2026',
    'Rabu, 26 Juni 2026',
    'Kamis, 27 Juni 2026',
  ];

  @override
  void initState() {
    super.initState();
    final List times = widget.doctor['times'] ?? [];
    if (times.isNotEmpty) {
      selectedTime = times.first.toString();
    }
  }

  Future<void> saveAppointment() async {
    final user = authService.currentUser;

    if (user == null || selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data appointment belum lengkap')),
      );
      return;
    }

    try {
      setState(() => isLoading = true);

      await firestoreService.createAppointment(
        userId: user.uid,
        doctorName: widget.doctor['name'],
        specialist: widget.doctor['specialist'],
        hospital: widget.doctor['hospital'],
        date: selectedDate,
        time: selectedTime!,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Appointment berhasil dibuat')),
      );

      Navigator.pop(context);
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }

    if (mounted) setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final List times = widget.doctor['times'] ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FF),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
              ),
              const SizedBox(height: 20),
              const Text(
                'Booking Appointment',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF24324B),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Icon(
                      widget.doctor['icon'],
                      color: const Color(0xFF4A90E2),
                      size: 42,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.doctor['name'],
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF24324B),
                            ),
                          ),
                          Text(
                            widget.doctor['specialist'],
                            style: const TextStyle(color: Color(0xFF8A94A6)),
                          ),
                          Text(
                            widget.doctor['schedule'],
                            style: const TextStyle(color: Color(0xFF4A90E2)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                'Pilih Tanggal',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              Column(
                children: dates.map((date) {
                  final isSelected = selectedDate == date;

                  return GestureDetector(
                    onTap: () => setState(() => selectedDate = date),
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF4A90E2)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        date,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF24324B),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              const Text(
                'Pilih Jam Praktik',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: times.map((time) {
                  final timeText = time.toString();
                  final isSelected = selectedTime == timeText;

                  return GestureDetector(
                    onTap: () => setState(() => selectedTime = timeText),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF4A90E2)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '$timeText WIB',
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF24324B),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: isLoading ? null : saveAppointment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A90E2),
                    foregroundColor: Colors.white,
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Konfirmasi Appointment',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}