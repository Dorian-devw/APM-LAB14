import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/db_helper.dart';

class MovieFormScreen extends StatefulWidget {
  final Movie? movie;

  const MovieFormScreen({Key? key, this.movie}) : super(key: key);

  @override
  State<MovieFormScreen> createState() => _MovieFormScreenState();
}

class _MovieFormScreenState extends State<MovieFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  late String _director;
  late int _year;
  late double _rating;
  late String _review;
  late bool _watched;
  late String _posterUrl;

  @override
  void initState() {
    super.initState();
    _title = widget.movie?.title ?? '';
    _director = widget.movie?.director ?? '';
    _year = widget.movie?.year ?? DateTime.now().year;
    _rating = widget.movie?.rating ?? 3.0;
    _review = widget.movie?.review ?? '';
    _watched = widget.movie?.watched ?? false;
    _posterUrl = widget.movie?.posterUrl ?? '';
  }

  Future<void> _saveMovie() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final movie = Movie(
      id: widget.movie?.id,
      title: _title,
      director: _director,
      year: _year,
      rating: _rating,
      review: _review,
      watched: _watched,
      posterUrl: _posterUrl,
    );

    if (widget.movie == null) {
      await DatabaseHelper.instance.createMovie(movie);
    } else {
      await DatabaseHelper.instance.updateMovie(movie);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.movie == null
                ? 'Película añadida correctamente'
                : 'Película actualizada correctamente',
          ),
          backgroundColor: const Color(0xFF10B981),
        ),
      );
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.movie != null;

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          isEditing ? 'Editar Película' : 'Nueva Película',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icono descriptivo o vista previa del poster
                Center(
                  child: Container(
                    width: 120,
                    height: 160,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E2E),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.amber.withOpacity(0.3), width: 1),
                      image: _posterUrl.isNotEmpty && _posterUrl.startsWith('http')
                          ? DecorationImage(
                              image: NetworkImage(_posterUrl),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: _posterUrl.isEmpty || !_posterUrl.startsWith('http')
                        ? const Icon(
                            Icons.movie_creation_outlined,
                            size: 48,
                            color: Colors.amber,
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 24),

                // --- TITULO ---
                _buildLabel('Título de la Película'),
                TextFormField(
                  initialValue: _title,
                  style: const TextStyle(color: Colors.white),
                  decoration: _buildInputDecoration('Ej. Inception'),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Ingresa el título' : null,
                  onSaved: (value) => _title = value!.trim(),
                ),
                const SizedBox(height: 16),

                // --- DIRECTOR ---
                _buildLabel('Director'),
                TextFormField(
                  initialValue: _director,
                  style: const TextStyle(color: Colors.white),
                  decoration: _buildInputDecoration('Ej. Christopher Nolan'),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Ingresa el director' : null,
                  onSaved: (value) => _director = value!.trim(),
                ),
                const SizedBox(height: 16),

                // --- AÑO Y URL DE POSTER ---
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Año'),
                          TextFormField(
                            initialValue: _year.toString(),
                            style: const TextStyle(color: Colors.white),
                            keyboardType: TextInputType.number,
                            decoration: _buildInputDecoration('Ej. 2010'),
                            validator: (value) {
                              if (value == null || value.isEmpty) return 'Requerido';
                              final intValue = int.tryParse(value);
                              if (intValue == null || intValue < 1888 || intValue > DateTime.now().year + 5) {
                                return 'Año inválido';
                              }
                              return null;
                            },
                            onSaved: (value) => _year = int.parse(value!),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('URL de Póster'),
                          TextFormField(
                            initialValue: _posterUrl,
                            style: const TextStyle(color: Colors.white),
                            decoration: _buildInputDecoration('https://...'),
                            onChanged: (value) {
                              setState(() {
                                _posterUrl = value.trim();
                              });
                            },
                            onSaved: (value) => _posterUrl = value?.trim() ?? '',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // --- CALIFICACION (Estrellas) ---
                _buildLabel('Calificación'),
                Row(
                  children: List.generate(5, (index) {
                    final starValue = index + 1.0;
                    return IconButton(
                      icon: Icon(
                        _rating >= starValue
                            ? Icons.star_rounded
                            : (_rating >= starValue - 0.5 ? Icons.star_half_rounded : Icons.star_outline_rounded),
                        color: Colors.amber,
                        size: 36,
                      ),
                      onPressed: () {
                        setState(() {
                          _rating = starValue;
                        });
                      },
                    );
                  }),
                ),
                const SizedBox(height: 16),

                // --- RESEÑA / OPINION ---
                _buildLabel('Crítica / Opinión Personal'),
                TextFormField(
                  initialValue: _review,
                  style: const TextStyle(color: Colors.white),
                  maxLines: 3,
                  decoration: _buildInputDecoration('¿Qué te pareció la película?'),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Ingresa una breve crítica' : null,
                  onSaved: (value) => _review = value!.trim(),
                ),
                const SizedBox(height: 16),

                // --- VISTO (SWITCH) ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '¿Ya has visto esta película?',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Switch(
                      value: _watched,
                      activeColor: Colors.amber,
                      activeTrackColor: Colors.amber.withOpacity(0.4),
                      inactiveThumbColor: Colors.grey,
                      inactiveTrackColor: Colors.white10,
                      onChanged: (value) {
                        setState(() {
                          _watched = value;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 36),

                // --- BOTON GUARDAR ---
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: _saveMovie,
                    child: Text(
                      isEditing ? 'Guardar Cambios' : 'Agregar a la Watchlist',
                      style: const TextStyle(
                        color: Color(0xFF0F0F1A),
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white70,
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white30),
      filled: true,
      fillColor: const Color(0xFF1E1E2E),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.amber, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}
