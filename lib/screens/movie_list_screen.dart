import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/db_helper.dart';
import 'movie_form_screen.dart';

class MovieListScreen extends StatefulWidget {
  const MovieListScreen({Key? key}) : super(key: key);

  @override
  State<MovieListScreen> createState() => _MovieListScreenState();
}

class _MovieListScreenState extends State<MovieListScreen> {
  List<Movie> _movies = [];
  List<Movie> _filteredMovies = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'Todas'; // 'Todas', 'Por Ver', 'Vistas'

  @override
  void initState() {
    super.initState();
    _refreshMovies();
    _searchController.addListener(_applyFilters);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Carga las películas desde SQLite
  Future<void> _refreshMovies() async {
    setState(() => _isLoading = true);
    final data = await DatabaseHelper.instance.readAllMovies();
    setState(() {
      _movies = data;
      _isLoading = false;
    });
    _applyFilters();
  }

  // Filtra películas por búsqueda y estado (Todas/Por ver/Vistas)
  void _applyFilters() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredMovies = _movies.where((movie) {
        // Filtrado por buscador
        final matchesQuery = movie.title.toLowerCase().contains(query) ||
            movie.director.toLowerCase().contains(query) ||
            movie.review.toLowerCase().contains(query);

        // Filtrado por botón de categoría
        bool matchesStatus = true;
        if (_selectedFilter == 'Por Ver') {
          matchesStatus = !movie.watched;
        } else if (_selectedFilter == 'Vistas') {
          matchesStatus = movie.watched;
        }

        return matchesQuery && matchesStatus;
      }).toList();
    });
  }

  // Cambiar estado visto/no visto rápidamente
  Future<void> _toggleWatched(Movie movie) async {
    final updatedMovie = movie.copyWith(watched: !movie.watched);
    await DatabaseHelper.instance.updateMovie(updatedMovie);
    _refreshMovies();
  }

  // Eliminar película
  Future<void> _deleteMovie(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        title: const Text('¿Eliminar película?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Esta película será removida permanentemente de tu watchlist.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await DatabaseHelper.instance.deleteMovie(id);
      _refreshMovies();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Película eliminada correctamente'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Métricas para el Dashboard
    final int totalCount = _movies.length;
    final int watchedCount = _movies.where((m) => m.watched).length;
    final int toWatchCount = totalCount - watchedCount;

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.movie_filter_rounded, color: Colors.amber, size: 28),
            SizedBox(width: 8),
            Text(
              'CineKeep',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 24,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white70),
            onPressed: _refreshMovies,
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- DASHBOARD DE ESTADISTICAS ---
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: [
                        _buildStatCard(
                          title: 'Total Películas',
                          value: '$totalCount',
                          icon: Icons.video_library_rounded,
                          color: const Color(0xFF3F51B5),
                        ),
                        const SizedBox(width: 12),
                        _buildStatCard(
                          title: 'Por Ver',
                          value: '$toWatchCount',
                          icon: Icons.hourglass_empty_rounded,
                          color: Colors.amber,
                        ),
                        const SizedBox(width: 12),
                        _buildStatCard(
                          title: 'Vistas',
                          value: '$watchedCount',
                          icon: Icons.check_circle_outline_rounded,
                          color: const Color(0xFF10B981),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // --- BUSCADOR ---
                  TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Buscar por título, director o opinión...',
                      hintStyle: const TextStyle(color: Colors.white38),
                      prefixIcon: const Icon(Icons.search, color: Colors.white38),
                      filled: true,
                      fillColor: const Color(0xFF1E1E2E),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // --- FILTROS RÁPIDOS (Pestañas) ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: ['Todas', 'Por Ver', 'Vistas'].map((filter) {
                      final isSelected = _selectedFilter == filter;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          child: ChoiceChip(
                            label: Text(
                              filter,
                              style: TextStyle(
                                color: isSelected ? Colors.black : Colors.white70,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            selected: isSelected,
                            selectedColor: Colors.amber,
                            backgroundColor: const Color(0xFF1E1E2E),
                            onSelected: (value) {
                              if (value) {
                                setState(() {
                                  _selectedFilter = filter;
                                });
                                _applyFilters();
                              }
                            },
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // --- LISTADO ---
                  Text(
                    'Mi Watchlist ($_selectedFilter)',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: _filteredMovies.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.movie_creation_outlined, color: Colors.white24, size: 64),
                                SizedBox(height: 12),
                                Text(
                                  'No hay películas registradas',
                                  style: TextStyle(color: Colors.white38),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: _filteredMovies.length,
                            physics: const BouncingScrollPhysics(),
                            itemBuilder: (context, index) {
                              final movie = _filteredMovies[index];
                              return _buildMovieCard(movie);
                            },
                          ),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.amber,
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const MovieFormScreen()),
          );
          if (result == true) _refreshMovies();
        },
        icon: const Icon(Icons.add, color: Color(0xFF0F0F1A)),
        label: const Text(
          'Nueva Película',
          style: TextStyle(color: Color(0xFF0F0F1A), fontWeight: FontWeight.bold),
        ),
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
      width: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.15),
            radius: 18,
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMovieCard(Movie movie) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: movie.watched ? const Color(0xFF10B981).withOpacity(0.2) : Colors.white10,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Poster o Imagen de la película
            Container(
              width: 80,
              height: 110,
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(12),
                image: movie.posterUrl.isNotEmpty && movie.posterUrl.startsWith('http')
                    ? DecorationImage(
                        image: NetworkImage(movie.posterUrl),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: movie.posterUrl.isEmpty || !movie.posterUrl.startsWith('http')
                  ? const Icon(Icons.movie_outlined, color: Colors.white30, size: 36)
                  : null,
            ),
            const SizedBox(width: 16),

            // Información
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Dir. ${movie.director} (${movie.year})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.amber, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    movie.review,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white54, fontSize: 13, fontStyle: FontStyle.italic),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Estrellas de rating
                      Row(
                        children: List.generate(5, (index) {
                          return Icon(
                            index < movie.rating.floor()
                                ? Icons.star_rounded
                                : (index < movie.rating ? Icons.star_half_rounded : Icons.star_outline_rounded),
                            color: Colors.amber,
                            size: 16,
                          );
                        }),
                      ),

                      // Toggle visto
                      InkWell(
                        onTap: () => _toggleWatched(movie),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: movie.watched
                                ? const Color(0xFF10B981).withOpacity(0.15)
                                : Colors.white10,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: movie.watched ? const Color(0xFF10B981) : Colors.transparent,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                movie.watched
                                    ? Icons.check_circle_outline_rounded
                                    : Icons.hourglass_empty_rounded,
                                color: movie.watched ? const Color(0xFF10B981) : Colors.white54,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                movie.watched ? 'Vista' : 'Por Ver',
                                style: TextStyle(
                                  color: movie.watched ? const Color(0xFF10B981) : Colors.white70,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Opciones de película (Editar/Eliminar)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: Colors.white60),
              color: const Color(0xFF1E1E2E),
              onSelected: (value) async {
                if (value == 'edit') {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MovieFormScreen(movie: movie),
                    ),
                  );
                  if (result == true) _refreshMovies();
                } else if (value == 'delete') {
                  _deleteMovie(movie.id!);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, color: Colors.amber, size: 20),
                      SizedBox(width: 8),
                      Text('Editar', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.redAccent, size: 20),
                      SizedBox(width: 8),
                      Text('Eliminar', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
