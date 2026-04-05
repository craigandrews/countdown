import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'backend_stub.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const CodeEntryPage(),
    );
  }
}

class CodeEntryPage extends StatefulWidget {
  const CodeEntryPage({super.key});

  @override
  State<CodeEntryPage> createState() => _CodeEntryPageState();
}

class _CodeEntryPageState extends State<CodeEntryPage> {
  final TextEditingController _codeController = TextEditingController();
  String? _location;
  String? _date;
  String? _error;
  bool _isLoading = false;
  bool _hasCachedData = false;

  @override
  void initState() {
    super.initState();
    _loadCachedData(); // Load cached location/date on app start
  }

  Future<void> _loadCachedData() async {
    final prefs = await SharedPreferences.getInstance();
    final location = prefs.getString('location');
    final date = prefs.getString('date');
    if (location != null && date != null) {
      setState(() {
        _location = location;
        _date = date;
        _hasCachedData = true; // If cached data exists, show display view
      });
    }
  }

  Future<void> _saveCachedData(String location, String date) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('location', location);
    await prefs.setString('date', date);
  }

  Future<void> _clearCachedData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('location');
    await prefs.remove('date');
  }

  void _goBackToInput() async {
    setState(() {
      _hasCachedData = false; // Clear cached data flag: show input view
      _location = null;
      _date = null;
      _error = null;
      _codeController.clear();
    });
    await _clearCachedData(); // Clear persisted data so next app launch shows input
  }

  void _submitCode() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _location = null;
      _date = null;
    });

    final code = _codeController.text.trim();
    final result = await BackendStub.validateCode(code);

    setState(() {
      _isLoading = false;
      if (result != null) {
        _location = result['location'];
        _date = result['date'];
        _hasCachedData = true; // Successful validation: show display view
        _saveCachedData(_location!, _date!);
      } else {
        _error = 'Invalid code. Please enter an 8-letter alphanumeric code.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_hasCachedData ? 'Countdown Details' : 'Enter Reference Code'),
        leading: _hasCachedData
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _goBackToInput,
              )
            : null,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _hasCachedData ? _buildDisplayView() : _buildInputView(), // Show display if cached data exists, otherwise show input
      ),
    );
  }

  Widget _buildInputView() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Please enter your 8-letter alphanumeric reference code:',
          style: TextStyle(fontSize: 18),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _codeController,
          maxLength: 8,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
          ],
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            labelText: 'Reference Code',
            hintText: 'e.g., ABC12345',
          ),
          textCapitalization: TextCapitalization.characters,
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: _isLoading ? null : _submitCode,
          child: _isLoading
              ? const CircularProgressIndicator()
              : const Text('Submit'),
        ),
        const SizedBox(height: 20),
        if (_error != null)
          Text(
            _error!,
            style: const TextStyle(color: Colors.red),
            textAlign: TextAlign.center,
          ),
      ],
    );
  }

  Widget _buildDisplayView() {
    // Parse the date and calculate countdown
    final targetDate = DateTime.parse(_date!);
    final now = DateTime.now();
    final difference = targetDate.difference(now).inDays;
    
    String dateMessage;
    if (difference > 0) {
      dateMessage = '$difference days to go';
    } else {
      dateMessage = "It's time!";
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Your Countdown Details',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          Text(
            'Location: $_location',
            style: const TextStyle(fontSize: 20),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Text(
            dateMessage,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }
}
