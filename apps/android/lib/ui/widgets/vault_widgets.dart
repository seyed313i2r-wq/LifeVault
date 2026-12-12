// SPDX-License-Identifier: GPL-3.0-or-later

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/calendar/jalali_calendar.dart';
import '../../core/models/vault_models.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

IconData categoryIconFor(String iconKey) => switch (iconKey) {
  'badge' => Icons.badge_rounded,
  'medical' => Icons.medical_information_rounded,
  'finance' => Icons.account_balance_wallet_rounded,
  'home' => Icons.home_work_rounded,
  'car' => Icons.directions_car_filled_rounded,
  'work' => Icons.work_rounded,
  _ => Icons.folder_rounded,
};

String formatBytesLabel(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

/// Lightweight tactile scale micro-interaction for cards and pill controls.
class ScaleTap extends StatefulWidget {
  const ScaleTap({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.975,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;

  @override
  State<ScaleTap> createState() => _ScaleTapState();
}

class _ScaleTapState extends State<ScaleTap> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.onTap == null
          ? MouseCursor.defer
          : SystemMouseCursors.click,
      onEnter: (_) {
        if (widget.onTap != null) setState(() => _hovered = true);
      },
      onExit: (_) {
        if (_hovered) setState(() => _hovered = false);
      },
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTapDown: widget.onTap == null
            ? null
            : (_) => setState(() => _pressed = true),
        onTapUp: widget.onTap == null
            ? null
            : (_) => setState(() => _pressed = false),
        onTapCancel: widget.onTap == null
            ? null
            : () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? widget.pressedScale : (_hovered ? 1.012 : 1.0),
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Subtle, performant entry transition for cards and sections.
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({super.key, required this.child, this.delayMs = 0});

  final Widget child;
  final int delayMs;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 220 + delayMs.clamp(0, 120)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 8),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class QuickControlsBar extends StatelessWidget {
  const QuickControlsBar({
    super.key,
    required this.isPersian,
    required this.themePreference,
    required this.onToggleLanguage,
    required this.onCycleTheme,
  });

  final bool isPersian;
  final AppThemePreference themePreference;
  final VoidCallback onToggleLanguage;
  final VoidCallback onCycleTheme;

  @override
  Widget build(BuildContext context) {
    final semantic = context.vaultColors;
    final themeIcon = switch (themePreference) {
      AppThemePreference.light => Icons.light_mode_rounded,
      AppThemePreference.dark => Icons.dark_mode_rounded,
      AppThemePreference.system => Icons.brightness_auto_rounded,
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ScaleTap(
          onTap: onToggleLanguage,
          child: InkWell(
            onTap: onToggleLanguage,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: semantic.subtleSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: semantic.cardBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.translate_rounded,
                    size: 16,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isPersian ? 'EN' : 'فا',
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        ScaleTap(
          onTap: onCycleTheme,
          child: InkWell(
            onTap: onCycleTheme,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: semantic.subtleSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: semantic.cardBorder),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: Icon(
                  themeIcon,
                  key: ValueKey(themePreference),
                  size: 18,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ReferenceCodePill extends StatelessWidget {
  const ReferenceCodePill({
    super.key,
    required this.code,
    this.compact = false,
  });

  final String code;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final semantic = context.vaultColors;
    final l10n = AppLocalizations.of(context);
    return InkWell(
      onTap: () {
        Clipboard.setData(ClipboardData(text: code));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.detailReferenceCopied),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 12,
          vertical: compact ? 4 : 7,
        ),
        decoration: BoxDecoration(
          color: semantic.subtleSurface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: semantic.cardBorder),
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  code,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.copy_rounded,
                size: compact ? 13 : 15,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DocumentCard extends StatelessWidget {
  const DocumentCard({
    super.key,
    required this.document,
    required this.category,
    required this.displayCalendar,
    required this.isPersian,
    required this.onTap,
    this.onTogglePin,
  });

  final DocumentRecord document;
  final CategoryRecord category;
  final CalendarOrigin displayCalendar;
  final bool isPersian;
  final VoidCallback onTap;
  final VoidCallback? onTogglePin;

  @override
  Widget build(BuildContext context) {
    final semantic = context.vaultColors;
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final daysLeft = document.daysUntilExpiry();

    return ScaleTap(
      onTap: onTap,
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: semantic.accentSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        categoryIconFor(category.iconKey),
                        color: scheme.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            document.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${category.localizedName(isPersian: isPersian)} • ${document.ownerLabel}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    if (onTogglePin != null)
                      IconButton(
                        onPressed: onTogglePin,
                        visualDensity: VisualDensity.compact,
                        icon: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          transitionBuilder: (child, anim) =>
                              ScaleTransition(scale: anim, child: child),
                          child: Icon(
                            document.isPinned
                                ? Icons.push_pin_rounded
                                : Icons.push_pin_outlined,
                            key: ValueKey(document.isPinned),
                            size: 20,
                            color: document.isPinned
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
                ),
                if (document.referenceNumber != null ||
                    document.expiryDate != null ||
                    document.attachments.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (document.referenceNumber != null)
                        ReferenceCodePill(
                          code: document.referenceNumber!,
                          compact: true,
                        ),
                      if (document.expiryDate != null && daysLeft != null)
                        _ExpiryBadge(
                          daysLeft: daysLeft,
                          formattedDate: JalaliCalendar.formatForLocale(
                            document.expiryDate!,
                            displayCalendar: displayCalendar,
                            isPersianLocale: isPersian,
                          ),
                          l10n: l10n,
                        ),
                      if (document.attachments.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: semantic.subtleSurface,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                document.attachments.first.isPdf
                                    ? Icons.picture_as_pdf_rounded
                                    : Icons.attachment_rounded,
                                size: 13,
                                color: scheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                formatBytesLabel(
                                  document.attachments.first.byteSizePlaintext,
                                ),
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExpiryBadge extends StatelessWidget {
  const _ExpiryBadge({
    required this.daysLeft,
    required this.formattedDate,
    required this.l10n,
  });

  final int daysLeft;
  final String formattedDate;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final semantic = context.vaultColors;
    final isExpired = daysLeft < 0;
    final isSoon = daysLeft >= 0 && daysLeft <= 45;

    final bg = isExpired
        ? semantic.dangerBg
        : (isSoon ? semantic.warningBg : semantic.successBg);
    final fg = isExpired
        ? semantic.dangerFg
        : (isSoon ? semantic.warningFg : semantic.successFg);

    final label = isExpired
        ? l10n.detailExpiredDaysAgo(daysLeft.abs())
        : (isSoon ? l10n.detailExpiresInDays(daysLeft) : formattedDate);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.event_rounded, size: 13, color: fg),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: fg, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
