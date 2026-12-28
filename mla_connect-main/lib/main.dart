import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mla_connect_/email%20verification/verify_contact_screen.dart';
import 'package:mla_connect_/forgot%20password/forget_password.dart';
import 'package:mla_connect_/navigation/main_shell.dart';
import 'package:mla_connect_/providers/auth_provider.dart';
import 'package:mla_connect_/providers/complaint_provider.dart';
import 'package:mla_connect_/providers/dashboard_provider.dart';
import 'package:mla_connect_/providers/event_provider.dart';
import 'package:mla_connect_/providers/mla_provider.dart';
import 'package:mla_connect_/providers/notification_provider.dart';
import 'package:mla_connect_/providers/scheme_provider.dart';
import 'package:mla_connect_/services/api_client.dart';
import 'package:mla_connect_/splash%20screen/splash_screen.dart';
import 'package:provider/provider.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiClient.instance.init();
  runApp(const NagarSevaApp());
}

// ---------------- MAIN APPLICATION ----------------

class NagarSevaApp extends StatelessWidget {
  const NagarSevaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTheme = ThemeData(
      useMaterial3: true,
      colorSchemeSeed: navy,
    );
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => ComplaintProvider()),
        ChangeNotifierProvider(create: (_) => SchemeProvider()),
        ChangeNotifierProvider(create: (_) => EventProvider()),
        ChangeNotifierProvider(create: (_) => MlaProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'NagarSeva',
        theme: baseTheme.copyWith(
          textTheme: GoogleFonts.poppinsTextTheme(baseTheme.textTheme),
          primaryTextTheme:
              GoogleFonts.poppinsTextTheme(baseTheme.primaryTextTheme),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}

// ---------------- COLORS ----------------

const Color navy = Color(0xFF00496B);
const Color lightPurple = Color(0xFFF0F0FC);
const Color borderColor = Color(0xFFD0D0DC);

// ---------------- LOGIN SCREEN ----------------

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool showPassword = false;
  bool otpMode = false;
  bool isLoading = false;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final mobileController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    mobileController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _goToMainShell() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: MainShell.routeName),
        builder: (context) => const MainShell(),
      ),
    );
  }

  Future<void> _handlePasswordSignIn() async {
    final identifier = emailController.text.trim();
    final password = passwordController.text;

    if (identifier.isEmpty || password.isEmpty) {
      showMessage('Please enter your mobile/email and password');
      return;
    }

    setState(() => isLoading = true);
    final auth = context.read<AuthProvider>();
    final ok = await auth.login(identifier: identifier, password: password);
    if (!mounted) return;
    setState(() => isLoading = false);
    if (ok) {
      _goToMainShell();
    } else {
      showMessage(auth.errorMessage ?? 'Sign in failed');
    }
  }

  Future<void> _handleSendOtp() async {
    final mobile = mobileController.text.trim();
    if (mobile.isEmpty) {
      showMessage('Please enter your registered mobile number');
      return;
    }

    setState(() => isLoading = true);
    final auth = context.read<AuthProvider>();
    final res = await auth.sendOtp(
      contact: mobile,
      channel: 'sms',
      purpose: 'login',
    );
    if (!mounted) return;
    setState(() => isLoading = false);
    if (res != null) {
      final devOtp = res['devOtp'];
      showMessage(
        devOtp != null
            ? 'OTP sent to $mobile (Dev OTP: $devOtp)'
            : 'OTP sent to $mobile',
      );
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VerifyContactScreen(
            initialChannel: VerificationChannel.sms,
            contact: mobile,
            maskedPhone: mobile,
            purpose: 'login',
          ),
        ),
      );
    } else {
      showMessage(auth.errorMessage ?? 'Unable to send OTP');
    }
  }

  Future<void> _handlePasskeySignIn() async {
    final identifier = emailController.text.trim().isNotEmpty
        ? emailController.text.trim()
        : mobileController.text.trim();

    if (identifier.isEmpty) {
      showMessage('Please enter your mobile number or email for passkey sign-in');
      return;
    }

    setState(() => isLoading = true);
    final auth = context.read<AuthProvider>();
    final ok = await auth.verifyPasskey(identifier: identifier);
    if (!mounted) return;
    setState(() => isLoading = false);
    if (ok) {
      _goToMainShell();
    } else {
      showMessage(auth.errorMessage ?? 'Passkey verification failed');
    }
  }

  Widget tab(String label, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: selected ? navy : Colors.black87,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const AppHeader(
                title: 'Your ward,\none tap away',
                subtitle:
                    'Sign in to report public grievances, track municipal updates, and manage your citizen profile.',
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // PASSWORD / OTP SELECTOR
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: lightPurple,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(color: borderColor),
                            ),
                            child: Row(
                              children: [
                                tab('Password', !otpMode,
                                    () => setState(() => otpMode = false)),
                                tab('Mobile OTP', otpMode,
                                    () => setState(() => otpMode = true)),
                              ],
                            ),
                          ),

                          const SizedBox(height: 25),

                          if (!otpMode) ...[
                            const FieldLabel('Mobile number or email'),
                            CustomField(
                              controller: emailController,
                              hint: 'Enter registered mobile or email',
                              icon: Icons.person,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 5),
                            const Text(
                              'Example: +91 98201 44120 or ananya@ward12.in',
                              style:
                                  TextStyle(fontSize: 13, color: Colors.grey),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                const FieldLabel('Password'),
                                GestureDetector(
                                  onTap: () =>
                                      Navigator.push(context, MaterialPageRoute(builder: (context)=>ForgotPasswordScreen())),
                                  child: const Text(
                                    'Forgot password?',
                                    style:
                                        TextStyle(color: navy, fontSize: 13.5),
                                  ),
                                ),
                              ],
                            ),
                            CustomField(
                              controller: passwordController,
                              hint: 'Enter your password',
                              icon: Icons.lock,
                              obscure: !showPassword,
                              suffix: IconButton(
                                onPressed: () => setState(
                                    () => showPassword = !showPassword),
                                icon: Icon(
                                  showPassword
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            PrimaryButton(
                              text: isLoading ? 'Signing in...' : 'Sign in',
                              onPressed: isLoading ? () {} : _handlePasswordSignIn,
                            ),
                          ] else ...[
                            const FieldLabel('Registered mobile number'),
                            CustomField(
                              controller: mobileController,
                              hint: '+91 98201 44120',
                              icon: Icons.phone_android,
                              keyboardType: TextInputType.phone,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'We will send a 6-digit verification code via SMS',
                              style:
                                  TextStyle(fontSize: 13, color: Colors.grey),
                            ),
                            const SizedBox(height: 18),
                            PrimaryButton(
                              text: isLoading
                                  ? 'Sending OTP...'
                                  : 'Send 6-digit OTP',
                              onPressed: isLoading ? () {} : _handleSendOtp,
                            ),
                          ],

                          const SizedBox(height: 20),

                          const Row(
                            children: [
                              Expanded(child: Divider()),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                child: Text('or'),
                              ),
                              Expanded(child: Divider()),
                            ],
                          ),

                          const SizedBox(height: 18),

                          // PASSKEY BUTTON
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: isLoading ? null : _handlePasskeySignIn,
                              icon: const Icon(Icons.fingerprint),
                              label: const Text('Sign in with passkey'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFDDD5FF),
                                foregroundColor: const Color(0xFF55516E),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 15),
                                elevation: 0,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    const Text(
                      'New to NagarSeva in your ward?',
                      style: TextStyle(color: Colors.grey),
                    ),

                    const SizedBox(height: 12),

                    OutlinedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const RegisterScreen(),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 52),
                        foregroundColor: navy,
                        side: const BorderSide(color: borderColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text(
                        'Create citizen account',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),

                    const SizedBox(height: 18),

                    const FooterText(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- REGISTRATION SCREEN ----------------

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool showPassword = false;
  bool agree = true;
  bool isSubmitting = false;

  String? selectedWard;

  final nameController = TextEditingController();
  final mobileController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> submit() async {
    if (nameController.text.trim().isEmpty ||
        mobileController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty ||
        selectedWard == null) {
      showMessage('Please fill all the fields');
      return;
    }
    if (!agree) {
      showMessage('Please accept the terms');
      return;
    }
    if (passwordController.text.length < 8) {
      showMessage('Password must have at least 8 characters');
      return;
    }

    setState(() => isSubmitting = true);
    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      fullName: nameController.text.trim(),
      mobile: mobileController.text.trim(),
      email: emailController.text.trim(),
      ward: selectedWard!,
      password: passwordController.text,
      acceptedTerms: agree,
    );
    if (!mounted) return;
    setState(() => isSubmitting = false);
    if (ok) {
      showMessage('Registration submitted successfully');
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          settings: const RouteSettings(name: MainShell.routeName),
          builder: (_) => const MainShell(),
        ),
        (route) => false,
      );
    } else {
      showMessage(auth.errorMessage ?? 'Registration failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const AppHeader(
                title: 'Join your ward\non NagarSeva',
                subtitle:
                    'Create your citizen account to file grievances, verify updates, and stay connected with local services.',
                backButton: true,
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const FieldLabel('Full name'),
                          CustomField(
                            controller: nameController,
                            hint: 'e.g. Ananya Deshmukh',
                            icon: Icons.person,
                          ),
                          const SizedBox(height: 20),
                          const FieldLabel('Mobile number'),
                          CustomField(
                            controller: mobileController,
                            hint: '+91 98201 44120',
                            icon: Icons.phone_android,
                            keyboardType: TextInputType.phone,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Used for 6-digit OTP verification and grievance alerts',
                            style: TextStyle(fontSize: 13, color: Colors.grey),
                          ),
                          const SizedBox(height: 20),
                          const FieldLabel('Email address'),
                          CustomField(
                            controller: emailController,
                            hint: 'ananya@ward12.in',
                            icon: Icons.email,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 20),
                          const FieldLabel('Ward or locality'),
                          DropdownButtonFormField<String>(
                            value: selectedWard,
                            isExpanded: true,
                            decoration: InputDecoration(
                              hintText: 'Select your ward',
                              prefixIcon:
                                  const Icon(Icons.location_on_outlined),
                              filled: true,
                              fillColor: lightPurple,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide:
                                    const BorderSide(color: borderColor),
                              ),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'Ward 12 - Shivaji Nagar',
                                child: Text('Ward 12 - Shivaji Nagar'),
                              ),
                              DropdownMenuItem(
                                value: 'Ward 13',
                                child: Text('Ward 13'),
                              ),
                              DropdownMenuItem(
                                value: 'Ward 14',
                                child: Text('Ward 14'),
                              ),
                              DropdownMenuItem(
                                value: 'Ward 15',
                                child: Text('Ward 15'),
                              ),
                            ],
                            onChanged: (value) =>
                                setState(() => selectedWard = value),
                          ),
                          const SizedBox(height: 20),
                          const FieldLabel('Create password'),
                          CustomField(
                            controller: passwordController,
                            hint: 'At least 8 characters',
                            icon: Icons.lock,
                            obscure: !showPassword,
                            suffix: IconButton(
                              onPressed: () =>
                                  setState(() => showPassword = !showPassword),
                              icon: Icon(
                                showPassword
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Include a letter and a number for stronger security',
                            style: TextStyle(fontSize: 13, color: Colors.grey),
                          ),
                          const SizedBox(height: 20),

                          // TERMS AND CONDITIONS
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Checkbox(
                                value: agree,
                                activeColor: navy,
                                onChanged: (value) =>
                                    setState(() => agree = value ?? false),
                              ),
                              const Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(top: 12),
                                  child: Text(
                                    'I agree to the NagarSeva Citizen Terms and Municipal Privacy Policy.',
                                    style: TextStyle(fontSize: 13.5),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 15),

                          PrimaryButton(
                            text: isSubmitting
                                ? 'Creating account...'
                                : 'Create citizen account',
                            onPressed: isSubmitting ? () {} : submit,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    const Text(
                      'Already registered with NagarSeva?',
                      style: TextStyle(color: Colors.grey),
                    ),

                    const SizedBox(height: 12),

                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 52),
                        foregroundColor: navy,
                        side: const BorderSide(color: borderColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text(
                        'Sign in instead',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),

                    const SizedBox(height: 18),

                    const FooterText(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- REUSABLE HEADER ----------------

class AppHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool backButton;

  const AppHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.backButton = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 25, 22, 28),
      decoration: const BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(5),
          bottomRight: Radius.circular(5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFF00618A),
                child: IconButton(
                  tooltip: backButton ? 'Back' : null,
                  onPressed: () {
                    if (backButton) Navigator.pop(context);
                  },
                  icon: Icon(
                    backButton ? Icons.arrow_back : Icons.account_balance,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NagarSeva',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Smart Local Body Portal',
                      style: TextStyle(
                        color: Color(0xFFB7D6E9),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF00618A),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.verified_user_outlined,
                        color: Colors.white, size: 12),
                    SizedBox(width: 5),
                    Text(
                      'Citizen',
                      style: TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 23),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontFamily: 'serif',
              fontSize: 29,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(
              color: Color(0xFFB7D6E9),
              fontSize: 13.5,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------- REUSABLE TEXT FIELD ----------------

class CustomField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final Widget? suffix;
  final TextInputType? keyboardType;

  const CustomField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.suffix,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13.5, color: Colors.black54),
        prefixIcon: Icon(icon, size: 19),
        suffixIcon: suffix,
        filled: true,
        fillColor: lightPurple,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: navy, width: 1.5),
        ),
      ),
    );
  }
}

// ---------------- FIELD LABEL ----------------

class FieldLabel extends StatelessWidget {
  final String text;

  const FieldLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }
}

// ---------------- PRIMARY BUTTON ----------------

class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 43,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ),
    );
  }
}

// ---------------- FOOTER ----------------

class FooterText extends StatelessWidget {
  const FooterText({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.security, size: 12, color: Colors.grey),
        SizedBox(width: 5),
        Text(
          'Encrypted citizen session • Two-factor ready',
          style: TextStyle(color: Colors.grey, fontSize: 12),
        ),
      ],
    );
  }
}