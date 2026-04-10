import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/word_entry.dart';
import '../models/language.dart';
import 'dart:convert';

class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen>
    with TickerProviderStateMixin {
  List<WordEntry> _words = [];
  List<WordEntry> _filteredWords = [];
  bool _isLoading = true;
  String _selectedFilter = 'All Words';
  Set<String> _masteredWords = {};
  late AnimationController _fabController;
  late Animation<double> _fabAnimation;
  final AudioPlayer _audioPlayer = AudioPlayer();
  final TextEditingController _searchController = TextEditingController();

  final List<String> _filterOptions = [
    'All Words',
    'Mastered',
    'Need Practice',
  ];

  @override
  void initState() {
    super.initState();
    _loadWords();
    _loadMasteredWords();
    _initAnimations();
  }

  void _initAnimations() {
    _fabController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _fabAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fabController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _fabController.dispose();
    _audioPlayer.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadWords() async {
    try {
      final String response = await rootBundle.loadString('assets/data/words.json');
      final List<dynamic> data = json.decode(response);
      setState(() {
        _words = data.map((json) => WordEntry.fromJson(json)).toList();
        _filteredWords = _words;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMasteredWords() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final masteredList = prefs.getStringList('mastered_words_list') ?? [];
      setState(() {
        _masteredWords = Set.from(masteredList);
      });
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _toggleMastered(String wordId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final masteredList = prefs.getStringList('mastered_words_list') ?? [];
      
      if (_masteredWords.contains(wordId)) {
        masteredList.remove(wordId);
        _masteredWords.remove(wordId);
      } else {
        masteredList.add(wordId);
        _masteredWords.add(wordId);
      }
      
      await prefs.setStringList('mastered_words_list', masteredList);
      
      // Update mastered count
      await prefs.setInt('mastered_words', _masteredWords.length);
      
      setState(() {
        _applyFilter(_selectedFilter);
      });
      
      HapticFeedback.lightImpact();
    } catch (e) {
      // Handle error silently
    }
  }

  void _applyFilter(String filter) {
    setState(() {
      _selectedFilter = filter;
      
      switch (filter) {
        case 'Mastered':
          _filteredWords = _words.where((word) => _masteredWords.contains(word.id)).toList();
          break;
        case 'Need Practice':
          _filteredWords = _words.where((word) => !_masteredWords.contains(word.id)).toList();
          break;
        default:
          _filteredWords = _words;
      }
      
      // Apply search filter if exists
      if (_searchController.text.isNotEmpty) {
        _applySearch(_searchController.text);
      }
    });
  }

  void _applySearch(String query) {
    setState(() {
      if (query.isEmpty) {
        _applyFilter(_selectedFilter);
      } else {
        final searchLower = query.toLowerCase();
        _filteredWords = _filteredWords.where((word) =>
          word.orthography.toLowerCase().contains(searchLower) ||
          word.englishGloss.toLowerCase().contains(searchLower) ||
          word.culturalNote.toLowerCase().contains(searchLower)
        ).toList();
      }
    });
  }

  Future<void> _playAudio(String word) async {
    try {
      HapticFeedback.lightImpact();
      await _audioPlayer.play(AssetSource('audio/blaan/${word.toLowerCase()}.mp3'));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Audio not available for this word')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vocabulary Library'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: WordSearchDelegate(_words, _playAudio),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Filter chips
                Container(
                  padding: const EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _filterOptions.map((filter) {
                        final isSelected = _selectedFilter == filter;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(filter),
                            selected: isSelected,
                            onSelected: (selected) {
                              _applyFilter(filter);
                            },
                            backgroundColor: Colors.grey[200],
                            selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                            checkmarkColor: Theme.of(context).colorScheme.primary,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                
                // Search bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search words...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                _applySearch('');
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: _applySearch,
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Word count
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Text(
                        '${_filteredWords.length} words',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      const Spacer(),
                      if (_masteredWords.isNotEmpty)
                        Text(
                          '${_masteredWords.length} mastered',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.green,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Word list
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredWords.length,
                    itemBuilder: (context, index) {
                      final word = _filteredWords[index];
                      final isMastered = _masteredWords.contains(word.id);
                      
                      return WordCard(
                        word: word,
                        isMastered: isMastered,
                        onAudioPlay: () => _playAudio(word.orthography),
                        onMasterToggle: () => _toggleMastered(word.id),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class WordCard extends StatefulWidget {
  final WordEntry word;
  final bool isMastered;
  final VoidCallback onAudioPlay;
  final VoidCallback onMasterToggle;

  const WordCard({
    super.key,
    required this.word,
    required this.isMastered,
    required this.onAudioPlay,
    required this.onMasterToggle,
  });

  @override
  State<WordCard> createState() => _WordCardState();
}

class _WordCardState extends State<WordCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _controller.reverse();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Material(
              elevation: 2,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: widget.isMastered 
                        ? Colors.green.withOpacity(0.3)
                        : Colors.grey.withOpacity(0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.word.orthography,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.brown[800],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.word.englishGloss,
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            // Audio button
                            GestureDetector(
                              onTapDown: _onTapDown,
                              onTapUp: (details) {
                                _onTapUp(details);
                                widget.onAudioPlay();
                              },
                              onTapCancel: _onTapCancel,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.secondary.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.volume_up,
                                  color: Theme.of(context).colorScheme.secondary,
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Master toggle
                            GestureDetector(
                              onTapDown: _onTapDown,
                              onTapUp: (details) {
                                _onTapUp(details);
                                widget.onMasterToggle();
                              },
                              onTapCancel: _onTapCancel,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: widget.isMastered 
                                      ? Colors.green.withOpacity(0.1)
                                      : Colors.grey.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  widget.isMastered ? Icons.check : Icons.check_box_outline_blank,
                                  color: widget.isMastered ? Colors.green : Colors.grey,
                                  size: 20,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.word.culturalNote,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[700],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class WordSearchDelegate extends SearchDelegate<String> {
  final List<WordEntry> words;
  final Function(String) onAudioPlay;

  WordSearchDelegate(this.words, this.onAudioPlay);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, '');
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final results = words.where((word) =>
      word.orthography.toLowerCase().contains(query.toLowerCase()) ||
      word.englishGloss.toLowerCase().contains(query.toLowerCase()) ||
      word.culturalNote.toLowerCase().contains(query.toLowerCase())
    ).toList();

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final word = results[index];
        return ListTile(
          title: Text(word.orthography),
          subtitle: Text(word.englishGloss),
          trailing: IconButton(
            icon: const Icon(Icons.volume_up),
            onPressed: () => onAudioPlay(word.orthography),
          ),
          onTap: () {
            close(context, word.orthography);
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = words.where((word) =>
      word.orthography.toLowerCase().contains(query.toLowerCase()) ||
      word.englishGloss.toLowerCase().contains(query.toLowerCase()) ||
      word.culturalNote.toLowerCase().contains(query.toLowerCase())
    ).toList();

    return ListView.builder(
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final word = suggestions[index];
        return ListTile(
          title: Text(word.orthography),
          subtitle: Text(word.englishGloss),
          trailing: IconButton(
            icon: const Icon(Icons.volume_up),
            onPressed: () => onAudioPlay(word.orthography),
          ),
          onTap: () {
            query = word.orthography;
            showResults(context);
          },
        );
      },
    );
  }
}
