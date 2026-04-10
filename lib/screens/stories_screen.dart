import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/word_entry.dart';
import '../models/language.dart';
import 'dart:convert';

class StoriesScreen extends StatefulWidget {
  const StoriesScreen({super.key});

  @override
  State<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends State<StoriesScreen>
    with TickerProviderStateMixin {
  List<CulturalStory> _stories = [];
  bool _isLoading = true;
  late AnimationController _fabController;
  late AnimationController _cardController;
  late Animation<double> _fabAnimation;
  late Animation<Offset> _cardAnimation;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _loadStories();
    _initAnimations();
  }

  void _initAnimations() {
    _fabController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _cardController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fabAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fabController, curve: Curves.elasticOut),
    );

    _cardAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _cardController, curve: Curves.easeOutCubic),
    );

    _cardController.forward();
  }

  @override
  void dispose() {
    _fabController.dispose();
    _cardController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadStories() async {
    // Simulate loading stories - in real app, this would come from Supabase
    await Future.delayed(const Duration(seconds: 1));
    
    setState(() {
      _stories = [
        CulturalStory(
          id: '1',
          title: 'The Harvest Festival',
          language: 'Blaan',
          excerpt: 'Learn about the traditional Fyeo festival where communities gather to celebrate the rice harvest with songs, dances, and shared meals.',
          content: '''The Fyeo festival is one of the most important celebrations in Blaan culture. Held annually after the rice harvest, it marks the end of the agricultural year and the beginning of a period of rest and community bonding.

During Fyeo, families from different barangays gather in the community center. The elders lead traditional songs that have been passed down through generations, while the young people perform dances that tell stories of their ancestors' connection to the land.

The festival is marked by the sharing of food, particularly the newly harvested rice cooked in traditional clay pots. The community believes that sharing the first harvest brings blessings for the next planting season.

Key vocabulary from this story:
- Fyeo: Harvest festival
- Madig: Rice field
- Slef: Community gathering
- Fano: Traditional song''',
          imageAsset: 'assets/images/harvest_festival.jpg',
          vocabularyWords: ['Fyeo', 'Madig', 'Slef', 'Fano'],
          audioAsset: 'audio/stories/fyeo_festival.mp3',
        ),
        CulturalStory(
          id: '2',
          title: 'Weaving Traditions',
          language: 'Higaonon',
          excerpt: 'Discover the ancient art of Higaonon weaving, where each pattern tells a story of nature, spirituality, and cultural identity.',
          content: '''Higaonon weaving is more than just a craft; it's a living tradition that connects the weaver to their ancestors and the natural world. Each pattern, color, and design has deep meaning rooted in the tribe's relationship with the forest and rivers.

The process begins with the gathering of natural materials. Young women learn to identify the right plants for different colors - some for deep blues, others for vibrant reds. The preparation of these fibers is a ritual in itself, often accompanied by prayers to the spirits of the forest.

Traditional motifs include the "kalasag" (shield) pattern representing protection, the "bulol" (rice grain) symbolizing abundance, and the "bakal" (river) design that represents the flow of life.

Through the act of weaving, Higaonon women preserve not just patterns, but stories, prayers, and the very essence of their cultural identity.

Key vocabulary from this story:
- Abaga: Weaving loom
- Tinula: Natural dye
- Kulambu: Traditional pattern
- Datu: Tribal leader''',
          imageAsset: 'assets/images/weaving_traditions.jpg',
          vocabularyWords: ['Abaga', 'Tinula', 'Kulambu', 'Datu'],
          audioAsset: 'audio/stories/weaving.mp3',
        ),
        CulturalStory(
          id: '3',
          title: 'The Spirit of the Mountain',
          language: 'Blaan',
          excerpt: 'A sacred tale about the guardian spirit of Mount Matutum and its relationship with the Blaan people who call its slopes home.',
          content: '''Mount Matutum stands as a silent guardian over the lands of the Blaan people. According to ancient legends, the mountain is home to powerful spirits who protect the land and its people.

The story tells of a time when drought threatened the community. The tribal elders climbed the mountain to offer prayers and traditional gifts to the mountain spirits. In response, the spirits sent gentle rains that nourished the parched earth.

To this day, the Blaan people maintain a deep respect for Mount Matutum. Before any major undertaking - whether planting, hunting, or building a home - they offer prayers to the mountain spirits, asking for guidance and protection.

The mountain teaches the community about balance, resilience, and the importance of living in harmony with nature. It reminds them that they are part of something larger than themselves.

Key vocabulary from this story:
- Matutum: Sacred mountain
- Mafeng: Spirit guardian
- Bulol: Prayer offering
- Lam-ad: Sacred ritual''',
          imageAsset: 'assets/images/mountain_spirit.jpg',
          vocabularyWords: ['Matutum', 'Mafeng', 'Bulol', 'Lam-ad'],
          audioAsset: 'audio/stories/mountain_spirit.mp3',
        ),
        CulturalStory(
          id: '4',
          title: 'River of Life',
          language: 'Higaonon',
          excerpt: 'Follow the journey of a Higaonon child learning to fish in the sacred rivers that have sustained their people for generations.',
          content: '''The rivers that flow through Higaonon territory are more than just bodies of water - they are the lifeblood of the community. From childhood, Higaonon boys and girls learn to read the river's moods, understand its currents, and respect its power.

The learning process is a rite of passage. Under the guidance of elders, children learn to identify the best fishing spots, the right times to cast nets, and the proper way to thank the river spirits for their bounty.

Traditional fishing methods reflect the Higaonon philosophy of taking only what is needed. The use of small nets and selective fishing ensures that the river continues to provide for future generations.

The river also serves as a classroom where children learn about patience, observation, and the interconnectedness of all living things. Each fishing trip is an opportunity to listen to stories about their ancestors and their relationship with the natural world.

Key vocabulary from this story:
- Linog: River current
- Bakal: Fishing net
- Amu: Fish species
- Gukom: Traditional fishing boat''',
          imageAsset: 'assets/images/river_life.jpg',
          vocabularyWords: ['Linog', 'Bakal', 'Amu', 'Gukom'],
          audioAsset: 'audio/stories/river_life.mp3',
        ),
      ];
      _isLoading = false;
    });
  }

  Future<void> _playStoryAudio(String audioAsset) async {
    try {
      HapticFeedback.lightImpact();
      await _audioPlayer.play(AssetSource(audioAsset));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Audio not available for this story')),
      );
    }
  }

  void _navigateToStoryDetail(CulturalStory story) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => StoryDetailScreen(story: story),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOutCubic,
            )),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cultural Stories'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SlideTransition(
              position: _cardAnimation,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Stories of Heritage',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.brown[800],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Immerse yourself in the rich cultural traditions of Mindanao\'s indigenous communities through these carefully curated stories.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.grey[600],
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _stories.length,
                        itemBuilder: (context, index) {
                          final story = _stories[index];
                          return StoryCard(
                            story: story,
                            onTap: () => _navigateToStoryDetail(story),
                            onAudioPlay: () => _playStoryAudio(story.audioAsset),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class CulturalStory {
  final String id;
  final String title;
  final String language;
  final String excerpt;
  final String content;
  final String imageAsset;
  final List<String> vocabularyWords;
  final String audioAsset;

  CulturalStory({
    required this.id,
    required this.title,
    required this.language,
    required this.excerpt,
    required this.content,
    required this.imageAsset,
    required this.vocabularyWords,
    required this.audioAsset,
  });
}

class StoryCard extends StatefulWidget {
  final CulturalStory story;
  final VoidCallback onTap;
  final VoidCallback onAudioPlay;

  const StoryCard({
    super.key,
    required this.story,
    required this.onTap,
    required this.onAudioPlay,
  });

  @override
  State<StoryCard> createState() => _StoryCardState();
}

class _StoryCardState extends State<StoryCard>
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
    widget.onTap();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                onTapDown: _onTapDown,
                onTapUp: _onTapUp,
                onTapCancel: _onTapCancel,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white,
                        Colors.purple[50]!,
                      ],
                    ),
                    border: Border.all(color: Colors.purple[200]!),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                widget.story.language,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.volume_up),
                              onPressed: widget.onAudioPlay,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          widget.story.title,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.brown[800],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.story.excerpt,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Icon(
                              Icons.book,
                              size: 16,
                              color: Colors.purple[600],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${widget.story.vocabularyWords.length} vocabulary words',
                              style: TextStyle(
                                color: Colors.purple[600],
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const Spacer(),
                            Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Colors.grey[400],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class StoryDetailScreen extends StatelessWidget {
  final CulturalStory story;

  const StoryDetailScreen({super.key, required this.story});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: Theme.of(context).colorScheme.primary,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(story.title),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.primary.withOpacity(0.8),
                    ],
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.auto_stories,
                    size: 64,
                    color: Colors.white.withOpacity(0.3),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Language tag
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      story.language,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Story content
                  Text(
                    story.content,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      height: 1.6,
                      fontSize: 16,
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Vocabulary section
                  Text(
                    'Key Vocabulary',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.brown[800],
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Vocabulary words
                  ...story.vocabularyWords.map((word) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.purple[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.purple[200]!),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.translate,
                            color: Colors.purple[600],
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              word,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                                color: Colors.purple[800],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )),
                  
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
