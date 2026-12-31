
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/services/api_client.dart';
import 'package:mla_connect_/welcome%20screen/welcome_screen.dart';



class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();

    // Splash screen duration
    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      if (ApiClient.instance.isLoggedIn) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            settings: const RouteSettings(name: MainShell.routeName),
            builder: (context) => const MainShell(),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const WelcomeScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: Container(
            width: double.infinity,
            color: Colors.white,
            child: Column(
              children: [
                const SizedBox(height: 52),

                // Municipal Portal Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.account_balance,
                        color: Color(0xFF0A4DA2),
                        size: 16,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Municipal & Constituency Portal',
                        style: TextStyle(
                          color: Color(0xFF0A4DA2),
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(flex: 3),

                // MLA Connect Logo
                Container(
                  height: 132,
                  width: 132,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFF8FAFC),
                    border: Border.all(
                      color: const Color(0xFFE2E8F0),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0A4DA2).withValues(alpha: 0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'assets/images/mla_connect_logo.png',
                    fit: BoxFit.contain,
                  ),
                ),

                const SizedBox(height: 24),

                // App Name
                RichText(
                  text: const TextSpan(
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                    ),
                    children: [
                      TextSpan(
                        text: 'MLA ',
                        style: TextStyle(color: Color(0xFF0A4DA2)),
                      ),
                      TextSpan(
                        text: 'Connect',
                        style: TextStyle(color: Color(0xFF15803D)),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Tagline
                const Text(
                  'Your constituency, one tap away',
                  style: TextStyle(
                    color: Color(0xFF4B5563),
                    fontSize: 15.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 44),

                // Animated Loading Dots
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (index) {
                        double value =
                            (_controller.value * 3 - index).clamp(0.0, 1.0);

                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          height: 8,
                          width: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color.lerp(
                              const Color(0xFFCBD5E1),
                              const Color(0xFF0A4DA2),
                              value,
                            ),
                          ),
                        );
                      }),
                    );
                  },
                ),

                const SizedBox(height: 12),

                // Connecting Message
                const Text(
                  'Connecting to civic services...',
                  style: TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 13.5,
                    letterSpacing: 0.2,
                  ),
                ),

                const Spacer(flex: 4),

                // Bottom Description
                const Text(
                  'Smart Local Body & Public Grievance Redressal',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 13.5,
                    letterSpacing: 0.2,
                  ),
                ),

                const SizedBox(height: 8),

                // Version
                const Text(
                  'v2.4  \u2022  Verified Civic App',
                  style: TextStyle(
                    color: Color(0xFF9CA3AF),
                    fontSize: 13,
                    letterSpacing: 0.6,
                  ),
                ),

                const SizedBox(height: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


// Dotted Background Painter
class DotPatternPainter extends CustomPainter {

  @override
  void paint(Canvas canvas, Size size) {

    final paint = Paint()
      ..color = Colors.white.withOpacity(0.12)
      ..style = PaintingStyle.fill;

    const double spacing = 27;

    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {

        canvas.drawCircle(
          Offset(x, y),
          1.2,
          paint,
        );

      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
