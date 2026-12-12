import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import '../core/api_service.dart';
import '../models/movie.dart';
import '../widgets/movie_card.dart';
import 'todo_screen.dart';
import 'movie_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService apiService = ApiService();
  List<Movie> movies = [];
  bool isLoading = true;

  int _currentPage = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  final ScrollController _scrollController = ScrollController();
  File? _profileImage;
  Set<int> _favoriteIds = {};
  bool _showFavorites = false;

  @override
  void initState() {
    super.initState();
    fetchMovies();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoadingMore && _hasMore) {
        _loadMoreMovies();
      }
    }
  }

  Future<void> fetchMovies() async {
    setState(() {
      isLoading = true;
      _currentPage = 1;
      _hasMore = true;
      movies = [];
    });
    try {
      final data = await apiService.getPopularMovies(page: 1);
      setState(() {
        movies = data;
        isLoading = false;
        if (data.length < 20) _hasMore = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.redAccent),
      );
    }
  }

  Future<void> _loadMoreMovies() async {
    setState(() => _isLoadingMore = true);
    try {
      final nextPage = _currentPage + 1;
      final moreData = await apiService.getPopularMovies(page: nextPage);

      setState(() {
        if (moreData.isEmpty) {
          _hasMore = false;
        } else {
          movies.addAll(moreData);
          _currentPage = nextPage;
        }
        _isLoadingMore = false;
      });
    } catch (e) {
      setState(() => _isLoadingMore = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.redAccent),
      );
    }
  }

  void _toggleFavorite(Movie movie) {
    setState(() {
      if (_favoriteIds.contains(movie.id)) {
        _favoriteIds.remove(movie.id);
      } else {
        _favoriteIds.add(movie.id);
      }
    });
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _profileImage = File(pickedFile.path));
    }
  }

  void _showProfileOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF100D1D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.visibility, color: Color(0xFF9D4EDD)),
              title: const Text('Voir la photo', style: TextStyle(color: Colors.white, fontSize: 16)),
              onTap: () { Navigator.pop(context); _showFullImage(context); },
            ),
            ListTile(
              leading: const Icon(Icons.edit, color: Color(0xFFFF3CAC)),
              title: const Text('Éditer la photo', style: TextStyle(color: Colors.white, fontSize: 16)),
              onTap: () { Navigator.pop(context); _pickImage(); },
            ),
            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  void _showFullImage(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _profileImage != null
                  ? Image.file(_profileImage!, fit: BoxFit.cover)
                  : Container(width: 300, height: 300, color: const Color(0xFF171326), child: const Icon(Icons.person, size: 150, color: Colors.white38)),
            ),
            Positioned(
              top: 8, right: 8,
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.pop(context)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayedMovies = _showFavorites
        ? movies.where((m) => _favoriteIds.contains(m.id)).toList()
        : movies;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _showFavorites ? 'Mes Favoris ❤️' : 'Kawtar_TV',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF090713),
        elevation: 0,
      ),

      drawer: Drawer(
        backgroundColor: const Color(0xFF100D1D),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF171326)),
              accountName: const Text('Utilisateur Kawtar', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              accountEmail: const Text('user@kawtar.tv', style: TextStyle(color: Colors.white60)),
              currentAccountPicture: GestureDetector(
                onTap: () => _showProfileOptions(context),
                child: CircleAvatar(
                  backgroundColor: const Color(0xFF9D4EDD),
                  backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
                  child: _profileImage == null ? const Icon(Icons.person, size: 40, color: Colors.white) : null,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home, color: Color(0xFF9D4EDD)),
              title: const Text('Accueil', style: TextStyle(color: Colors.white)),
              selected: !_showFavorites,
              selectedTileColor: Colors.white10,
              onTap: () { setState(() => _showFavorites = false); Navigator.pop(context); },
            ),
            ListTile(
              leading: const Icon(Icons.favorite, color: Color(0xFF9D4EDD)),
              title: const Text('Mes Favoris', style: TextStyle(color: Colors.white)),
              selected: _showFavorites,
              selectedTileColor: Colors.white10,
              onTap: () { setState(() => _showFavorites = true); Navigator.pop(context); },
            ),
            ListTile(
              leading: const Icon(Icons.checklist, color: Color(0xFF9D4EDD)),
              title: const Text('Mes Tâches', style: TextStyle(color: Colors.white)),
              onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const TodoScreen())); },
            ),
            const Divider(color: Colors.white24),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text('Déconnexion', style: TextStyle(color: Colors.redAccent)),
              onTap: () { Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false); },
            ),
          ],
        ),
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF9D4EDD)))
          : displayedMovies.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.favorite_border, size: 60, color: Colors.white30),
            const SizedBox(height: 16),
            Text(_showFavorites ? 'tu n a pas encore de films favoris' : 'il n y a pas un film', style: const TextStyle(color: Colors.white54, fontSize: 16)),
          ],
        ),
      )
          : LayoutBuilder(
        builder: (context, constraints) {
          final crossAxisCount = (constraints.maxWidth / 180).floor().clamp(2, 8);

          return GridView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(12),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.65,
            ),
            itemCount: displayedMovies.length + (_hasMore && !_showFavorites ? 1 : 0),
            itemBuilder: (context, index) {
              if (index >= displayedMovies.length) {
                return const Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Center(child: CircularProgressIndicator(color: Color(0xFF9D4EDD))),
                );
              }

              final movie = displayedMovies[index];
              return MovieCard(
                movie: movie,
                isFavorite: _favoriteIds.contains(movie.id),
                onToggleFavorite: () => _toggleFavorite(movie),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => MovieDetailsScreen(movie: movie)),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}