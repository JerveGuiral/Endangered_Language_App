import 'package:flutter/material.dart';
import '../models/word_entry.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:math';

class GameScreen extends StatefulWidget {
  final List<WordEntry> words;

  const GameScreen({super.key, required this.words});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late WordEntry _currentWord;
  late List<String> _options;
  final AudioPlayer _audioPlayer = AudioPlayer();
  int _score = 0;
  int _totalQuestions = 0;
  final int _maxQuestions = 4;
  bool _isGameOver = false;

  @override
  void initState() {
    super.initState();
    _startNewRound();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  void _startNewRound() {
    if (_totalQuestions >= _maxQuestions) {
      setState(() => _isGameOver = true);
      return;
    }

    final random = Random();
    _currentWord = widget.words[random.nextInt(widget.words.length)];
    
    // Generate options: 1 correct, 2 distractor
    List<String> distractors = widget.words
        .where((w) => w.id != _currentWord.id)
        .map((w) => w.englishGloss)
        .toList();
    
    if (distractors.length < 2) {
      distractors = ['Greeting', 'Water', 'House', 'Sun']; // Fallback distractors
    }
    
    distractors.shuffle();
    _options = [_currentWord.englishGloss, distractors[0], distractors[1]];
    _options.shuffle();

    setState(() {
      _totalQuestions++;
    });
    
    _playAudio();
  }

  Future<void> _playAudio() async {
    try {
      await _audioPlayer.play(AssetSource(_currentWord.audioUrl));
    } catch (e) {
      debugPrint('Error playing audio: $e');
    }
  }

  void _checkAnswer(String selectedOption) {
    bool isCorrect = selectedOption == _currentWord.englishGloss;
    if (isCorrect) _score++;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(
          isCorrect ? 'Correct!' : 'Try Again',
          style: TextStyle(color: isCorrect ? Colors.green : Colors.red),
        ),
        content: Text(
          isCorrect 
              ? 'Great job! ${_currentWord.orthography} means ${_currentWord.englishGloss}.'
              : 'Incorrect. ${_currentWord.orthography} means ${_currentWord.englishGloss}.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _startNewRound();
            },
            child: const Text('Next'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isGameOver) {
      return Scaffold(
        appBar: AppBar(title: const Text('Game Over')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.emoji_events, size: 100, color: Colors.amber),
              const SizedBox(height: 24),
              Text(
                'Final Score: $_score / $_maxQuestions',
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Back to Home'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Question $_totalQuestions / $_maxQuestions'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Text('Score: $_score', style: const TextStyle(fontSize: 18)),
            ),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Spacer(),
            const Text(
              'Listen and Match',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            IconButton(
              iconSize: 120,
              icon: const Icon(Icons.play_circle_fill, color: Color(0xFF8B4513)),
              onPressed: _playAudio,
            ),
            const Text('Play Sound', style: TextStyle(fontWeight: FontWeight.bold)),
            const Spacer(),
            ..._options.map((option) => Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: ElevatedButton(
                    onPressed: () => _checkAnswer(option),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 60),
                      textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.brown,
                      side: const BorderSide(color: Colors.brown, width: 2),
                    ),
                    child: Text(option),
                  ),
                )),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
