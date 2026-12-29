
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'factory_selection_screen.dart';
import 'company_registration_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _machine = TextEditingController();

  bool isLogin = true;
  bool hidePassword = true;
  bool loading = false;

  final supabase = Supabase.instance.client;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _machine.dispose();
    super.dispose();
  }

  void message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(value),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      if (isLogin) {
        final response = await supabase.auth.signInWithPassword(
          email: _email.text.trim(),
          password: _password.text,
        );

        final user = response.user;

        if (user == null) {
          throw Exception('Login failed. Please try again.');
        }

        // Check company membership
        final memberships = await supabase
            .from('company_members')
            .select('company_id')
            .eq('user_id', user.id)
            .limit(1);

        if (!mounted) return;

        if (memberships.isEmpty) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const CompanyRegistrationScreen(),
            ),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const FactorySelectionScreen(),
            ),
          );
        }
      } else {
        final result = await supabase.auth.signUp(
          email: _email.text.trim(),
          password: _password.text,
          data: {
            'operator_name': _name.text.trim(),
            'machine_number': _machine.text.trim(),
          },
        );

        if (!mounted) return;

        if (result.session == null) {
          message(
            'Account created. Please verify your email, then login.',
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const CompanyRegistrationScreen(),
            ),
          );
        }
      }
    } on AuthException catch (e) {
      message(e.message);
    } catch (e) {
      message('Something went wrong: $e');
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }


  Widget inputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool password = false,
    TextInputType keyboard = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: password && hidePassword,
      keyboardType: keyboard,
      validator: validator,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF9AA9BC)),
        prefixIcon: Icon(icon, color: const Color(0xFF42C6F5)),
        suffixIcon: password
            ? IconButton(
          icon: Icon(
            hidePassword
                ? Icons.visibility_off
                : Icons.visibility,
            color: Colors.white54,
          ),
          onPressed: () {
            setState(() => hidePassword = !hidePassword);
          },
        )
            : null,
        filled: true,
        fillColor: const Color(0xFF182A40),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: Color(0xFF30445D)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: Color(0xFF42C6F5),
            width: 1.5,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF0B1728);
    const accent = Color(0xFF42C6F5);

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      color: const Color(0xFF173650),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: accent.withOpacity(0.5),
                      ),
                    ),
                    child: const Icon(
                      Icons.factory_rounded,
                      color: accent,
                      size: 46,
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Text(
                    'PRODVISION',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'SMART FACTORY MANAGEMENT',
                    style: TextStyle(
                      color: accent,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),

                  const SizedBox(height: 34),

                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF112238),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: const Color(0xFF29425D),
                      ),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isLogin ? 'Welcome Back!' : 'Create Account',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 7),

                          Text(
                            isLogin
                                ? 'Sign in to your production workspace.'
                                : 'Register to get started with PRODVISION.',
                            style: const TextStyle(
                              color: Color(0xFF9AA9BC),
                              fontSize: 13,
                            ),
                          ),

                          const SizedBox(height: 25),

                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: background,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: modeButton('Login', true),
                                ),
                                Expanded(
                                  child: modeButton('Sign Up', false),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 23),

                          if (!isLogin) ...[
                            inputField(
                              controller: _name,
                              label: 'Operator Name',
                              icon: Icons.person_outline,
                              validator: (v) =>
                              v == null || v.trim().isEmpty
                                  ? 'Enter operator name'
                                  : null,
                            ),
                            const SizedBox(height: 15),
                          ],

                          inputField(
                            controller: _email,
                            label: 'Email Address',
                            icon: Icons.email_outlined,
                            keyboard: TextInputType.emailAddress,
                            validator: (v) =>
                            v == null ||
                                !RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                                    .hasMatch(v.trim())
                                ? 'Enter valid email'
                                : null,
                          ),

                          const SizedBox(height: 15),

                          inputField(
                            controller: _password,
                            label: 'Password',
                            icon: Icons.lock_outline,
                            password: true,
                            validator: (v) =>
                            v == null || v.length < 6
                                ? 'Minimum 6 characters required'
                                : null,
                          ),

                          if (!isLogin) ...[
                            const SizedBox(height: 15),
                            inputField(
                              controller: _machine,
                              label: 'Machine Number',
                              icon: Icons.precision_manufacturing_outlined,
                              validator: (v) =>
                              v == null || v.trim().isEmpty
                                  ? 'Enter machine number'
                                  : null,
                            ),
                          ],

                          const SizedBox(height: 24),

                          SizedBox(
                            width: double.infinity,
                            height: 53,
                            child: ElevatedButton(
                              onPressed: loading ? null : submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: accent,
                                foregroundColor: background,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(13),
                                ),
                              ),
                              child: loading
                                  ? const CircularProgressIndicator(
                                color: background,
                              )
                                  : Row(
                                mainAxisAlignment:
                                MainAxisAlignment.center,
                                children: [
                                  Text(
                                    isLogin
                                        ? 'LOGIN'
                                        : 'CREATE ACCOUNT',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Icon(Icons.arrow_forward),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.shield_outlined,
                        color: accent,
                        size: 16,
                      ),
                      SizedBox(width: 7),
                      Text(
                        'SECURE FACTORY OPERATIONS PLATFORM',
                        style: TextStyle(
                          color: Color(0xFF8293A8),
                          fontSize: 10,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget modeButton(String title, bool loginMode) {
    final selected = isLogin == loginMode;

    return GestureDetector(
      onTap: () {
        setState(() {
          isLogin = loginMode;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF42C6F5)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected
                ? const Color(0xFF0B1728)
                : Colors.white70,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
