import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../constants/app_icons.dart';
import 'avatar_initials.dart';
import 'icon_badge.dart';

/// A client's avatar in a list row: their initials, or a muted person icon
/// when the document has no client. "No client" must not turn into initials
/// ("NC"), which read like a real client's name.
class ClientAvatar extends StatelessWidget {
  const ClientAvatar({required this.name, super.key});

  /// Null when the invoice or estimate has no client.
  final String? name;

  @override
  Widget build(BuildContext context) => switch (name) {
    final String n => AvatarInitials(name: n),
    null => IconBadge(
      icon: AppIcons.client,
      color: context.appColors.textSecondary,
    ),
  };
}
