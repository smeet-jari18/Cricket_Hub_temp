import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';

/// Brand hero using the player photo supplied with the redesign brief.
class PlayerHeroBanner extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double height;

  const PlayerHeroBanner({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
    this.height = 224,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        height: height,
        child: DecoratedBox(
          decoration: const BoxDecoration(color: AppTheme.primary),
          child: LayoutBuilder(
            builder: (context, box) {
              // On a 320dp phone the words get a bigger share of the banner
              // and the photo a smaller one, so the headline is not cut.
              final narrow = box.maxWidth < 300;
              final textFlex = narrow ? 7 : 6;
              final photoFlex = narrow ? 4 : 5;
              // Width left for the words once the padding is taken off.
              final textWidth =
                  box.maxWidth * textFlex / (textFlex + photoFlex) - 24;
              return Row(
                children: [
                  Expanded(
                    flex: textFlex,
                    child: Padding(
                      // 14 above and below leaves room for a three-line headline
                      // together with the two-line subtitle and the button.
                      padding: const EdgeInsets.fromLTRB(20, 14, 4, 14),
                      // In a language with taller lines the block is scaled
                      // down a touch rather than running off the banner.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: SizedBox(
                          width: textWidth,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Shrinks to fit rather than ending in "…" on a
                              // narrow phone or in a longer language.
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerStart,
                                child: Text(
                                  eyebrow.toUpperCase(),
                                  maxLines: 1,
                                  style: const TextStyle(
                                    color: Color(0xFF9FF4E4),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                title,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 23,
                                  height: 1.08,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.55,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFFE2F4EF),
                                  fontSize: 12,
                                  height: 1.35,
                                ),
                              ),
                              if (actionLabel != null && onAction != null) ...[
                                const SizedBox(height: 14),
                                SizedBox(
                                  height: 40,
                                  child: FilledButton.icon(
                                    onPressed: onAction,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppTheme.accent,
                                      foregroundColor: AppTheme.textPrimary,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      textStyle: const TextStyle(
                                        // A button style replaces the theme's text
                                        // style, so the app font is named again.
                                        fontFamily: AppTheme.fontFamily,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    icon: const Icon(Icons.sports_cricket,
                                        size: 17),
                                    label: Text(
                                      actionLabel!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: photoFlex,
                    child: SizedBox.expand(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            'assets/images/player_hero.png',
                            fit: BoxFit.cover,
                            alignment: const Alignment(0.03, -0.06),
                          ),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [
                                  AppTheme.primary,
                                  Color(0xCC006B5C),
                                  Color(0x00006B5C),
                                ],
                                stops: [0, 0.25, 0.8],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
