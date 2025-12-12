import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_services.dart'; // Import service API
import '../models/news_models.dart';   // Import model berita
import 'news_detail.dart';             // Import halaman detail
import 'login_screens.dart';            // Import halaman login

class HomeScreen extends StatelessWidget {
  final ApiService api = ApiService();

  HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Portal Berita", 
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.black)
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          // TOMBOL LOGOUT
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            onPressed: () async {
              // 1. Panggil fungsi logout dari service (hapus token)
              await api.logout();
              
              // 2. Kembali ke halaman Login & hapus riwayat navigasi sebelumnya
              if (context.mounted) {
                Navigator.pushReplacement(
                  context, 
                  MaterialPageRoute(builder: (_) => const LoginScreen())
                );
              }
            },
          )
        ],
      ),
      body: FutureBuilder<List<News>>(
        future: api.getNews(),
        builder: (context, snapshot) {
          // 1. Loading State
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          // 2. Error State / Data Kosong
          if (snapshot.hasError) {
             return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Belum ada berita"));
          }

          // 3. Success State (Tampilkan List)
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              News news = snapshot.data![index];
              return GestureDetector(
                onTap: () => Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (_) => NewsDetailScreen(news: news))
                ),
                child: Card(
                  margin: const EdgeInsets.only(bottom: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 5,
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      // Gambar Berita
                      Image.network(
                        news.imageUrl, 
                        height: 180, 
                        width: double.infinity, 
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 180, 
                            color: Colors.grey[300], 
                            child: const Center(child: Icon(Icons.broken_image))
                          );
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              news.title, 
                              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)
                            ),
                            const SizedBox(height: 8),
                            Text(
                              news.content, 
                              maxLines: 2, 
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.roboto(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}