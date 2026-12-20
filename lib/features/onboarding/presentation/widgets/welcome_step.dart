import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/utils/formatters.dart';
import '../../../settings/domain/models/app_language.dart';
import '../../../settings/presentation/view_models/app_settings_view_model.dart';
import 'language_mark.dart';
import 'language_option_card.dart';
import 'step_intro.dart';

/// Step 1: a "অ A" mark fills the open space and the two languages sit
/// near the thumb, each previewing how money will look in it.
class WelcomeStep extends ConsumerWidget {
  const WelcomeStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final language = ref.watch(
      appSettingsViewModelProvider.select((s) => s.language),
    );
    final settings = ref.read(appSettingsViewModelProvider.notifier);
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              0,
              AppSpacing.xl,
              AppSpacing.sm,
            ),
            child: Column(
              children: [
                const Expanded(child: Center(child: LanguageMark())),
                const SizedBox(height: AppSpacing.xl),
                LanguageOptionCard(
                  label: l10n.languageBangla,
                  subtitle: _preview(AppLanguage.bn),
                  selected: language == AppLanguage.bn,
                  onTap: () => settings.setLanguage(AppLanguage.bn),
                ),
                const SizedBox(height: AppSpacing.md),
                LanguageOptionCard(
                  label: l10n.languageEnglish,
                  subtitle: _preview(AppLanguage.en),
                  selected: language == AppLanguage.en,
                  onTap: () => settings.setLanguage(AppLanguage.en),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static String _preview(AppLanguage language) => AppFormatters(language.code)
      .currency(
        AppConstants.languagePreviewMinor,
        AppConstants.defaultCurrencyCode,
      );
}

/// "Choose your language" and the offline / sharing pitch.
class WelcomeHero extends StatelessWidget {
  const WelcomeHero({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return StepIntro(
      title: l10n.onboardingChooseLanguage,
      body: l10n.onboardingWelcomeBody,
    );
  }
}
