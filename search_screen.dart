import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'barcode_scanner_screen.dart';
import 'cart_screen.dart';
import 'models.dart';
import 'product_details_screen.dart';
import 'shared_widgets.dart';

class SearchScreen extends StatefulWidget {
  final bool startWithScanner;

  const SearchScreen({super.key, this.startWithScanner = false});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _db = FirebaseFirestore.instance;
  final _search = TextEditingController();
  final SpeechToText _speech = SpeechToText();
  bool _speechReady = false;
  bool _listening = false;
  bool _lookingUp = false;
  String _query = '';
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _equipmentStream = _db
      .collection('equipment')
      .orderBy('name')
      .snapshots();

  @override
  void initState() {
    super.initState();
    if (widget.startWithScanner) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scanBarcode());
    }
  }

  void _setQuery(String text) {
    _search.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() => _query = text);
  }

  Future<void> _toggleListening() async {
    if (_listening) {
      await _speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    if (!_speechReady) {
      _speechReady = await _speech.initialize(
        onStatus: (status) {
          if ((status == 'done' || status == 'notListening') && mounted) {
            setState(() => _listening = false);
          }
        },
        onError: (error) {
          if (!mounted) return;
          setState(() => _listening = false);
          showMessage(context, 'Voice search error: ${error.errorMsg}');
        },
      );
    }
    if (!mounted) return;
    if (!_speechReady) {
      showMessage(context, 'Voice search is not available on this device.');
      return;
    }
    setState(() => _listening = true);
    await _speech.listen(
      onResult: (result) {
        if (mounted) _setQuery(result.recognizedWords);
      },
    );
  }

  Future<void> _scanBarcode() async {
    if (_listening) await _toggleListening();
    if (!mounted) return;
    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()),
    );
    if (code == null || code.isEmpty || !mounted) return;
    setState(() => _lookingUp = true);
    try {
      final result = await _db
          .collection('equipment')
          .where('barcode', isEqualTo: code)
          .limit(1)
          .get();
      if (!mounted) return;
      if (result.docs.isEmpty) {
        showMessage(context, 'No equipment found for barcode $code.');
        return;
      }
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              ProductDetailsScreen(equipmentId: result.docs.first.id),
        ),
      );
    } catch (e) {
      if (mounted) showMessage(context, 'Barcode search failed.');
    } finally {
      if (mounted) setState(() => _lookingUp = false);
    }
  }

  @override
  void dispose() {
    _speech.cancel();
    _search.dispose();
    super.dispose();
  }

  Widget _searchField() {
    return TextField(
      controller: _search,
      autofocus: !widget.startWithScanner,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: _listening ? 'Listening...' : 'Search equipment by name',
        border: const OutlineInputBorder(),
        prefixIcon: const Icon(Icons.search),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_query.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.clear),
                tooltip: 'Clear',
                onPressed: () => _setQuery(''),
              ),
            IconButton(
              icon: Icon(_listening ? Icons.mic : Icons.mic_none),
              color: _listening ? Theme.of(context).colorScheme.error : null,
              tooltip: _listening ? 'Stop listening' : 'Voice search',
              onPressed: _toggleListening,
            ),
            IconButton(
              icon: const Icon(Icons.qr_code_scanner),
              tooltip: 'Scan barcode',
              onPressed: _lookingUp ? null : _scanBarcode,
            ),
          ],
        ),
      ),
      onChanged: (value) => setState(() => _query = value),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        actions: const [CartIconButton()],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: _searchField(),
          ),
          if (_lookingUp) const LinearProgressIndicator(),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _equipmentStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const EmptyMessage(
                    icon: Icons.error_outline,
                    text: 'Could not load equipment.',
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final query = _query.trim().toLowerCase();
                final results = snapshot.data!.docs
                    .map(Equipment.fromDoc)
                    .where((e) => e.name.toLowerCase().contains(query))
                    .toList();
                if (results.isEmpty) {
                  return EmptyMessage(
                    icon: Icons.search_off,
                    text: query.isEmpty
                        ? 'No equipment yet.'
                        : 'No equipment matches "${_query.trim()}".',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final equipment = results[index];
                    return EquipmentListTile(
                      equipment: equipment,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ProductDetailsScreen(equipmentId: equipment.id),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
