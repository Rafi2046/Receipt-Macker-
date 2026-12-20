import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../business_profile/business_profile.dart';

/// Step 3: optional logo and signature. The title sits above, in the frame.
class BrandingStep extends StatelessWidget {
  const BrandingStep({required this.form, super.key});

  final ProfileFormState form;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.sm,
        AppSpacing.xl,
        AppSpacing.lg,
      ),
      children: [ProfileImagesSection(form: form)],
    );
  }
}
