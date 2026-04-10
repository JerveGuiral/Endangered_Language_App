import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../models/language.dart';
import 'language_selection_screen.dart';
import 'supabase_test_screen.dart';
import 'dart:convert';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Language? _selectedLanguage;
  bool _dailyReminders = false;
  bool _offlineMode = false;
  bool _soundEffects = true;
  bool _hapticFeedback = true;
  String _appVersion = '1.0.0';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _getAppVersion();
  }

  Future<void> _getAppVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      setState(() {
        _appVersion = packageInfo.version;
      });
    } catch (e) {
      // Keep default version
    }
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final languageId = prefs.getString('selected_language_id');
      
      setState(() {
        _selectedLanguage = languageId != null 
            ? languages.firstWhere((lang) => lang.id == languageId)
            : null;
        _dailyReminders = prefs.getBool('daily_reminders') ?? false;
        _offlineMode = prefs.getBool('offline_mode') ?? false;
        _soundEffects = prefs.getBool('sound_effects') ?? true;
        _hapticFeedback = prefs.getBool('haptic_feedback') ?? true;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      switch (value.runtimeType) {
        case bool:
          await prefs.setBool(key, value);
          break;
        case String:
          await prefs.setString(key, value);
          break;
        case int:
          await prefs.setInt(key, value);
          break;
      }
      
      HapticFeedback.lightImpact();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to save setting')),
      );
    }
  }

  void _showLanguageChangeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Language'),
        content: const Text('Do you want to select a different language to learn? Your current progress will be saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const LanguageSelectionScreen(),
                ),
              );
            },
            child: const Text('Change'),
          ),
        ],
      ),
    );
  }

  void _showResetProgressDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Progress'),
        content: const Text('Are you sure you want to reset all your learning progress? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _resetProgress();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  Future<void> _resetProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Clear all progress-related keys
      await prefs.remove('streak');
      await prefs.remove('mastered_words');
      await prefs.remove('mastered_words_list');
      await prefs.remove('high_score');
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Progress reset successfully')),
      );
      
      HapticFeedback.mediumImpact();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to reset progress')),
      );
    }
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'MinNa Voices',
      applicationVersion: _appVersion,
      applicationIcon: const Icon(Icons.record_voice_over, size: 48),
      children: [
        const Text('A mobile application dedicated to preserving and promoting the endangered languages of Mindanao.'),
        const SizedBox(height: 16),
        const Text('Built in partnership with:'),
        const Text('Blaan tribal elders'),
        const Text('Higaonon community members'),
        const Text('Language preservation experts'),
        const SizedBox(height: 16),
        const Text('Special thanks to all community partners who contributed their knowledge and voices to this project.'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Language Section
                _buildSectionHeader('Learning Language'),
                _buildLanguageCard(),
                
                const SizedBox(height: 24),
                
                // Notifications Section
                _buildSectionHeader('Notifications'),
                _buildSwitchTile(
                  'Daily Reminders',
                  'Get notified to practice daily',
                  _dailyReminders,
                  (value) {
                    setState(() => _dailyReminders = value);
                    _saveSetting('daily_reminders', value);
                  },
                  Icons.notifications,
                ),
                
                const SizedBox(height: 24),
                
                // App Preferences Section
                _buildSectionHeader('App Preferences'),
                _buildSwitchTile(
                  'Sound Effects',
                  'Play sounds for interactions',
                  _soundEffects,
                  (value) {
                    setState(() => _soundEffects = value);
                    _saveSetting('sound_effects', value);
                  },
                  Icons.volume_up,
                ),
                _buildSwitchTile(
                  'Haptic Feedback',
                  'Vibrate on interactions',
                  _hapticFeedback,
                  (value) {
                    setState(() => _hapticFeedback = value);
                    _saveSetting('haptic_feedback', value);
                  },
                  Icons.vibration,
                ),
                _buildSwitchTile(
                  'Offline Mode',
                  'Download content for offline use',
                  _offlineMode,
                  (value) {
                    setState(() => _offlineMode = value);
                    _saveSetting('offline_mode', value);
                    if (value) {
                      _showOfflineModeDialog();
                    }
                  },
                  Icons.download,
                ),
                
                const SizedBox(height: 24),
                
                // Data Management Section
                _buildSectionHeader('Data Management'),
                _buildActionTile(
                  'Supabase Test',
                  'Test database connection',
                  Icons.storage,
                  Theme.of(context).colorScheme.primary,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SupabaseTestScreen(),
                      ),
                    );
                  },
                ),
                _buildActionTile(
                  'Reset Progress',
                  'Clear all learning progress',
                  Icons.refresh,
                  Colors.red,
                  _showResetProgressDialog,
                ),
                
                const SizedBox(height: 24),
                
                // About Section
                _buildSectionHeader('About'),
                _buildActionTile(
                  'About MinNa Voices',
                  'App information and credits',
                  Icons.info,
                  Theme.of(context).colorScheme.primary,
                  _showAboutDialog,
                ),
                _buildInfoTile(
                  'Version',
                  _appVersion,
                  Icons.info_outline,
                ),
                
                const SizedBox(height: 32),
                
                // Community Credits
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.people,
                            color: Theme.of(context).colorScheme.primary,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Community Credits',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'This app was created with the generous contributions of indigenous community members, language experts, and cultural preservation advocates. Every word, story, and audio recording represents a living piece of cultural heritage.',
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Thank you to our community partners who shared their knowledge and voices to help preserve these precious languages for future generations.',
                        style: TextStyle(
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
          color: Colors.brown[800],
        ),
      ),
    );
  }

  Widget _buildLanguageCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[300]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _selectedLanguage?.icon ?? Icons.language,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedLanguage?.name ?? 'No language selected',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (_selectedLanguage != null)
                      Text(
                        _selectedLanguage!.region,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: _showLanguageChangeDialog,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged,
    IconData icon,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeColor: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildActionTile(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }

  Widget _buildInfoTile(
    String title,
    String value,
    IconData icon,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.grey[600]),
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            color: Colors.grey,
          ),
        ),
      ),
    );
  }

  void _showOfflineModeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Offline Mode'),
        content: const Text('Offline mode will download audio files and stories for use without internet. This may require significant storage space.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _offlineMode = false);
              _saveSetting('offline_mode', false);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Start download process
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Downloading content for offline use...')),
              );
            },
            child: const Text('Download'),
          ),
        ],
      ),
    );
  }
}
