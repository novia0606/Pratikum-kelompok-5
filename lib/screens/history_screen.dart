import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class HistoryScreen extends StatelessWidget {
  final bool showBackButton;

  const HistoryScreen({
    super.key,
    this.showBackButton = false,
  });

  Color getStatusColor(String status) {
    if (status == 'Selesai') return Colors.green;
    if (status == 'Dibatalkan') return Colors.red;
    return const Color(0xFFC98500);
  }

  int countStatus(List<QueryDocumentSnapshot> docs, String status) {
    return docs.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return data['status'] == status;
    }).length;
  }

  void showAppointmentDetail({
    required BuildContext context,
    required Map<String, dynamic> data,
  }) {
    final status = data['status'] ?? 'Menunggu';
    final statusColor = getStatusColor(status);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Detail Appointment'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              detailRow(
                Icons.medical_services_rounded,
                'Dokter',
                data['doctorName'] ?? '-',
              ),
              detailRow(
                Icons.badge_outlined,
                'Spesialis',
                data['specialist'] ?? '-',
              ),
              detailRow(
                Icons.local_hospital_rounded,
                'Tempat',
                data['hospital'] ?? '-',
              ),
              detailRow(
                Icons.calendar_month_rounded,
                'Tanggal',
                data['date'] ?? '-',
              ),
              detailRow(
                Icons.access_time_rounded,
                'Jam',
                '${data['time'] ?? '-'} WIB',
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Status: $status',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  Widget detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF4A90E2), size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF8A94A6),
                    fontSize: 12,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    color: Color(0xFF24324B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> cancelAppointment({
    required BuildContext context,
    required String appointmentId,
  }) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Batalkan Appointment?'),
          content: const Text(
            'Apakah kamu yakin ingin membatalkan appointment ini?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Tidak'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Batalkan'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await FirestoreService().cancelAppointment(appointmentId);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Appointment berhasil dibatalkan')),
      );
    }
  }

  Widget statCard(String title, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFF8A94A6),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final firestoreService = FirestoreService();
    final user = authService.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (showBackButton)
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Color(0xFF24324B),
                      ),
                    ),
                  if (showBackButton) const SizedBox(width: 6),
                  const Expanded(
                    child: Text(
                      'Riwayat Appointment',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF24324B),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Klik kartu appointment untuk melihat detail.',
                style: TextStyle(
                  color: Color(0xFF8A94A6),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 20),

              if (user == null)
                const Expanded(
                  child: Center(child: Text('User belum login')),
                )
              else
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: firestoreService.getUserAppointments(user.uid),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      }

                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final appointments = snapshot.data!.docs;
                      final total = appointments.length;
                      final selesai = countStatus(appointments, 'Selesai');
                      final batal = countStatus(appointments, 'Dibatalkan');

                      if (appointments.isEmpty) {
                        return Column(
                          children: [
                            Row(
                              children: [
                                statCard(
                                  'Total',
                                  '0',
                                  const Color(0xFF4A90E2),
                                  Icons.list_alt_rounded,
                                ),
                                const SizedBox(width: 10),
                                statCard(
                                  'Selesai',
                                  '0',
                                  Colors.green,
                                  Icons.check_circle,
                                ),
                                const SizedBox(width: 10),
                                statCard(
                                  'Batal',
                                  '0',
                                  Colors.red,
                                  Icons.cancel,
                                ),
                              ],
                            ),
                            const Expanded(
                              child: Center(
                                child: Text(
                                  'Belum ada appointment',
                                  style: TextStyle(
                                    color: Color(0xFF8A94A6),
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      }

                      return Column(
                        children: [
                          Row(
                            children: [
                              statCard(
                                'Total',
                                total.toString(),
                                const Color(0xFF4A90E2),
                                Icons.list_alt_rounded,
                              ),
                              const SizedBox(width: 10),
                              statCard(
                                'Selesai',
                                selesai.toString(),
                                Colors.green,
                                Icons.check_circle,
                              ),
                              const SizedBox(width: 10),
                              statCard(
                                'Batal',
                                batal.toString(),
                                Colors.red,
                                Icons.cancel,
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Expanded(
                            child: ListView.builder(
                              itemCount: appointments.length,
                              itemBuilder: (context, index) {
                                final doc = appointments[index];
                                final data = doc.data() as Map<String, dynamic>;

                                final status = data['status'] ?? 'Menunggu';
                                final statusColor = getStatusColor(status);

                                return GestureDetector(
                                  onTap: () {
                                    showAppointmentDetail(
                                      context: context,
                                      data: data,
                                    );
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 16),
                                    padding: const EdgeInsets.all(18),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              width: 52,
                                              height: 52,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFEAF3FF),
                                                borderRadius:
                                                    BorderRadius.circular(18),
                                              ),
                                              child: const Icon(
                                                Icons.medical_services_rounded,
                                                color: Color(0xFF4A90E2),
                                              ),
                                            ),
                                            const SizedBox(width: 14),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    data['doctorName'] ?? '-',
                                                    style: const TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Color(0xFF24324B),
                                                    ),
                                                  ),
                                                  Text(
                                                    data['specialist'] ?? '-',
                                                    style: const TextStyle(
                                                      color: Color(0xFF8A94A6),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const Icon(
                                              Icons.arrow_forward_ios_rounded,
                                              size: 18,
                                              color: Color(0xFF8A94A6),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.local_hospital_rounded,
                                              size: 20,
                                              color: Color(0xFF4A90E2),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child:
                                                  Text(data['hospital'] ?? '-'),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.calendar_month_rounded,
                                              size: 20,
                                              color: Color(0xFF4A90E2),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(data['date'] ?? '-'),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.access_time_rounded,
                                              size: 20,
                                              color: Color(0xFF4A90E2),
                                            ),
                                            const SizedBox(width: 8),
                                            Text('${data['time'] ?? '-'} WIB'),
                                          ],
                                        ),
                                        const SizedBox(height: 14),
                                        Row(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 14,
                                                vertical: 8,
                                              ),
                                              decoration: BoxDecoration(
                                                color:
                                                    statusColor.withOpacity(0.12),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                status,
                                                style: TextStyle(
                                                  color: statusColor,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            const Spacer(),
                                            if (status == 'Menunggu')
                                              TextButton.icon(
                                                onPressed: () {
                                                  cancelAppointment(
                                                    context: context,
                                                    appointmentId: doc.id,
                                                  );
                                                },
                                                icon: const Icon(
                                                  Icons.cancel_outlined,
                                                  color: Colors.red,
                                                ),
                                                label: const Text(
                                                  'Batalkan',
                                                  style: TextStyle(
                                                    color: Colors.red,
                                                  ),
                                                ),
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
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}