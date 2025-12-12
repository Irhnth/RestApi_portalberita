class User {
  final String name;
  User({required this.name});
  factory User.fromJson(Map<String, dynamic> json) => User(name: json['name']);
}

class Comment {
  final int id;
  final String body;
  final User user;
  Comment({required this.id, required this.body, required this.user});
  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'],
      body: json['body'],
      user: User.fromJson(json['user']),
    );
  }
}

class News {
  final int id;
  final String title;
  final String content;
  final String imageUrl;
  final List<Comment> comments;

  News({required this.id, required this.title, required this.content, required this.imageUrl, required this.comments});

  factory News.fromJson(Map<String, dynamic> json) {
    var list = json['comments'] as List? ?? [];
    List<Comment> commentList = list.map((i) => Comment.fromJson(i)).toList();
    return News(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      imageUrl: json['image_url'] ?? 'https://picsum.photos/400/200', // Default image
      comments: commentList,
    );
  }
}