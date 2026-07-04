class Movie {
  final int? id;
  final String title;
  final String director;
  final int year;
  final double rating;
  final String review;
  final bool watched;
  final String posterUrl;

  Movie({
    this.id,
    required this.title,
    required this.director,
    required this.year,
    required this.rating,
    required this.review,
    required this.watched,
    required this.posterUrl,
  });

  // Convierte un objeto Movie a un Map para insertarlo en la base de datos SQLite
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'director': director,
      'year': year,
      'rating': rating,
      'review': review,
      'watched': watched ? 1 : 0, // SQLite no tiene tipo boolean, se almacena como INTEGER (1 o 0)
      'posterUrl': posterUrl,
    };
  }

  // Crea un objeto Movie a partir de un Map obtenido de SQLite
  factory Movie.fromMap(Map<String, dynamic> map) {
    return Movie(
      id: map['id'] as int?,
      title: map['title'] as String? ?? '',
      director: map['director'] as String? ?? '',
      year: map['year'] as int? ?? 0,
      rating: (map['rating'] as num? ?? 0.0).toDouble(),
      review: map['review'] as String? ?? '',
      watched: (map['watched'] as int? ?? 0) == 1,
      posterUrl: map['posterUrl'] as String? ?? '',
    );
  }

  // Copia el objeto Movie con algunas propiedades modificadas
  Movie copyWith({
    int? id,
    String? title,
    String? director,
    int? year,
    double? rating,
    String? review,
    bool? watched,
    String? posterUrl,
  }) {
    return Movie(
      id: id ?? this.id,
      title: title ?? this.title,
      director: director ?? this.director,
      year: year ?? this.year,
      rating: rating ?? this.rating,
      review: review ?? this.review,
      watched: watched ?? this.watched,
      posterUrl: posterUrl ?? this.posterUrl,
    );
  }
}
