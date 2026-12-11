import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan_core/mizan_core.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../data/models.dart';
import '../../design/spacing.dart';
import '../../design/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../transactions/transaction_editor_screen.dart';

/// Turns a parsed entry into editor values. The user reviews them before
/// anything is saved (PRD §15: no automatic recording).
TxPrefill prefillFrom(ParsedEntry e, List<Category> categories, {String? origin}) {
  final cat = e.categoryKey == null ? null : categories.where((c) => c.systemKey == e.categoryKey).firstOrNull;
  return TxPrefill(
    amount: e.amount,
    currencyCode: e.currencyCode,
    date: e.date,
    categoryId: cat?.id,
    accountId: e.accountId,
    description: e.description,
    origin: origin,
  );
}

Future<void> showSmartEntry(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const SmartEntrySheet(),
    );

class SmartEntrySheet extends ConsumerStatefulWidget {
  const SmartEntrySheet({super.key});

  @override
  ConsumerState<SmartEntrySheet> createState() => _SmartEntrySheetState();
}

class _SmartEntrySheetState extends ConsumerState<SmartEntrySheet> {
  final _text = TextEditingController();
  final _speech = SpeechToText();
  bool _listening = false;
  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _text.dispose();
    if (_listening) _speech.stop();
    super.dispose();
  }

  void _open(ParsedEntry entry, String origin) {
    final categories = ref.read(categoriesProvider).value ?? const <Category>[];
    final prefill = prefillFrom(entry, categories, origin: origin);
    final router = GoRouter.of(context);
    Navigator.pop(context);
    router.push(Routes.newTx(entry.kind), extra: prefill);
  }

  void _continue() {
    final l = AppLocalizations.of(context);
    final accounts = {for (final a in ref.read(accountsProvider).value ?? const <Account>[]) a.name: a.id};
    final entry = parseNaturalEntry(_text.text, now: DateTime.now(), accounts: accounts);
    if (entry.amount == null) return setState(() => _message = l.smartNothing);
    _open(entry, 'quick');
  }

  Future<void> _voice() async {
    final l = AppLocalizations.of(context);
    if (_listening) {
      await _speech.stop();
      return setState(() => _listening = false);
    }
    try {
      final ok = await _speech.initialize(onStatus: (s) {
        if (mounted && (s == 'done' || s == 'notListening')) setState(() => _listening = false);
      });
      if (!mounted) return;
      if (!ok) return setState(() => _message = l.smartVoiceUnavailable);
      final lang = Localizations.localeOf(context).languageCode;
      setState(() {
        _listening = true;
        _message = null;
      });
      await _speech.listen(
        onResult: (r) {
          if (mounted) setState(() => _text.text = r.recognizedWords);
        },
        listenOptions: SpeechListenOptions(
          onDevice: false,
          partialResults: true,
          localeId: lang == 'ar' ? 'ar_EG' : 'en_US',
          listenFor: const Duration(seconds: 20),
          pauseFor: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      debugPrint('MIZAN voice: $e');
      if (mounted) setState(() => _message = l.smartVoiceUnavailable);
    }
  }

  Future<void> _paste() async {
    final l = AppLocalizations.of(context);
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text ?? '';
    if (!mounted) return;
    switch (parseBankSms(text, now: DateTime.now())) {
      case SmsSensitive():
        setState(() => _message = l.smartSmsSensitive);
      case SmsNotRecognized():
        setState(() => _message = l.smartSmsUnknown);
      case SmsSuggestion(:final entry, :final cardLast4):
        final accounts = ref.read(accountsProvider).value ?? const <Account>[];
        // Suggest the account whose name mentions the card's last digits.
        final match = cardLast4 == null ? null : accounts.where((a) => a.name.contains(cardLast4)).firstOrNull;
        _open(
          ParsedEntry(
            kind: entry.kind,
            amount: entry.amount,
            currencyCode: entry.currencyCode,
            date: entry.date,
            categoryKey: entry.categoryKey,
            accountId: match?.id,
            description: entry.description,
          ),
          'sms',
        );
    }
  }

  Future<void> _scan(ImageSource source) async {
    final l = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _message = null;
    });
    final recognizer = TextRecognizer();
    try {
      final photo = await ImagePicker().pickImage(source: source, maxWidth: 2000, requestFullMetadata: false);
      if (photo == null) return;
      final result = await recognizer.processImage(InputImage.fromFilePath(photo.path));
      final entry = parseReceiptText(result.text, now: DateTime.now());
      if (!mounted) return;
      if (entry == null) return setState(() => _message = l.smartScanFailed);
      _open(entry, 'receipt');
    } catch (e) {
      debugPrint('MIZAN OCR: $e');
      if (mounted) setState(() => _message = l.smartScanFailed);
    } finally {
      await recognizer.close();
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, MediaQuery.viewInsetsOf(context).bottom + Space.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.smartTitle, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: Space.md),
          TextField(
            key: const ValueKey('smart-text'),
            controller: _text,
            autofocus: true,
            minLines: 1,
            maxLines: 3,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _continue(),
            decoration: InputDecoration(
              hintText: l.smartHint,
              suffixIcon: IconButton(
                tooltip: l.smartVoice,
                icon: Icon(_listening ? Icons.stop_circle_rounded : Icons.mic_rounded),
                onPressed: _voice,
              ),
            ),
          ),
          if (_listening) Padding(padding: const EdgeInsets.only(top: Space.xs), child: Text(l.smartListening)),
          if (_message != null)
            Padding(
              padding: const EdgeInsets.only(top: Space.xs),
              child: Text(_message!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
          const SizedBox(height: Space.sm),
          FilledButton(key: const ValueKey('smart-continue'), onPressed: _continue, child: Text(l.smartContinue)),
          const Divider(height: Space.xl),
          ListTile(
            leading: const Icon(Icons.sms_rounded),
            title: Text(l.smartSms),
            subtitle: Text(l.smartSmsHint),
            trailing: TextButton(onPressed: _paste, child: Text(l.smartPaste)),
          ),
          ListTile(
            leading: _busy
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.receipt_long_rounded),
            title: Text(l.smartScan),
            subtitle: Text(l.smartScanHint),
          ),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : () => _scan(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera_rounded),
                  label: Text(l.smartScanCamera),
                ),
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : () => _scan(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_rounded),
                  label: Text(l.smartScanGallery),
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.xs),
          EmptyHint(l.smartVoiceHint),
        ],
      ),
    );
  }
}
