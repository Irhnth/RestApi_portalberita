import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/news_models.dart'; // Pastikan pakai 's' jika nama file anda news_models.dart
import '../services/api_services.dart';

class NewsDetailScreen extends StatefulWidget {
  final News news;
  const NewsDetailScreen({super.key, required this.news});

  @override
  _NewsDetailScreenState createState() => _NewsDetailScreenState();
}

class _NewsDetailScreenState extends State<NewsDetailScreen> {
  final TextEditingController _commentController = TextEditingController();
  final ApiService _apiService = ApiService();
  bool _isPosting = false;
  
  // Variabel untuk menampung komentar agar bisa di-update
  late List<Comment> _comments;

  @override
  void initState() {
    super.initState();
    // 1. Saat halaman dibuka, isi komentar dari data yang dikirim dari Home
    _comments = widget.news.comments;
  }

  // Fungsi untuk mengambil data terbaru dari server
  Future<void> _refreshComments() async {
    try {
      News updatedNews = await _apiService.getNewsDetail(widget.news.id);
      setState(() {
        _comments = updatedNews.comments; // Update list komentar di layar
      });
    } catch (e) {
      print("Gagal refresh komentar: $e");
    }
  }

  void _submitComment() async {
    if (_commentController.text.isEmpty) return;
    setState(() => _isPosting = true);

    bool success = await _apiService.postComment(widget.news.id, _commentController.text);
    
    if (success) {
      _commentController.clear();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Komentar terkirim!")));
      
      // 2. JIKA SUKSES: Panggil fungsi refresh
      await _refreshComments(); 
      
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Gagal mengirim komentar. Login dulu?")));
    }
    
    setState(() => _isPosting = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator( // 3. Fitur Tarik ke Bawah (Pull to Refresh)
        onRefresh: _refreshComments,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 250.0,
              floating: false,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: Text("Berita Terkini", style: GoogleFonts.poppins(fontSize: 14)),
                background: Image.network(widget.news.imageUrl, fit: BoxFit.cover),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.news.title, style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Text(widget.news.content, style: GoogleFonts.roboto(fontSize: 16, height: 1.5, color: Colors.grey[800])),
                    const Divider(height: 40, thickness: 2),
                    
                    // Update tampilan jumlah komentar
                    Text("Komentar (${_comments.length})", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    
                    // 4. Ubah loop agar menggunakan variabel _comments (bukan widget.news.comments)
                    if (_comments.isEmpty)
                      const Text("Belum ada komentar. Jadilah yang pertama!", style: TextStyle(fontStyle: FontStyle.italic)),

                    ..._comments.map((comment) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(comment.user.name, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13)),
                          const SizedBox(height: 4),
                          Text(comment.body, style: GoogleFonts.roboto(fontSize: 14)),
                        ],
                      ),
                    )),

                    const SizedBox(height: 20),
                    // Input Komentar
                    Text("Tulis Komentar:", style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _commentController,
                      decoration: InputDecoration(
                        hintText: "Apa pendapatmu?",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.white,
                        suffixIcon: _isPosting 
                          ? const Padding(padding: EdgeInsets.all(10), child: CircularProgressIndicator(strokeWidth: 2))
                          : IconButton(icon: const Icon(Icons.send, color: Colors.blue), onPressed: _submitComment),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}