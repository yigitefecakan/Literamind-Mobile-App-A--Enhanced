import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/book_bloc.dart';
import '../bloc/book_state.dart';
import '../bloc/book_event.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  @override
  void initState() {
    super.initState();
    // Ekran açılır açılmaz güncel kütüphane verilerini SQL'den çekmesi için tetikliyoruz
    context.read<BookBloc>().add(LoadLibraryCalled());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(
        0xFF0A0E1A,
      ), // Ana gece mavisi arka plan rengin
      appBar: AppBar(title: const Text('Library Insights'), centerTitle: true),
      body: BlocBuilder<BookBloc, BookState>(
        builder: (context, state) {
          if (state is BookLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is BookLibrarySuccess) {
            final savedBooks = state.savedBooks;

            // İstatistik Verilerinin Hesaplanması
            final totalBooks = savedBooks.length;
            final readingCount = savedBooks
                .where((b) => b.readingStatus == 'Reading')
                .length;
            final completedCount = savedBooks
                .where((b) => b.readingStatus == 'Completed')
                .length;
            final toReadCount = savedBooks
                .where((b) => b.readingStatus == 'To Read')
                .length;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  // Toplam Kitap Kartı (Büyük Metrik)
                  _buildStatCard(
                    title: 'Total Books in Library',
                    value: totalBooks.toString(),
                    icon: Icons.auto_stories_rounded,
                    color: const Color(0xFF3F51B5),
                  ),
                  const SizedBox(height: 20),

                  const Text(
                    'Reading Progress Status',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Durumlara Göre Alt Metrik Kartları
                  Row(
                    children: [
                      Expanded(
                        child: _buildSubStatCard(
                          title: 'Reading',
                          value: readingCount.toString(),
                          icon: Icons.menu_book_rounded,
                          color: Colors.amber,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSubStatCard(
                          title: 'Completed',
                          value: completedCount.toString(),
                          icon: Icons.check_circle_outline_rounded,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildStatCard(
                    title: 'Plan to Read',
                    value: toReadCount.toString(),
                    icon: Icons.bookmark_border_rounded,
                    color: Colors.grey,
                  ),

                  const SizedBox(height: 32),
                  // Mühendislik Dokunuşu: Basit İlerleme Çubuğu (Progress Bar)
                  const Text(
                    'Completion Rate',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: totalBooks == 0 ? 0 : completedCount / totalBooks,
                      backgroundColor: const Color(0xFF121831),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.green,
                      ),
                      minHeight: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    totalBooks == 0
                        ? '%0 Completed'
                        : '%${((completedCount / totalBooks) * 100).toStringAsFixed(0)} Completed',
                    textAlign:
                        TextAlign.right, // <-- Hata buradaydı, düzeltildi!
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          } else if (state is BookFailure) {
            return Center(
              child: Text(
                state.errorMessage,
                style: const TextStyle(color: Colors.red),
              ),
            );
          }
          return const Center(
            child: Text(
              'No analytical data available.',
              style: TextStyle(color: Colors.grey),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF121831), // Kartların senin ana temandaki rengi
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          Icon(icon, size: 40, color: color),
        ],
      ),
    );
  }

  Widget _buildSubStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF121831),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
