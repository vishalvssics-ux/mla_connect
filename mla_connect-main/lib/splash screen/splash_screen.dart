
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
      backgroundColor: const Color(0xFF202124),

      body: Stack(
        children: [

          // Dotted Background
          Positioned.fill(
            child: CustomPaint(
              painter: DotPatternPainter(),
            ),
          ),

          SafeArea(
            child: Column(
              children: [

                // Splash Screen Heading
                const Padding(
                  padding: EdgeInsets.only(
                    left: 25,
                    top: 5,
                    bottom: 18,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '• Splash Screen',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 23,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),

                // Main Blue Container
                Expanded(
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(
                      horizontal: 24,
                    ),

                    decoration: BoxDecoration(
                      color: const Color(0xFF03496C),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: const Color(0xFF38718C),
                        width: 1,
                      ),
                    ),

                    child: Column(
                      children: [

                        const SizedBox(height: 52),

                        // Municipal Portal Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 6,
                          ),

                          decoration: BoxDecoration(
                            color: const Color(0xFF08638F),
                            borderRadius: BorderRadius.circular(30),
                          ),

                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [

                              Icon(
                                Icons.account_balance,
                                color: Color(0xFFB5D8EE),
                                size: 15,
                              ),

                              SizedBox(width: 6),

                              Text(
                                'Municipal & Constituency Portal',
                                style: TextStyle(
                                  color: Color(0xFFB5D8EE),
                                  fontSize: 12,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const Spacer(flex: 3),

                        // Circular Building Logo
                        Container(
                          height: 105,
                          width: 105,

                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF09618E),
                            border: Border.all(
                              color: const Color(0xFF4283A5),
                              width: 1,
                            ),
                          ),

                          child: const Icon(
                            Icons.location_city_outlined,
                            color: Colors.white,
                            size: 45,
                          ),
                        ),

                        const SizedBox(height: 22),

                        // App Name
                        const Text(
                          'NagarSeva',
                          style: TextStyle(
                            fontSize: 31,
                            color: Colors.white,
                            fontWeight: FontWeight.w400,
                            fontFamily: 'serif',
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Tagline
                        const Text(
                          'Your ward, one tap away',
                          style: TextStyle(
                            color: Color(0xFFB1D2E8),
                            fontSize: 16,
                          ),
                        ),

                        const SizedBox(height: 45),

                        // Animated Loading Dots
                        AnimatedBuilder(
                          animation: _controller,
                          builder: (context, child) {

                            return Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(3, (index) {

                                double value =
                                    (_controller.value * 3 - index)
                                        .clamp(0.0, 1.0);

                                return Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),

                                  height: 8,
                                  width: 8,

                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color.lerp(
                                      const Color(0xFF668CA5),
                                      Colors.white,
                                      value,
                                    ),
                                  ),
                                );
                              }),
                            );
                          },
                        ),

                        const SizedBox(height: 10),

                        // Connecting Message
                        const Text(
                          'Connecting to Ward 12 services...',
                          style: TextStyle(
                            color: Color(0xFFB1D2E8),
                            fontSize: 12,
                            letterSpacing: 0.2,
                          ),
                        ),

                        const Spacer(flex: 4),

                        // Bottom Description
                        const Text(
                          'Smart Local Body & Public Grievance Redressal',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFB1D2E8),
                            fontSize: 12,
                            letterSpacing: 0.2,
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Version
                        const Text(
                          'v2.4  •  Verified Civic App',
                          style: TextStyle(
                            color: Color(0xFFB1D2E8),
                            fontSize: 12,
                            letterSpacing: 1,
                            fontFamily: 'monospace',
                          ),
                        ),

                        const SizedBox(height: 52),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 70),
              ],
            ),
          ),
        ],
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
