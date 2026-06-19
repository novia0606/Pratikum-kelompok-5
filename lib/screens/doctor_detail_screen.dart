import 'package:flutter/material.dart';
import 'booking_screen.dart';

class DoctorDetailScreen extends StatelessWidget {
  final Map<String, dynamic> doctor;

  const DoctorDetailScreen({
    super.key,
    required this.doctor,
  });

  @override
  Widget build(BuildContext context) {
    final List times = doctor['times'] ?? [];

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
              const SizedBox(height: 16),
              Center(
                child: Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF3FF),
                    borderRadius: BorderRadius.circular(38),
                  ),
                  child: Icon(
                    doctor['icon'],
                    color: const Color(0xFF4A90E2),
                    size: 70,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  doctor['name'],
                  style: const TextStyle(
                    color: Color(0xFF24324B),
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: Text(
                  doctor['specialist'],
                  style: const TextStyle(
                    color: Color(0xFF8A94A6),
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: InfoCard(
                      icon: Icons.star_rounded,
                      title: doctor['rating'],
                      subtitle: 'Rating',
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: InfoCard(
                      icon: Icons.work_rounded,
                      title: doctor['experience'],
                      subtitle: 'Pengalaman',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              InfoCard(
                icon: Icons.local_hospital_rounded,
                title: doctor['hospital'],
                subtitle: 'Tempat Praktik',
              ),
              const SizedBox(height: 28),
              const Text(
                'Jadwal Praktik',
                style: TextStyle(
                  color: Color(0xFF24324B),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctor['schedule'],
                      style: const TextStyle(
                        color: Color(0xFF24324B),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: times.map((time) {
                        return Chip(
                          label: Text('$time WIB'),
                          backgroundColor: const Color(0xFFEAF3FF),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Tentang Dokter',
                style: TextStyle(
                  color: Color(0xFF24324B),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${doctor['name']} adalah ${doctor['specialist']} yang berpraktik di ${doctor['hospital']}. Pasien dapat membuat appointment sesuai jadwal praktik yang tersedia.',
                style: const TextStyle(
                  color: Color(0xFF8A94A6),
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 35),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BookingScreen(doctor: doctor),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A90E2),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text(
                    'Buat Appointment',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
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

class InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const InfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF4A90E2)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF24324B),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF8A94A6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}