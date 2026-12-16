import 'package:flutter/material.dart';
import '../services/home_beacon_service.dart';
class HomeBeaconScreen extends StatefulWidget {
  const HomeBeaconScreen({super.key});
  @override State<HomeBeaconScreen> createState() => _HomeBeaconScreenState();
}
class _HomeBeaconScreenState extends State<HomeBeaconScreen> {
  final _service = HomeBeaconService();
  final _name = TextEditingController(), _message = TextEditingController();
  List<HomeBeaconAnnouncement> _items = [];
  HomeBeaconConfig? _config;
  bool _loading = true, _sending = false;
  String _category = 'idea', _error = '';
  @override void initState() { super.initState(); _refresh(); }
  @override void dispose() { _name.dispose(); _message.dispose(); _service.close(); super.dispose(); }
  Future<void> _refresh() async {
    setState(() { _loading = true; _error = ''; });
    try {
      final values = await Future.wait([_service.fetchAnnouncements(), _service.fetchConfig()]);
      if (!mounted) return;
      setState(() { _items = values[0] as List<HomeBeaconAnnouncement>; _config = values[1] as HomeBeaconConfig; _loading = false; });
    } catch (e) { if (!mounted) return; setState(() { _loading = false; _error = e.toString().replaceFirst('Exception: ', ''); }); }
  }
  Future<void> _send() async {
    if (_name.text.trim().isEmpty || _message.text.trim().isEmpty) { _snack('Enter your name and feedback message.'); return; }
    if (_name.text.trim().length > 80 || _message.text.trim().length > 1200) { _snack('Name limit is 80 characters; message limit is 1,200.'); return; }
    setState(() => _sending = true);
    try {
      final accepted = await _service.submitFeedback(category: _category, message: _message.text.trim(), senderName: _name.text.trim());
      if (!mounted) return;
      if (accepted) { _message.clear(); _snack('Feedback sent. Thank you.'); } else { _snack('Feedback was not accepted. Please try again later.'); }
    } catch (e) { if (mounted) _snack(e.toString().replaceFirst('Exception: ', '')); }
    finally { if (mounted) setState(() => _sending = false); }
  }
  void _snack(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  @override Widget build(BuildContext context) {
    final config = _config;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Expanded(child: Text('Home Beacon', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800))), IconButton(onPressed: _loading ? null : _refresh, tooltip: 'Refresh', icon: const Icon(Icons.refresh))]),
      Text('House announcements, maintenance notices and visitor feedback', style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 12),
      if (_loading) const Expanded(child: Center(child: CircularProgressIndicator()))
      else if (_error.isNotEmpty) Expanded(child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.cloud_off_outlined, size: 34), const SizedBox(height: 8), Text(_error, textAlign: TextAlign.center), TextButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Try again'))])))
      else Expanded(child: ListView(children: [
        if (config?.maintenanceMode == true) Card(color: Theme.of(context).colorScheme.errorContainer, child: ListTile(leading: const Icon(Icons.build_circle_outlined), title: const Text('Maintenance mode'), subtitle: Text(config!.maintenanceMessage.isEmpty ? 'Some services may be temporarily unavailable.' : config.maintenanceMessage)))
        else Card(child: const ListTile(leading: Icon(Icons.check_circle_outline), title: Text('Services operational'), subtitle: Text('No active maintenance notice from this house.'))),
        Row(children: [Text('Announcements', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)), const Spacer(), Text(_items.length.toString() + ' active')]),
        const SizedBox(height: 6),
        if (_items.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('There are no active announcements right now.')))
        else ..._items.map((item) => Card(child: ListTile(leading: const Icon(Icons.campaign_outlined), title: Text(item.title), subtitle: Padding(padding: const EdgeInsets.only(top: 6), child: Text(item.message)), trailing: Text(item.kind, style: Theme.of(context).textTheme.labelSmall)))),
        if (config?.feedbackEnabled == true) ...[
          const SizedBox(height: 12), Text('Send feedback', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(children: [
            TextField(controller: _name, maxLength: 80, decoration: const InputDecoration(labelText: 'Your name or project')),
            DropdownButtonFormField<String>(value: _category, decoration: const InputDecoration(labelText: 'Category'), items: const [DropdownMenuItem(value: 'idea', child: Text('Idea')), DropdownMenuItem(value: 'issue', child: Text('Issue')), DropdownMenuItem(value: 'other', child: Text('Other'))], onChanged: (v) { if (v != null) setState(() => _category = v); }),
            TextField(controller: _message, minLines: 3, maxLines: 5, maxLength: 1200, decoration: const InputDecoration(labelText: 'Your feedback')),
            const SizedBox(height: 8), Align(alignment: Alignment.centerRight, child: FilledButton.icon(onPressed: _sending ? null : _send, icon: _sending ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send), label: const Text('Submit feedback')))
          ])))
        ] else const Card(child: ListTile(leading: Icon(Icons.feedback_outlined), title: Text('Feedback is currently disabled'), subtitle: Text('The house owner can enable feedback from the Home Beacon Manage panel.'))),
      ]))
    ]);
  }
}
