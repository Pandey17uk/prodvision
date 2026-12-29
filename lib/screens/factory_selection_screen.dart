
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'dashboard_screen.dart';
import 'factory_registration_screen.dart';

class FactorySelectionScreen extends StatefulWidget {
  const FactorySelectionScreen({super.key});

  @override
  State<FactorySelectionScreen> createState() =>
      _FactorySelectionScreenState();
}

class _FactorySelectionScreenState
    extends State<FactorySelectionScreen> {
  final supabase = Supabase.instance.client;

  List<Map<String, dynamic>> factories = [];
  bool loading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadFactories();
  }

  Future<void> loadFactories() async {
    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      final result = await supabase
          .from('factories')
          .select(
        'id, company_id, factory_code, name, address, city, state, country',
      )
          .eq('is_active', true)
          .order('name');

      if (!mounted) return;

      setState(() {
        factories = List<Map<String, dynamic>>.from(result);
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        loading = false;
      });
    }
  }

  Future<void> openFactoryRegistration() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const FactoryRegistrationScreen(),
      ),
    );

    if (mounted) {
      loadFactories();
    }
  }

  String factoryLocation(Map<String, dynamic> factory) {
    final parts = [
      factory['address'],
      factory['city'],
      factory['state'],
      factory['country'],
    ];

    return parts
        .where((value) =>
    value != null && value.toString().trim().isNotEmpty)
        .map((value) => value.toString().trim())
        .join(', ');
  }

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF42C6F5);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Factory'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: loadFactories,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh factories',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: openFactoryRegistration,
        icon: const Icon(Icons.add),
        label: const Text('Add Factory'),
        backgroundColor: accent,
        foregroundColor: const Color(0xFF0B1728),
      ),
      body: RefreshIndicator(
        onRefresh: loadFactories,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 10),

            const Icon(
              Icons.factory_rounded,
              size: 70,
              color: Colors.blue,
            ),

            const SizedBox(height: 15),

            const Text(
              'Production Monitoring',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Select a factory to continue',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 15,
              ),
            ),

            const SizedBox(height: 30),

            if (loading)
              const Padding(
                padding: EdgeInsets.all(35),
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            else if (errorMessage != null)
              Center(
                child: Column(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 45,
                    ),
                    const SizedBox(height: 12),
                    const Text('Unable to load factories'),
                    const SizedBox(height: 8),
                    Text(
                      errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: loadFactories,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try Again'),
                    ),
                  ],
                ),
              )
            else if (factories.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 25),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.factory_outlined,
                          size: 55,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'No Factory Found',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Create your first factory to get started.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 15),
                        ElevatedButton.icon(
                          onPressed: openFactoryRegistration,
                          icon: const Icon(Icons.add),
                          label: const Text('Create Factory'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...factories.map((factory) {
                  final location = factoryLocation(factory);

                  return Card(
                    elevation: 4,
                    margin: const EdgeInsets.only(bottom: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: Container(
                        width: 55,
                        height: 55,
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.factory_rounded,
                          color: Colors.blue,
                          size: 30,
                        ),
                      ),
                      title: Text(
                        factory['name']?.toString() ?? 'Unnamed Factory',
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          'Code: ${factory['factory_code']}\n'
                              '${location.isEmpty ? 'Location not provided' : location}',
                        ),
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        size: 18,
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DashboardScreen(
                              factoryId: factory['id'].toString(),
                              factoryName: factory['name'].toString(),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }),
          ],
        ),
      ),
    );
  }
}
