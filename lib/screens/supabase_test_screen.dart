import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:minna_lproc/config/supabase_config.dart';
import 'dart:async';

class SupabaseTestScreen extends StatefulWidget {
  const SupabaseTestScreen({super.key});

  @override
  State<SupabaseTestScreen> createState() => _SupabaseTestScreenState();
}

class _SupabaseTestScreenState extends State<SupabaseTestScreen> {
  final TextEditingController _textController = TextEditingController();
  final TextEditingController _idController = TextEditingController();
  bool _isLoading = false;
  List<Map<String, dynamic>> _testData = [];
  String _statusMessage = '';

  @override
  void initState() {
    super.initState();
    _loadTestData();
  }

  @override
  void dispose() {
    _textController.dispose();
    _idController.dispose();
    super.dispose();
  }

  Future<void> _loadTestData() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Loading data from Supabase...';
    });

    try {
      final response = await Supabase.instance.client
          .from(SupabaseConfig.tableName)
          .select()
          .order(SupabaseConfig.idColumn, ascending: false)
          .limit(10);

      setState(() {
        _testData = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
        _statusMessage = 'Successfully loaded ${_testData.length} records';
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Error loading data: $e';
      });
    }
  }

  Future<void> _addTestData() async {
    if (_textController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter some text')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = 'Adding data to Supabase...';
    });

    try {
      final newData = SupabaseConfig.createTestData(_textController.text.trim());

      await Supabase.instance.client
          .from(SupabaseConfig.tableName)
          .insert(newData);

      _textController.clear();
      await _loadTestData(); // Reload data

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data added successfully!')),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Error adding data: $e';
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _deleteTestData(int id) async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Deleting data...';
    });

    try {
      await Supabase.instance.client
          .from(SupabaseConfig.tableName)
          .delete()
          .eq(SupabaseConfig.idColumn, id);

      await _loadTestData(); // Reload data

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data deleted successfully!')),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Error deleting data: $e';
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _testConnection() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Testing Supabase connection...';
    });

    try {
      // Simple test to check if we can connect
      final response = await Supabase.instance.client
          .from(SupabaseConfig.tableName)
          .select('count')
          .single();

      setState(() {
        _isLoading = false;
        _statusMessage = 'Connection successful! Records count: ${response['count']}';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Supabase connection successful!')),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Connection failed: $e';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Connection failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Supabase Connection Test'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTestData,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Connection Test Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Connection Test',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _testConnection,
                      icon: const Icon(Icons.wifi_tethering),
                      label: const Text('Test Connection'),
                    ),
                    if (_statusMessage.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _statusMessage.contains('Error')
                              ? Colors.red.withOpacity(0.1)
                              : Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _statusMessage.contains('Error')
                                ? Colors.red
                                : Colors.green,
                          ),
                        ),
                        child: Text(
                          _statusMessage,
                          style: TextStyle(
                            color: _statusMessage.contains('Error')
                                ? Colors.red
                                : Colors.green,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Add Data Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add Test Data',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _textController,
                      decoration: const InputDecoration(
                        labelText: 'Enter test text',
                        hintText: 'Type something to test...',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _addTestData,
                        icon: _isLoading
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.add),
                        label: Text(_isLoading ? 'Adding...' : 'Add Data'),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Data Display Section
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Existing Data',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${_testData.length} records',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_isLoading)
                        const Center(child: CircularProgressIndicator())
                      else if (_testData.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.inbox,
                                size: 48,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'No data found',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Expanded(
                          child: ListView.builder(
                            itemCount: _testData.length,
                            itemBuilder: (context, index) {
                              final item = _testData[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  title: Text('ID: ${item[SupabaseConfig.idColumn] ?? 'N/A'}'),
                                  subtitle: Text(
                                    'Data: ${item[SupabaseConfig.textColumn] ?? 'N/A'}',
                                  ),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _deleteTestData(item[SupabaseConfig.idColumn]),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
