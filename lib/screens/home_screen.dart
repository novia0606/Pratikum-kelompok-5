import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'doctor_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCategory = 'Semua';
  final searchController = TextEditingController();

  final List<Map<String, dynamic>> doctors = const [
    {
      'name': 'Dr. Andi Saputra',
      'specialist': 'Dokter Umum',
      'category': 'Umum',
      'hospital': 'RS Abdurrab',
      'experience': '5 Tahun',
      'rating': '4.8',
      'schedule': 'Senin - Jumat',
      'times': ['09.00', '10.00', '11.00', '14.00'],
      'icon': Icons.medical_services_rounded,
    },
    {
      'name': 'Dr. Sarah Putri',
      'specialist': 'Spesialis Anak',
      'category': 'Anak',
      'hospital': 'Klinik Sehat Bersama',
      'experience': '7 Tahun',
      'rating': '4.9',
      'schedule': 'Senin, Rabu, Jumat',
      'times': ['08.00', '09.00', '13.00', '15.00'],
      'icon': Icons.child_care_rounded,
    },
    {
      'name': 'Dr. Rizky Pratama',
      'specialist': 'Dokter Gigi',
      'category': 'Gigi',
      'hospital': 'Dental Care Pekanbaru',
      'experience': '4 Tahun',
      'rating': '4.7',
      'schedule': 'Selasa - Sabtu',
      'times': ['09.00', '10.00', '12.00', '16.00'],
      'icon': Icons.masks_rounded,
    },
    {
      'name': 'Dr. Melati Anggraini',
      'specialist': 'Spesialis Jantung',
      'category': 'Jantung',
      'hospital': 'RS Awal Bros',
      'experience': '8 Tahun',
      'rating': '4.9',
      'schedule': 'Selasa, Kamis',
      'times': ['10.00', '11.00', '14.00'],
      'icon': Icons.favorite_rounded,
    },
  ];

  List<Map<String, dynamic>> get filteredDoctors {
    final keyword = searchController.text.toLowerCase();

    return doctors.where((doctor) {
      final matchSearch =
          doctor['name'].toString().toLowerCase().contains(keyword) ||
          doctor['specialist'].toString().toLowerCase().contains(keyword) ||
          doctor['hospital'].toString().toLowerCase().contains(keyword);

      final matchCategory =
          selectedCategory == 'Semua' || doctor['category'] == selectedCategory;

      return matchSearch && matchCategory;
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Widget categoryButton(IconData icon, String title) {
    final selected = selectedCategory == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCategory = title;
        });
      },
      child: Container(
        width: 82,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF4A90E2) : Colors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: selected ? Colors.white : const Color(0xFF4A90E2),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: selected ? Colors.white : const Color(0xFF24324B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;
    final doctorsData = filteredDoctors;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FF),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
          child: StreamBuilder(
            stream: user == null ? null : FirestoreService().getUserData(user.uid),
            builder: (context, snapshot) {
              String name = 'User';

              if (snapshot.hasData && snapshot.data?.data() != null) {
                final data = snapshot.data!.data() as Map<String, dynamic>;
                name = data['name'] ?? 'User';
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo, $name 👋',
                    style: const TextStyle(
                      color: Color(0xFF8A94A6),
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Temukan dokter\nterbaik untukmu',
                    style: TextStyle(
                      color: Color(0xFF24324B),
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 22),

                  TextField(
                    controller: searchController,
                    onChanged: (value) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Cari dokter, spesialis, rumah sakit...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 18),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7BC6FF), Color(0xFF4A90E2)],
                      ),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: const Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Appointment Cepat',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Pilih dokter dan buat janji temu secara online.',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.calendar_month_rounded,
                          color: Colors.white,
                          size: 55,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        const Column(
                          children: [
                            Text(
                              '4',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF4A90E2),
                              ),
                            ),
                            Text('Dokter'),
                          ],
                        ),
                        Container(width: 1, height: 40, color: Colors.black12),
                        const Column(
                          children: [
                            Text(
                              '24/7',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                            Text('Layanan'),
                          ],
                        ),
                        Container(width: 1, height: 40, color: Colors.black12),
                        const Column(
                          children: [
                            Text(
                              '4.9',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                              ),
                            ),
                            Text('Rating'),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  const Text(
                    'Kategori',
                    style: TextStyle(
                      color: Color(0xFF24324B),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 16),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        categoryButton(Icons.apps_rounded, 'Semua'),
                        categoryButton(Icons.medical_services, 'Umum'),
                        categoryButton(Icons.child_care, 'Anak'),
                        categoryButton(Icons.masks, 'Gigi'),
                        categoryButton(Icons.favorite, 'Jantung'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Dokter Tersedia',
                        style: TextStyle(
                          color: Color(0xFF24324B),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${doctorsData.length} dokter',
                        style: const TextStyle(
                          color: Color(0xFF8A94A6),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  if (doctorsData.isEmpty)
                    const Center(child: Text('Dokter tidak ditemukan'))
                  else
                    ListView.builder(
                      itemCount: doctorsData.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        final doctor = doctorsData[index];

                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 62,
                                height: 62,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEAF3FF),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Icon(
                                  doctor['icon'],
                                  color: const Color(0xFF4A90E2),
                                  size: 32,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      doctor['name'],
                                      style: const TextStyle(
                                        color: Color(0xFF24324B),
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      doctor['specialist'],
                                      style: const TextStyle(
                                        color: Color(0xFF8A94A6),
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      doctor['schedule'],
                                      style: const TextStyle(
                                        color: Color(0xFF4A90E2),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          DoctorDetailScreen(doctor: doctor),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF4A90E2),
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Detail'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}