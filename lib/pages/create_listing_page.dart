import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

class CreateListingPage extends StatefulWidget {
  static const routeName = '/create';

  // Provide the user's chosen area (e.g., from profile/registration)
  final String area;

  const CreateListingPage({super.key, required this.area});

  @override
  State<CreateListingPage> createState() => _CreateListingPageState();
}

class _CreateListingPageState extends State<CreateListingPage> {
  static const String WEB_APP_URL = 'https://script.google.com/macros/s/REPLACE_WITH_EXEC_ID/exec';

  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();

  bool _submitting = false;
  final List<TextEditingController> _imageCtrls = [TextEditingController()];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    for (final c in _imageCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  Future<http.Response> _postWithRedirect(Uri url, Map<String, dynamic> payload) async {
    final headers = {'Content-Type': 'application/json'};
    final body = jsonEncode(payload);

    // First request: disable redirects to capture Location
    final client = http.Client();
    try {
      final req = http.Request('POST', url)
        ..headers.addAll(headers)
        ..body = body
        ..followRedirects = false
        ..maxRedirects = 0;

      final streamed = await client.send(req).timeout(const Duration(seconds: 20));
      final firstRes = await http.Response.fromStream(streamed);

      // If redirected, re-POST to the Location URL with the same body
      if (firstRes.isRedirect || (firstRes.statusCode >= 300 && firstRes.statusCode < 400)) {
        final location = firstRes.headers['location'];
        if (location != null && location.isNotEmpty) {
          return await http
              .post(Uri.parse(location), headers: headers, body: body)
              .timeout(const Duration(seconds: 20));
        }
      }

      return firstRes;
    } finally {
      client.close();
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      final id = const Uuid().v4();
      final price = double.parse(_priceCtrl.text.trim());

      // Collect up to 5 non-empty image URLs
      final images = _imageCtrls
          .map((c) => c.text.trim())
          .where((s) => s.isNotEmpty)
          .take(5)
          .toList();

      final payload = <String, dynamic>{
        'id': id,
        'title': _titleCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'price': price,
        'date_posted': DateTime.now().toIso8601String(),
        'area': widget.area,   // supplied by caller (registration/profile)
        'latitude': 0,         // no geolocation
        'longitude': 0,        // no geolocation
        'images': images,
      };

      final uri = Uri.parse(WEB_APP_URL);
      final res = await _postWithRedirect(uri, payload);

      if (!mounted) return;

      if (res.statusCode >= 200 && res.statusCode < 300) {
        // Try to parse JSON response for better UX
        String msg = 'Listing posted';
        try {
          final decoded = jsonDecode(res.body);
          if (decoded is Map && decoded['ok'] == true) {
            msg = decoded['message'] ?? msg;
          } else if (decoded is Map && decoded['error'] is String) {
            msg = 'Server error: ${decoded['error']}';
          }
        } catch (_) {}

        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
        Navigator.pop(context, true); // Return true so the caller can refresh
      } else {
        String err = 'Failed to post (${res.statusCode}).';
        if (res.body.isNotEmpty) err += ' ${res.body}';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      }
    } on PlatformException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Platform error: ${e.message ?? e.code}')));
    } on TimeoutException {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Request timed out')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Unexpected error: $e')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _addImageField() {
    if (_imageCtrls.length >= 5) return;
    setState(() => _imageCtrls.add(TextEditingController()));
  }

  void _removeImageField(int index) {
    if (_imageCtrls.length <= 1) return;
    setState(() {
      final c = _imageCtrls.removeAt(index);
      c.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Listing')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(labelText: 'Title'),
                  textInputAction: TextInputAction.next,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Title is required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descCtrl,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                  validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Description is required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _priceCtrl,
                  decoration: const InputDecoration(labelText: 'Price'),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                  ],
                  validator: (v) =>
                  (v == null || double.tryParse(v.trim()) == null) ? 'Enter a valid price' : null,
                ),
                const SizedBox(height: 12),
                InputDecorator(
                  decoration: const InputDecoration(labelText: 'Area'),
                  child: Text(widget.area, style: Theme.of(context).textTheme.bodyLarge),
                ),
                const SizedBox(height: 16),
                Text('Image URLs (optional, up to 5)',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                for (int i = 0; i < _imageCtrls.length; i++)
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _imageCtrls[i],
                          decoration: InputDecoration(
                            labelText: 'Image ${i + 1} URL',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () => _removeImageField(i),
                        tooltip: 'Remove',
                      ),
                    ],
                  ),
                if (_imageCtrls.length < 5)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _addImageField,
                      icon: const Icon(Icons.add),
                      label: const Text('Add another'),
                    ),
                  ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _submitting ? null : _submit,
                    icon: _submitting
                        ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                        : const Icon(Icons.cloud_upload),
                    label: Text(_submitting ? 'Posting…' : 'Post Listing'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}