import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_feedback.dart';
import '../../../design_system/widgets/orrery_inputs.dart';
import '../../../l10n/app_localizations.dart';
import '../application/ori_ai_controller.dart';
import '../domain/ori_ai_settings.dart';

class OriAiSettingsSheet extends ConsumerStatefulWidget {
  const OriAiSettingsSheet({super.key});

  @override
  ConsumerState<OriAiSettingsSheet> createState() => _OriAiSettingsSheetState();
}

class _OriAiSettingsSheetState extends ConsumerState<OriAiSettingsSheet> {
  late OriAiProvider _provider;
  late final TextEditingController _apiKey;
  late final TextEditingController _model;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final OriAiSettings settings = ref.read(oriAiProvider);
    _provider = settings.provider;
    _apiKey = TextEditingController(text: settings.apiKey);
    _model = TextEditingController(text: settings.model);
  }

  @override
  void dispose() {
    _apiKey.dispose();
    _model.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(oriAiProvider.notifier)
          .save(provider: _provider, apiKey: _apiKey.text, model: _model.text);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  static String _providerLabel(AppLocalizations l10n, OriAiProvider provider) {
    switch (provider) {
      case OriAiProvider.local:
        return l10n.oriAiLocal;
      case OriAiProvider.groq:
        return l10n.oriAiGroq;
      case OriAiProvider.gemini:
        return l10n.oriAiGemini;
      case OriAiProvider.openrouter:
        return l10n.oriAiOpenRouter;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    return OrrerySheetFrame(
      title: l10n.oriSettings,
      onClose: () => Navigator.of(context).pop(),
      closeLabel: l10n.actionClose,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(l10n.oriAiNote, style: OrreryTypography.bodySmall(colors.muted)),
          const SizedBox(height: 14),
          Text(
            l10n.oriAiMode,
            style: OrreryTypography.labelSmall(colors.muted),
          ),
          const SizedBox(height: 6),
          OrreryOptionList<OriAiProvider>(
            selected: _provider,
            onChanged: (OriAiProvider provider) {
              setState(() => _provider = provider);
            },
            options: <OrreryOption<OriAiProvider>>[
              for (final OriAiProvider provider in OriAiProvider.values)
                OrreryOption<OriAiProvider>(
                  value: provider,
                  key: ValueKey<String>('ori-provider-${provider.name}'),
                  label: _providerLabel(l10n, provider),
                ),
            ],
          ),
          if (_provider.isCloud) ...<Widget>[
            const SizedBox(height: 14),
            OrreryTextField(
              controller: _apiKey,
              fieldKey: const Key('ori-api-key'),
              label: l10n.oriAiApiKey,
              hint: l10n.oriAiApiKeyHint,
              obscureText: true,
            ),
            const SizedBox(height: 6),
            Text(
              l10n.oriAiApiKeyHint,
              style: OrreryTypography.caption(colors.muted),
            ),
            const SizedBox(height: 12),
            OrreryTextField(
              controller: _model,
              fieldKey: const Key('ori-model'),
              label: l10n.oriAiModel,
              hint: _provider.defaultModel,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => unawaited(_save()),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.oriAiModelHint,
              style: OrreryTypography.caption(colors.muted),
            ),
          ],
          const SizedBox(height: 18),
          OrreryPrimaryButton(
            key: const Key('ori-ai-save'),
            label: l10n.oriAiSave,
            onPressed: _saving ? null : () => unawaited(_save()),
          ),
        ],
      ),
    );
  }
}
