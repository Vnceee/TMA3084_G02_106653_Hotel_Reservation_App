import 'package:material_ui/material_ui.dart';

import 'ai_services.dart';

enum ConciergeState { empty, loading, success, error }

class AiConciergeScreen extends StatefulWidget {
  const AiConciergeScreen({super.key, required this.aiService});
  final AiService aiService;

  @override
  State<AiConciergeScreen> createState() => _AiConciergeScreenState();
}

class _AiConciergeScreenState extends State<AiConciergeScreen> {
  final _promptController = TextEditingController();
  ConciergeState _state = ConciergeState.empty;
  String _lastQuestion = '';
  String _resultText = '';

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _sendPrompt() async {
    final question = _promptController.text.trim();
    if (question.isEmpty) return;

    setState(() {
      _state = ConciergeState.loading;
      _lastQuestion = question;
      _resultText = '';
    });

    try {
      final reply = await widget.aiService.ask(question);
      if (!mounted) return;
      setState(() {
        _state = ConciergeState.success;
        _resultText = reply;
      });
    } on AiException catch (e) {
      if (!mounted) return;
      setState(() {
        _state = ConciergeState.error;
        _resultText = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Hotel Concierge')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _promptController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Ask about rooms, check-in, or nearby stays',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _state == ConciergeState.loading ? null : _sendPrompt,
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Ask Concierge'),
            ),
            const SizedBox(height: 20),
            Expanded(child: _buildStateBody(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildStateBody(BuildContext context) {
    switch (_state) {
      case ConciergeState.empty:
        return const Center(
          child: Text(
            'Ask a question above to get recommendations from the AI Hotel Concierge.',
            textAlign: TextAlign.center,
          ),
        );
      case ConciergeState.loading:
        return const Center(child: CircularProgressIndicator());
      case ConciergeState.error:
        return Card(
          color: Theme.of(context).colorScheme.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              _resultText,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onErrorContainer,
              ),
            ),
          ),
        );
      case ConciergeState.success:
        return SingleChildScrollView(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Q: $_lastQuestion',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const Divider(height: 20),
                  Text(_resultText),
                ],
              ),
            ),
          ),
        );
    }
  }
}
