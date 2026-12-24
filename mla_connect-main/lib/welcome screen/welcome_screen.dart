
import 'package:flutter/material.dart';
import 'package:mla_connect_/main.dart';



class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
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
            child: LayoutBuilder(
              builder: (context, constraints) {

                return SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 500,
                      ),

                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            // Page Heading
                            const Padding(
                              padding: EdgeInsets.only(
                                left: 2,
                                bottom: 20,
                              ),
                              child: Text(
                                '• Welcome Screen',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 23,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),

                            // Main Welcome Card
                            Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: lightPurple,
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(
                                  color: Colors.white24,
                                ),
                              ),

                              clipBehavior: Clip.antiAlias,

                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [

                                  // BLUE HEADER SECTION
                                  Container(
                                    width: double.infinity,
                                    color: navy,

                                    padding: const EdgeInsets.fromLTRB(
                                      26, 26, 26, 32,
                                    ),

                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [

                                        // Logo and Language
                                        Row(
                                          children: [

                                            // Logo
                                            Container(
                                              height: 40,
                                              width: 40,
                                              decoration: const BoxDecoration(
                                                color: Color(0xFF08618A),
                                                shape: BoxShape.circle,
                                              ),

                                              child: const Icon(
                                                Icons.account_balance,
                                                color: Colors.white,
                                                size: 23,
                                              ),
                                            ),

                                            const SizedBox(width: 9),

                                            // App Name
                                            const Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'NagarSeva',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                  SizedBox(height: 2),
                                                  Text(
                                                    'Ward 12 • Civic Portal',
                                                    style: TextStyle(
                                                      color: lightPurple,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),

                                            // Language Button
                                            InkWell(
                                              borderRadius:
                                                  BorderRadius.circular(30),
                                              onTap: () {
                                                showMessage(
                                                  context,
                                                  'Language selection coming soon',
                                                );
                                              },

                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 13,
                                                  vertical: 7,
                                                ),

                                                decoration: BoxDecoration(
                                                  color: const Color(
                                                    0xFF08618A,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    30,
                                                  ),
                                                ),

                                                child: const Row(
                                                  children: [
                                                    Icon(
                                                      Icons.translate,
                                                      color: Colors.white70,
                                                      size: 16,
                                                    ),
                                                    SizedBox(width: 5),
                                                    Text(
                                                      'English',
                                                      style: TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),

                                        const SizedBox(height: 26),

                                        // Municipal Illustration
                                        Container(
                                          height: 140,
                                          width: double.infinity,

                                          decoration: BoxDecoration(
                                            color: const Color(0xFF075579),
                                            borderRadius:
                                                BorderRadius.circular(15),
                                          ),

                                          child: CustomPaint(
                                            painter:
                                                MunicipalIllustrationPainter(),
                                          ),
                                        ),

                                        const SizedBox(height: 24),

                                        // Welcome Heading
                                        const Text(
                                          'Welcome to NagarSeva',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 32,
                                            fontFamily: 'serif',
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),

                                        const SizedBox(height: 8),

                                        // Description
                                        const Text(
                                          'Report ward issues, explore government '
                                          'schemes, and connect directly with '
                                          'your MLA office.',

                                          style: TextStyle(
                                            color: lightPurple,
                                            fontSize: 14,
                                            height: 1.6,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // WHITE CONTENT SECTION
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      26, 25, 26, 40,
                                    ),

                                    child: Column(
                                      children: [

                                        // Features Card
                                        Container(
                                          width: double.infinity,

                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 17,
                                            vertical: 5,
                                          ),

                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(15),
                                            border: Border.all(
                                              color: const Color(
                                                0xFFC8C8D0,
                                              ),
                                            ),
                                          ),

                                          child: Column(
                                            children: [

                                              FeatureItem(
                                                icon: Icons.campaign,
                                                title:
                                                    'Instant ward grievances',
                                                description:
                                                    'Log typed or voice complaints '
                                                    'with live resolution tracking.',
                                              ),

                                              const Divider(
                                                color: Color(0xFFD1D1D6),
                                                height: 1,
                                              ),

                                              FeatureItem(
                                                icon: Icons.verified_user,
                                                title:
                                                    'Toofan anti-drug alert',
                                                description:
                                                    'Send confidential locality tips '
                                                    'directly to your MLA desk.',
                                              ),

                                              const Divider(
                                                color: Color(0xFFD1D1D6),
                                                height: 1,
                                              ),

                                              FeatureItem(
                                                icon: Icons.account_balance_wallet,
                                                title:
                                                    'Schemes & scholarships',
                                                description:
                                                    'Check eligibility and apply '
                                                    'for welfare benefits in minutes.',
                                              ),
                                            ],
                                          ),
                                        ),

                                        const SizedBox(height: 90),

                                        // Get Started Button
                                        SizedBox(
                                          width: double.infinity,
                                          height: 49,

                                          child: ElevatedButton(
                                            onPressed: () {
                                             Navigator.push(context, MaterialPageRoute(builder: (context)=>LoginScreen()));
                                            },

                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: navy,
                                              foregroundColor: Colors.white,
                                              elevation: 0,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(30),
                                              ),
                                            ),

                                            child: const Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  'Get started – Sign in',
                                                  style: TextStyle(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                SizedBox(width: 10),
                                                Icon(
                                                  Icons.arrow_forward,
                                                  size: 19,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),

                                        const SizedBox(height: 10),

                                        // Create Account Button
                                        SizedBox(
                                          width: double.infinity,
                                          height: 49,

                                          child: OutlinedButton(
                                            onPressed: () {
                                                Navigator.push(context, MaterialPageRoute(builder: (context)=>RegisterScreen()));
                                            },

                                            style: OutlinedButton.styleFrom(
                                              backgroundColor: Colors.white,
                                              foregroundColor: navy,
                                              side: const BorderSide(
                                                color: Color(0xFFC8C8D0),
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(30),
                                              ),
                                            ),

                                            child: const Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.person_add_alt_1,
                                                  size: 19,
                                                ),
                                                SizedBox(width: 10),
                                                Text(
                                                  'Create citizen account',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),

                                        const SizedBox(height: 15),

                                        // Trusted Residents
                                        const Text(
                                          'Trusted by 14,200+ Ward 12 residents',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: Color(0xFF55545D),
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 20),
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
    );
  }
}


// FEATURE ITEM WIDGET

class FeatureItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const FeatureItem({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 17),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Feature Icon
          Container(
            height: 40,
            width: 40,

            decoration: const BoxDecoration(
              color: Color(0xFFE4DDFB),
              shape: BoxShape.circle,
            ),

            child: Icon(
              icon,
              color: navy,
              size: 20,
            ),
          ),

          const SizedBox(width: 10),

          // Feature Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF202127),
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  description,
                  style: const TextStyle(
                    color: Color(0xFF55545D),
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


// DOTTED BACKGROUND PAINTER

class DotPatternPainter extends CustomPainter {

  @override
  void paint(Canvas canvas, Size size) {

    final paint = Paint()
      ..color = Colors.white.withOpacity(0.15)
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


// MUNICIPAL BUILDING ILLUSTRATION

class MunicipalIllustrationPainter extends CustomPainter {

  @override
  void paint(Canvas canvas, Size size) {

    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    // Ground Line
    canvas.drawLine(
      Offset(w * 0.14, h * 0.77),
      Offset(w * 0.86, h * 0.77),
      paint,
    );

    // Left Building
    final leftBuilding = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        w * 0.18,
        h * 0.45,
        w * 0.11,
        h * 0.32,
      ),
      const Radius.circular(3),
    );

    canvas.drawRRect(leftBuilding, paint);

    // Left Building Windows
    for (int i = 0; i < 2; i++) {
      for (int j = 0; j < 2; j++) {
        canvas.drawLine(
          Offset(w * (0.21 + i * 0.055), h * (0.55 + j * 0.10)),
          Offset(w * (0.23 + i * 0.055), h * (0.55 + j * 0.10)),
          paint,
        );
      }
    }

    // Main Municipal Building Roof
    final roof = Path()
      ..moveTo(w * 0.38, h * 0.77)
      ..lineTo(w * 0.38, h * 0.43)
      ..lineTo(w * 0.50, h * 0.28)
      ..lineTo(w * 0.62, h * 0.43)
      ..lineTo(w * 0.62, h * 0.77);

    canvas.drawPath(roof, paint);

    // Main Building Door
    final door = Path()
      ..moveTo(w * 0.45, h * 0.77)
      ..lineTo(w * 0.45, h * 0.55)
      ..cubicTo(
        w * 0.45, h * 0.42,
        w * 0.55, h * 0.42,
        w * 0.55, h * 0.55,
      )
      ..lineTo(w * 0.55, h * 0.77);

    canvas.drawPath(door, paint);

    // Roof Circle
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.36),
      2.5,
      Paint()..color = Colors.white,
    );

    // Right Tree 1
    canvas.drawCircle(
      Offset(w * 0.74, h * 0.54),
      h * 0.11,
      paint,
    );

    canvas.drawLine(
      Offset(w * 0.74, h * 0.65),
      Offset(w * 0.74, h * 0.77),
      paint,
    );

    // Right Tree 2
    canvas.drawCircle(
      Offset(w * 0.82, h * 0.60),
      h * 0.08,
      paint,
    );

    canvas.drawLine(
      Offset(w * 0.82, h * 0.68),
      Offset(w * 0.82, h * 0.77),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
