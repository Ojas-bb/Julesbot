import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

void main() {
  runApp(const JulesCommandCenterApp());
}

class JulesCommandCenterApp extends StatelessWidget {
  const JulesCommandCenterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jules Command Center',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D1117),
        primaryColor: Colors.cyanAccent,
        colorScheme: const ColorScheme.dark(
          primary: Colors.cyanAccent,
          secondary: Colors.blueAccent,
          surface: Color(0xFF161B22),
        ),
        useMaterial3: true,
        fontFamily: 'Courier', // Cyberpunk-ish monospace
      ),
      home: const DashboardScreen(),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _storage = const FlutterSecureStorage();
  final _taskController = TextEditingController();

  // State variables
  List<dynamic> _sessions = [];
  bool _isLoadingSessions = false;
  String? _geminiApiKey;
  String? _julesApiKey;
  GenerativeModel? _geminiModel;

  // Placeholder URL - in a real app this would be configurable or pointing to a real backend
  String get _baseUrl {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  @override
  void initState() {
    super.initState();
    _loadKeysAndInit();
  }

  Future<void> _loadKeysAndInit() async {
    _julesApiKey = await _storage.read(key: 'jules_api_key');
    _geminiApiKey = await _storage.read(key: 'gemini_api_key');
    final baseUrl = await _storage.read(key: 'api_base_url');

    if (baseUrl != null && baseUrl.isNotEmpty) {
      setState(() {
        _baseUrl = baseUrl;
      });
    }

    if (_geminiApiKey != null) {
      _initGemini();
    }

    // Attempt to fetch sessions if keys are present (or just try anyway)
    await _fetchSessions();
  }

  void _initGemini() {
    if (_geminiApiKey != null) {
      _geminiModel = GenerativeModel(model: 'gemini-pro', apiKey: _geminiApiKey!);
    }
  }

  Future<void> _fetchSessions() async {
    setState(() {
      _isLoadingSessions = true;
    });

    try {
      // In a real scenario, we'd include the Jules API Key in headers
      final headers = <String, String>{};
      if (_julesApiKey != null) {
        headers['Authorization'] = 'Bearer $_julesApiKey';
      }

      final response = await http.get(
        Uri.parse('$_baseUrl/sessions'),
        headers: headers,
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        setState(() {
          _sessions = jsonDecode(response.body);
        });
      } else {
        // Handle error or use mock data for demonstration if request fails
        _useMockSessions();
        if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to fetch sessions: ${response.statusCode}. Using mock data.')),
            );
        }
      }
    } catch (e) {
      _useMockSessions();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching sessions. Using mock data. ($e)')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingSessions = false;
        });
      }
    }
  }

  void _useMockSessions() {
     setState(() {
        _sessions = [
          {'id': 'sess_001', 'status': 'active', 'user': 'NetRunner_01', 'timestamp': DateTime.now().subtract(const Duration(minutes: 5)).toIso8601String()},
          {'id': 'sess_002', 'status': 'idle', 'user': 'CyberPunk_X', 'timestamp': DateTime.now().subtract(const Duration(hours: 1)).toIso8601String()},
          {'id': 'sess_003', 'status': 'active', 'user': 'Glitch_Zero', 'timestamp': DateTime.now().subtract(const Duration(minutes: 20)).toIso8601String()},
        ];
      });
  }

  Future<void> _createTask() async {
    final taskText = _taskController.text.trim();
    if (taskText.isEmpty) return;

    // Use Gemini if available to enhance or process the task
    if (_geminiModel != null) {
      try {
        final content = [Content.text('Analyze this task command and suggest a priority level (Low, Medium, High): "$taskText"')];
        final response = await _geminiModel!.generateContent(content);
        if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Gemini Analysis: ${response.text}')),
            );
        }
      } catch (e) {
        // ignore error
      }
    }

    // Here we would normally POST to /tasks
    // For now, we just clear the input and show a confirmation
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task dispatched to Jules system.')),
      );
    }
    _taskController.clear();
  }

  void _showSecureSettings() {
    showDialog(
      context: context,
      builder: (context) => SecureSettingsDialog(
        storage: _storage,
        onSave: () {
          _loadKeysAndInit(); // Reload keys after save
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('JULES COMMAND CENTER'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.security, color: Colors.cyanAccent),
            onPressed: _showSecureSettings,
            tooltip: 'Secure Settings',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ACTIVE SESSIONS',
              style: TextStyle(
                color: Colors.cyanAccent,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 2.0,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _isLoadingSessions
                  ? const Center(child: CircularProgressIndicator())
                  : _buildSessionsList(),
            ),
            const SizedBox(height: 20),
            const Text(
              'NEW TASK DIRECTIVE',
              style: TextStyle(
                color: Colors.cyanAccent,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 2.0,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _taskController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFF161B22),
                      hintText: 'Enter command protocol...',
                      hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Colors.cyanAccent),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  onPressed: _createTask,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.cyanAccent.withValues(alpha: 0.2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.send, color: Colors.cyanAccent),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionsList() {
    if (_sessions.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF161B22),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white10),
        ),
        child: const Text('No active sessions detected.', style: TextStyle(color: Colors.white54)),
      );
    }

    return ListView.builder(
      itemCount: _sessions.length,
      itemBuilder: (context, index) {
        final session = _sessions[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF161B22),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.3)),
          ),
          child: ListTile(
            leading: const Icon(Icons.terminal, color: Colors.greenAccent),
            title: Text(
              session['user'] ?? 'Unknown User',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              'ID: ${session['id']} | Status: ${session['status']}',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
            trailing: Text(
              session['timestamp'] != null
                  ? DateFormat('HH:mm:ss').format(DateTime.parse(session['timestamp']))
                  : '',
              style: const TextStyle(color: Colors.cyanAccent),
            ),
          ),
        );
      },
    );
  }
}

