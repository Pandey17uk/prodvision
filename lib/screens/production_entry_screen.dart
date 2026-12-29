
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProductionEntryScreen extends StatefulWidget {
  final String factoryId;
  final String factoryName;

  const ProductionEntryScreen({
    super.key,
    required this.factoryId,
    required this.factoryName,
  });

  @override
  State<ProductionEntryScreen> createState() =>
      _ProductionEntryScreenState();
}

class _ProductionEntryScreenState
    extends State<ProductionEntryScreen> {
  final supabase = Supabase.instance.client;
  final formKey = GlobalKey<FormState>();

  final targetController = TextEditingController();
  final actualController = TextEditingController();
  final rejectedController = TextEditingController();
  final remarksController = TextEditingController();

  List<Map<String, dynamic>> lines = [];
  List<Map<String, dynamic>> machines = [];
  List<Map<String, dynamic>> shifts = [];

  String? companyId;
  String? selectedLine;
  String? selectedMachine;
  String? selectedShift;

  DateTime productionDate = DateTime.now();

  bool loading = true;
  bool saving = false;

  int get goodQuantity {
    final actual = int.tryParse(actualController.text) ?? 0;
    final rejected = int.tryParse(rejectedController.text) ?? 0;
    return actual - rejected;
  }

  @override
  void initState() {
    super.initState();
    loadSetup();
  }

  @override
  void dispose() {
    targetController.dispose();
    actualController.dispose();
    rejectedController.dispose();
    remarksController.dispose();
    super.dispose();
  }

  Future<void> loadSetup() async {
    try {
      final factory = await supabase
          .from('factories')
          .select('company_id')
          .eq('id', widget.factoryId)
          .single();

      companyId = factory['company_id'].toString();

      final lineResult = await supabase
          .from('production_lines')
          .select('id, line_code, name')
          .eq('factory_id', widget.factoryId)
          .eq('is_active', true)
          .order('name');

      final shiftResult = await supabase
          .from('shifts')
          .select('id, shift_code, name, start_time, end_time')
          .eq('factory_id', widget.factoryId)
          .eq('is_active', true)
          .order('name');

      if (!mounted) return;

      setState(() {
        lines = List<Map<String, dynamic>>.from(lineResult);
        shifts = List<Map<String, dynamic>>.from(shiftResult);
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      showMessage('Setup loading failed: $e');
    }
  }

  Future<void> loadMachines(String lineId) async {
    setState(() {
      selectedMachine = null;
      machines = [];
    });

    try {
      final result = await supabase
          .from('machines')
          .select('id, machine_code, name')
          .eq('factory_id', widget.factoryId)
          .eq('production_line_id', lineId)
          .eq('is_active', true)
          .order('name');

      if (!mounted) return;

      setState(() {
        machines = List<Map<String, dynamic>>.from(result);
      });
    } catch (e) {
      showMessage('Machine loading failed: $e');
    }
  }

  Future<void> saveProduction() async {
    if (!formKey.currentState!.validate()) return;

    final user = supabase.auth.currentUser;

    if (user == null) {
      showMessage('Please login again.');
      return;
    }

    if (companyId == null ||
        selectedLine == null ||
        selectedMachine == null ||
        selectedShift == null) {
      showMessage('Please select all required options.');
      return;
    }

    final target = int.parse(targetController.text.trim());
    final actual = int.parse(actualController.text.trim());
    final rejected = int.parse(rejectedController.text.trim());

    if (rejected > actual) {
      showMessage('Rejected quantity cannot exceed actual quantity.');
      return;
    }

    setState(() => saving = true);

    try {
      await supabase.from('production_records').insert({
        'company_id': companyId,
        'factory_id': widget.factoryId,
        'production_line_id': selectedLine,
        'machine_id': selectedMachine,
        'shift_id': selectedShift,
        'production_date':
        '${productionDate.year.toString().padLeft(4, '0')}-'
            '${productionDate.month.toString().padLeft(2, '0')}-'
            '${productionDate.day.toString().padLeft(2, '0')}',
        'target_qty': target,
        'actual_qty': actual,
        'rejected_qty': rejected,
        'good_qty': actual - rejected,
        'remarks': remarksController.text.trim(),
        'recorded_by': user.id,
      });

      if (!mounted) return;

      showMessage('Production saved successfully!');

      targetController.clear();
      actualController.clear();
      rejectedController.clear();
      remarksController.clear();

      setState(() {
        selectedLine = null;
        selectedMachine = null;
        selectedShift = null;
        machines = [];
      });
    } catch (e) {
      if (!mounted) return;
      showMessage('Production save failed: $e');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget numberField(
      String label,
      TextEditingController controller,
      ) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        final number = int.tryParse(value?.trim() ?? '');
        if (number == null || number < 0) {
          return 'Enter a valid quantity';
        }
        return null;
      },
      onChanged: (_) => setState(() {}),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Production Entry'),
        backgroundColor: const Color(0xFF10213D),
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.factory,
                  color: Colors.blue,
                ),
                title: Text(widget.factoryName),
                subtitle: const Text('Selected Factory'),
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'Production Details',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 14),

            DropdownButtonFormField<String>(
              value: selectedLine,
              decoration: const InputDecoration(
                labelText: 'Production Line',
                border: OutlineInputBorder(),
              ),
              items: lines.map((line) {
                return DropdownMenuItem<String>(
                  value: line['id'].toString(),
                  child: Text(
                    '${line['line_code']} - ${line['name']}',
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => selectedLine = value);
                if (value != null) loadMachines(value);
              },
              validator: (value) =>
              value == null ? 'Select production line' : null,
            ),

            const SizedBox(height: 14),

            DropdownButtonFormField<String>(
              value: selectedMachine,
              decoration: const InputDecoration(
                labelText: 'Machine',
                border: OutlineInputBorder(),
              ),
              items: machines.map((machine) {
                return DropdownMenuItem<String>(
                  value: machine['id'].toString(),
                  child: Text(
                    '${machine['machine_code']} - ${machine['name']}',
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => selectedMachine = value);
              },
              validator: (value) =>
              value == null ? 'Select machine' : null,
            ),

            const SizedBox(height: 14),

            DropdownButtonFormField<String>(
              value: selectedShift,
              decoration: const InputDecoration(
                labelText: 'Shift',
                border: OutlineInputBorder(),
              ),
              items: shifts.map((shift) {
                return DropdownMenuItem<String>(
                  value: shift['id'].toString(),
                  child: Text(
                    '${shift['name']} '
                        '(${shift['start_time']} - ${shift['end_time']})',
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => selectedShift = value);
              },
              validator: (value) =>
              value == null ? 'Select shift' : null,
            ),

            const SizedBox(height: 14),

            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Production Date'),
              subtitle: Text(
                '${productionDate.day}/'
                    '${productionDate.month}/'
                    '${productionDate.year}',
              ),
              trailing: const Icon(Icons.calendar_month),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: productionDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );

                if (date != null) {
                  setState(() => productionDate = date);
                }
              },
            ),

            const Divider(height: 28),

            const Text(
              'Production Quantity',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 14),

            numberField('Target Quantity', targetController),

            const SizedBox(height: 14),

            numberField('Actual Quantity', actualController),

            const SizedBox(height: 14),

            numberField('Rejected Quantity', rejectedController),

            const SizedBox(height: 14),

            Card(
              color: Colors.green.withOpacity(0.08),
              child: ListTile(
                leading: const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                ),
                title: const Text('Good Production'),
                trailing: Text(
                  goodQuantity >= 0 ? '$goodQuantity pcs' : 'Invalid',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                    fontSize: 18,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),

            TextFormField(
              controller: remarksController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Remarks (Optional)',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: saving ? null : saveProduction,
                icon: saving
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(Icons.save),
                label: Text(
                  saving ? 'Saving...' : 'Save Production',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
