import 'package:flutter/material.dart';

import '../app_theme.dart';

class Brand extends StatelessWidget {
  final double size;
  final Color color;
  const Brand({super.key, this.size = 19, this.color = Lagune.ink});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Image.asset(
        'assets/lagune/mark.png',
        height: size * 1.38,
        width: size * 1.38,
        color: color == Lagune.ink ? null : color,
      ),
      const SizedBox(width: 7),
      Text(
        'StageConnect',
        style: Lagune.title.copyWith(
          fontSize: size,
          color: color,
          letterSpacing: -size * .045,
        ),
      ),
    ],
  );
}

class FlightBanner extends StatelessWidget {
  final String? heading;
  final VoidCallback? onPressed;
  final String? label;
  const FlightBanner({super.key, this.heading, this.onPressed, this.label});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final w = bounds.maxWidth;
      final narrow = w < 305;
      final height = (w * .515).clamp(144.0, 225.0);
      return ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: ColoredBox(
          color: const Color(0xffcbf6df),
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Positioned.fill(
                child: Image.asset(
                  'assets/lagune/flight.png',
                  fit: w > 444 ? BoxFit.fitHeight : BoxFit.cover,
                  alignment: Alignment.centerRight,
                  excludeFromSemantics: true,
                ),
              ),
              if (w > 444)
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xffd5f8e5),
                          Color(0xffc3f2dc),
                          Color(0x00c3f2dc),
                        ],
                        stops: [0, .38, .64],
                      ),
                    ),
                  ),
                ),
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: height),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: w * .058,
                    vertical: 17,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: heading == null
                        ? const SizedBox.shrink()
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (label != null) ...[
                                Text(
                                  label!,
                                  style: Lagune.eyebrow.copyWith(
                                    color: Lagune.dark,
                                  ),
                                ),
                                const SizedBox(height: 7),
                              ],
                              SizedBox(
                                width: w * .53,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    heading!,
                                    style: Lagune.heading.copyWith(
                                      fontSize: w > 445
                                          ? 34
                                          : narrow
                                          ? 23
                                          : 26,
                                      height: 1.06,
                                      color: Lagune.dark,
                                    ),
                                  ),
                                ),
                              ),
                              if (onPressed != null) ...[
                                const SizedBox(height: 14),
                                FilledButton.icon(
                                  onPressed: onPressed,
                                  iconAlignment: IconAlignment.end,
                                  style: FilledButton.styleFrom(
                                    minimumSize: Size(0, narrow ? 34 : 38),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: narrow ? 10 : 14,
                                    ),
                                    textStyle: Lagune.button.copyWith(
                                      fontFamily: 'DM Sans',
                                      fontSize: narrow ? 11.5 : 12.5,
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.north_east_rounded,
                                    size: 16,
                                  ),
                                  label: const Text('Explorer les offres'),
                                ),
                              ],
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class CompanyMark extends StatelessWidget {
  final String id;
  final double size;
  const CompanyMark(this.id, {super.key, this.size = 44});
  @override
  Widget build(BuildContext context) {
    final index = ((int.tryParse(id.split('_').last) ?? 1) - 1).abs();
    const colors = [
      Color(0xff3258ed),
      Color(0xff29243b),
      Color(0xff0085c8),
      Color(0xff096a5d),
      Color(0xffea6146),
      Color(0xff7456dc),
      Color(0xffb44881),
    ];
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * .15),
      decoration: BoxDecoration(
        color: colors[index % colors.length],
        borderRadius: BorderRadius.circular(size * .3),
      ),
      child: Image.asset(
        'assets/lagune/company_${index % 5}.png',
        excludeFromSemantics: true,
      ),
    );
  }
}

class BadgeLabel extends StatelessWidget {
  final String text;
  final IconData? icon;
  final Color background;
  final Color color;
  const BadgeLabel(
    this.text, {
    super.key,
    this.icon,
    this.background = Lagune.mint,
    this.color = Lagune.primary,
  });
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(24),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 5),
        ],
        Flexible(
          child: Text(
            text,
            style: Lagune.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 11.5,
            ),
          ),
        ),
      ],
    ),
  );
}

class RoundAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color color;
  const RoundAction(
    this.icon,
    this.tooltip,
    this.onTap, {
    super.key,
    this.color = Lagune.ink,
  });
  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onTap,
    tooltip: tooltip,
    icon: Icon(icon, size: 20),
    style: IconButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: color,
      side: const BorderSide(color: Lagune.line),
      minimumSize: const Size.square(40),
    ),
  );
}

class PageBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Widget? action;
  final bool back;
  const PageBar(this.title, {super.key, this.action, this.back = true});
  @override
  Size get preferredSize => const Size.fromHeight(64);
  @override
  Widget build(BuildContext context) => AppBar(
    automaticallyImplyLeading: false,
    titleSpacing: Lagune.inset(context),
    title: Row(
      children: [
        if (back) ...[
          RoundAction(
            Icons.arrow_back_rounded,
            'Retour',
            () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        ?action,
      ],
    ),
  );
}

class InfoBox extends StatelessWidget {
  final Widget child;
  final IconData icon;
  const InfoBox({
    super.key,
    required this.child,
    this.icon = Icons.info_outline_rounded,
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: Lagune.mint,
      borderRadius: BorderRadius.circular(15),
    ),
    child: Row(
      children: [
        Icon(icon, size: 21, color: Lagune.primary),
        const SizedBox(width: 12),
        Expanded(
          child: DefaultTextStyle(
            style: Lagune.caption.copyWith(
              fontFamily: 'DM Sans',
              color: Lagune.dark,
              height: 1.55,
            ),
            child: child,
          ),
        ),
      ],
    ),
  );
}

class LaguneNavigation extends StatelessWidget {
  final int index;
  final ValueChanged<int> onSelect;
  const LaguneNavigation({
    super.key,
    required this.index,
    required this.onSelect,
  });
  static const tabs = [
    ('Accueil', 'Accueil', Icons.home_outlined, Icons.home_rounded),
    ('Offres', 'Offres', Icons.work_outline_rounded, Icons.work_rounded),
    (
      'Favoris',
      'Favoris',
      Icons.favorite_border_rounded,
      Icons.favorite_rounded,
    ),
    ('Suivi', 'Suivi', Icons.assignment_outlined, Icons.assignment_rounded),
    (
      'Certifs',
      'Certifications',
      Icons.workspace_premium_outlined,
      Icons.workspace_premium_rounded,
    ),
    ('CV', 'Plus / CV', Icons.description_outlined, Icons.description_rounded),
  ];
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    child: Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Lagune.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 8, 6, 11),
          child: Row(
            children: [
              for (var i = 0; i < tabs.length; i++)
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final tab = tabs[i], selected = i == index;
                      final color = selected ? Lagune.primary : Lagune.muted;
                      return Semantics(
                        selected: selected,
                        button: true,
                        label: tab.$2,
                        excludeSemantics: true,
                        onTap: () => onSelect(i),
                        child: Tooltip(
                          message: tab.$2,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => onSelect(i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              margin: const EdgeInsets.symmetric(horizontal: 1),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? Lagune.mint
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    selected ? tab.$4 : tab.$3,
                                    color: color,
                                    size: 22,
                                  ),
                                  const SizedBox(height: 4),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      tab.$1,
                                      style: TextStyle(
                                        fontSize: 11,
                                        height: 1.1,
                                        color: color,
                                        fontWeight: selected
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
