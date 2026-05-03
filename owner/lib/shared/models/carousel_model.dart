class CarouselModel {
  final String id;
  final String imageUrl;
  final String? title;
  final String? link;

  CarouselModel({
    required this.id,
    required this.imageUrl,
    this.title,
    this.link,
  });

  factory CarouselModel.fromJson(Map<String, dynamic> json, String docId) {
    return CarouselModel(
      id: docId,
      imageUrl: json['imageUrl'] ?? '',
      title: json['title'],
      link: json['link'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'imageUrl': imageUrl,
      'title': title,
      'link': link,
    };
  }
}
