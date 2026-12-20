import 'package:flutter/material.dart';

bool splashDone = false;

class SplashScreen extends StatefulWidget {
  final Widget next;
  const SplashScreen({super.key, required this.next});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2800));

  @override
  void initState() {
    super.initState();
    _c.forward().whenComplete(() {
      splashDone = true;
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        pageBuilder: (_, __, ___) => widget.next,
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
        transitionDuration: const Duration(milliseconds: 600),
      ));
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFF5C451);
    return Scaffold(
      backgroundColor: const Color(0xFF0B1330),
      body: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          final logo =
              Curves.elasticOut.transform((t / 0.6).clamp(0.0, 1.0).toDouble());
          final fade = (t / 0.25).clamp(0.0, 1.0).toDouble();
          final by = Curves.easeIn
              .transform(((t - 0.55) / 0.35).clamp(0.0, 1.0).toDouble());
          return Stack(children: [
            Center(
              child: Opacity(
                opacity: fade,
                child: Transform.scale(
                  scale: logo,
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      width: 130,
                      height: 130,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                            colors: [Color(0xFFFFE08A), gold, Color(0xFFC8921A)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight),
                        boxShadow: [
                          BoxShadow(
                              color: gold.withOpacity(0.45),
                              blurRadius: 40,
                              spreadRadius: 4)
                        ],
                      ),
                      child: const Center(
                        child: Text('777',
                            style: TextStyle(
                                fontSize: 44,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF0B1330))),
                      ),
                    ),
                    const SizedBox(height: 26),
                    const Text('777 ROULEAUX',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            letterSpacing: 4,
                            fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
            ),
            Positioned(
              bottom: 48,
              left: 0,
              right: 0,
              child: Opacity(
                opacity: by,
                child: const Text('By CNS.corp',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: gold, fontSize: 15, letterSpacing: 3)),
              ),
            ),
          ]);
        },
      ),
    );
  }
}
