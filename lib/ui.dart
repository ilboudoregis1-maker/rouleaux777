import 'package:flutter/material.dart';

const collectionIcons = <IconData>[
  Icons.savings_outlined,
  Icons.favorite_outline,
  Icons.water_drop_outlined,
  Icons.shield_outlined,
  Icons.people_outline,
  Icons.family_restroom,
  Icons.trending_up,
  Icons.psychology_outlined,
  Icons.alt_route,
  Icons.visibility_outlined,
  Icons.local_fire_department_outlined,
  Icons.self_improvement,
  Icons.hourglass_empty,
  Icons.face_outlined,
  Icons.gavel,
  Icons.business_center_outlined,
  Icons.handshake_outlined,
  Icons.auto_awesome_outlined,
  Icons.lock_outline,
  Icons.groups_outlined,
  Icons.menu_book_outlined,
];

IconData collectionIcon(int c) => collectionIcons[(c - 1).clamp(0, 20)];

Color collectionColor(int c) =>
    HSLColor.fromAHSL(1, ((c * 47) % 360).toDouble(), 0.55, 0.42).toColor();

Route<T> fadeRoute<T>(Widget page) => PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, a, __, child) {
        final curve = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curve,
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero)
                .animate(curve),
            child: child,
          ),
        );
      },
    );

class FadeIn extends StatelessWidget {
  final Widget child;
  final int delay;
  const FadeIn({super.key, required this.child, this.delay = 0});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 450 + delay),
        curve: Curves.easeOutCubic,
        builder: (_, v, c) => Opacity(
          opacity: v,
          child: Transform.translate(offset: Offset(0, (1 - v) * 18), child: c),
        ),
        child: child,
      );
}
