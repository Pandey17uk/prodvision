
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'factory_registration_screen.dart';

class FactoryRegistrationScreen extends StatefulWidget {
  const FactoryRegistrationScreen({super.key});

  @override
  State<FactoryRegistrationScreen> createState() =>
      _FactoryRegistrationScreenState();
}

class _FactoryRegistrationScreenState
    extends State<FactoryRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _code = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();

  final supabase = Supabase.instance.client;

  bool loading = false;

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _address.dispose();
    _city.dispose();
    _state.dispose();
    super.dispose();
  }

  Future<void> createFactory() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Please login again.');
      }

      // Get current user's company membership.
      final membership = await supabase
          .from('company_members')
          .select('company_id')
          .eq('user_id', user.id)
          .eq('is_active', true)
          .limit(1)
          .maybeSingle();

      if (membership == null) {
        throw Exception('No company membership found.');
      }

      final companyId = membership['company_id'];

      await supabase.from('factories').insert({
        'company_id': companyId,
        'factory_code': _code.text.trim().toUpperCase(),
        'name': _name.text.trim(),
        'address': _address.text.trim(),
        'city': _city.text.trim(),
        'state': _state.text.trim(),
        'country': 'India',
        'timezone': 'Asia/Kolkata',
        'is_active': true,
      });
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const FactoryRegistrationScreen(),
        ),
      );

      // Temporary success state. Next step will open
      // the database-connected factory selection screen.
      setState(() => loading = false);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Factory creation failed: $e'),
          backgroundColor: Colors.red,
        ),
      );

      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF0B1728);
    const accent = Color(0xFF42C6F5);

    return Scaffold(
      backgroundColor: navy,
      appBar: AppBar(
        title: const Text('Register Factory'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Card(
              color: const Color(0xFF112238),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.factory_rounded,
                        color: accent,
                        size: 45,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Factory Details',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),

                      _field(_name, 'Factory Name'),
                      _field(_code, 'Factory Code'),
                      _field(_address, 'Address'),
                      _field(_city, 'City'),
                      _field(_state, 'State'),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: loading ? null : createFactory,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accent,
                            foregroundColor: navy,
                          ),
                          child: loading
                              ? const CircularProgressIndicator()
                              : const Text(
                            'CREATE FACTORY',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          filled: true,
          fillColor: const Color(0xFF182A40),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Enter $label';
          }
          return null;
        },
      ),
    );
  }
}