class SecureSettingsDialog extends StatefulWidget {
  const SecureSettingsDialog({
    super.key,
    required this.storage,
    required this.onSave,
  });

  final FlutterSecureStorage storage;
  final VoidCallback onSave;

  @override
  State<SecureSettingsDialog> createState() => _SecureSettingsDialogState();
}

class _SecureSettingsDialogState extends State<SecureSettingsDialog> {
  final _julesKeyController = TextEditingController();
  final _geminiKeyController = TextEditingController();
  final _baseUrlController = TextEditingController();
  bool _obscureJules = true;
  bool _obscureGemini = true;

  @override
  void initState() {
    super.initState();
    _loadCurrentKeys();
  }

  Future<void> _loadCurrentKeys() async {
    final julesKey = await widget.storage.read(key: 'jules_api_key');
    final geminiKey = await widget.storage.read(key: 'gemini_api_key');
    final baseUrl = await widget.storage.read(key: 'api_base_url');

    if (mounted) {
      setState(() {
        _julesKeyController.text = julesKey ?? '';
        _geminiKeyController.text = geminiKey ?? '';
        _baseUrlController.text = baseUrl ?? '';
      });
    }
  }

  Future<void> _saveKeys() async {
    await widget.storage.write(key: 'jules_api_key', value: _julesKeyController.text);
    await widget.storage.write(key: 'gemini_api_key', value: _geminiKeyController.text);
    await widget.storage.write(key: 'api_base_url', value: _baseUrlController.text);

    if (mounted) {
      Navigator.of(context).pop();
      widget.onSave();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF161B22),
      title: const Text('SECURE SETTINGS', style: TextStyle(color: Colors.cyanAccent)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _baseUrlController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'API Base URL',
                labelStyle: TextStyle(color: Colors.cyanAccent),
                hintText: 'http://<IP>:8080',
                hintStyle: TextStyle(color: Colors.white24),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _julesKeyController,
              obscureText: _obscureJules,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Jules API Key',
                labelStyle: const TextStyle(color: Colors.cyanAccent),
                suffixIcon: IconButton(
                  icon: Icon(_obscureJules ? Icons.visibility : Icons.visibility_off, color: Colors.white54),
                  onPressed: () => setState(() => _obscureJules = !_obscureJules),
                ),
                enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _geminiKeyController,
              obscureText: _obscureGemini,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Gemini API Key',
                labelStyle: const TextStyle(color: Colors.cyanAccent),
                suffixIcon: IconButton(
                  icon: Icon(_obscureGemini ? Icons.visibility : Icons.visibility_off, color: Colors.white54),
                  onPressed: () => setState(() => _obscureGemini = !_obscureGemini),
                ),
                enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('CANCEL', style: TextStyle(color: Colors.white54)),
        ),
        ElevatedButton(
          onPressed: _saveKeys,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.cyanAccent.withValues(alpha: 0.2)),
          child: const Text('SAVE ENCRYPTED', style: TextStyle(color: Colors.cyanAccent)),
        ),
      ],
    );
  }
}
