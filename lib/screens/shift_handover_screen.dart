import 'package:flutter/material.dart';
import '../handover_data.dart';
import '../machine_data.dart';

class ShiftHandoverScreen extends StatefulWidget {
  final String factoryId;

  const ShiftHandoverScreen({
    super.key,
    this.factoryId = "F-01",
  });

  @override
  State<ShiftHandoverScreen> createState() =>
      _ShiftHandoverScreenState();
}

class _ShiftHandoverScreenState
    extends State<ShiftHandoverScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController operatorController =
  TextEditingController();

  final TextEditingController targetController =
  TextEditingController();

  final TextEditingController productionController =
  TextEditingController();

  final TextEditingController rejectController =
  TextEditingController();

  final TextEditingController downtimeController =
  TextEditingController();

  final TextEditingController reasonController =
  TextEditingController();

  final TextEditingController remarksController =
  TextEditingController();

  String selectedMachine = "M-01";
  String selectedLine = "L-01";
  String selectedShift = "Day";

  @override
  void dispose() {
    operatorController.dispose();
    targetController.dispose();
    productionController.dispose();
    rejectController.dispose();
    downtimeController.dispose();
    reasonController.dispose();
    remarksController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final factoryMachines =
    MachineData.getMachinesByFactory(
      widget.factoryId,
    );

    // Get unique lines
    final List<String> lines = factoryMachines
        .map(
          (machine) =>
      machine["line"]?.toString() ?? "L-01",
    )
        .toSet()
        .toList();

    // Get machines of selected line
    final List<String> machines = factoryMachines
        .where(
          (machine) =>
      machine["line"] == selectedLine,
    )
        .map(
          (machine) =>
      machine["machine"]?.toString() ?? "",
    )
        .toList();

    // Safety: selected line
    if (lines.isNotEmpty &&
        !lines.contains(selectedLine)) {
      selectedLine = lines.first;
    }

    // Safety: selected machine
    if (machines.isNotEmpty &&
        !machines.contains(selectedMachine)) {
      selectedMachine = machines.first;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Shift Handover"),
        centerTitle: true,
      ),

      body: Form(
        key: _formKey,

        child: ListView(
          padding: const EdgeInsets.all(16),

          children: [
            // =====================================
            // FACTORY HEADER
            // =====================================

            Card(
              elevation: 3,

              shape: RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(15),
              ),

              child: ListTile(
                leading: Container(
                  width: 48,
                  height: 48,

                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius:
                    BorderRadius.circular(12),
                  ),

                  child: const Icon(
                    Icons.factory,
                    color: Colors.blue,
                  ),
                ),

                title: const Text(
                  "Factory",
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),

                subtitle: Text(
                  widget.factoryId,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "Shift Handover Entry",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            // =====================================
            // OPERATOR
            // =====================================

            TextFormField(
              controller: operatorController,

              textCapitalization:
              TextCapitalization.words,

              decoration: const InputDecoration(
                labelText: "Operator Name",
                hintText: "Enter operator name",
                border: OutlineInputBorder(),
                prefixIcon: Icon(
                  Icons.person,
                ),
              ),

              validator: (value) {
                if (value == null ||
                    value.trim().isEmpty) {
                  return "Please enter operator name";
                }

                return null;
              },
            ),

            const SizedBox(height: 15),

            // =====================================
            // PRODUCTION LINE
            // =====================================

            DropdownButtonFormField<String>(
              value: lines.contains(selectedLine)
                  ? selectedLine
                  : null,

              decoration: const InputDecoration(
                labelText: "Production Line",
                border: OutlineInputBorder(),
                prefixIcon: Icon(
                  Icons.conveyor_belt,
                ),
              ),

              items: lines.map(
                    (line) {
                  return DropdownMenuItem(
                    value: line,
                    child: Text(line),
                  );
                },
              ).toList(),

              onChanged: (value) {
                if (value == null) {
                  return;
                }

                final lineMachines =
                factoryMachines
                    .where(
                      (machine) =>
                  machine["line"] ==
                      value,
                )
                    .map(
                      (machine) =>
                      machine["machine"]
                          .toString(),
                )
                    .toList();

                setState(() {
                  selectedLine = value;

                  if (lineMachines.isNotEmpty) {
                    selectedMachine =
                        lineMachines.first;
                  }
                });
              },
            ),

            const SizedBox(height: 15),

            // =====================================
            // MACHINE
            // =====================================

            DropdownButtonFormField<String>(
              value: machines.contains(
                selectedMachine,
              )
                  ? selectedMachine
                  : null,

              decoration: const InputDecoration(
                labelText: "Machine",
                border: OutlineInputBorder(),
                prefixIcon: Icon(
                  Icons.precision_manufacturing,
                ),
              ),

              items: machines.map(
                    (machine) {
                  return DropdownMenuItem(
                    value: machine,
                    child: Text(machine),
                  );
                },
              ).toList(),

              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedMachine = value;
                  });
                }
              },
            ),

            const SizedBox(height: 15),

            // =====================================
            // SHIFT
            // =====================================

            DropdownButtonFormField<String>(
              value: selectedShift,

              decoration: const InputDecoration(
                labelText: "Shift",
                border: OutlineInputBorder(),
                prefixIcon: Icon(
                  Icons.access_time,
                ),
              ),

              items: const [
                DropdownMenuItem(
                  value: "Day",
                  child: Text("Day Shift"),
                ),
                DropdownMenuItem(
                  value: "Night",
                  child: Text("Night Shift"),
                ),
              ],

              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedShift = value;
                  });
                }
              },
            ),

            const SizedBox(height: 15),

            // =====================================
            // TARGET
            // =====================================

            TextFormField(
              controller: targetController,
              keyboardType:
              TextInputType.number,

              decoration: const InputDecoration(
                labelText: "Target",
                hintText: "Enter target quantity",
                border: OutlineInputBorder(),
                prefixIcon: Icon(
                  Icons.flag,
                ),
              ),

              validator: (value) {
                if (value == null ||
                    value.trim().isEmpty) {
                  return "Please enter target";
                }

                return null;
              },
            ),

            const SizedBox(height: 15),

            // =====================================
            // PRODUCTION
            // =====================================

            TextFormField(
              controller: productionController,
              keyboardType:
              TextInputType.number,

              decoration: const InputDecoration(
                labelText: "Production",
                hintText:
                "Enter production quantity",
                border: OutlineInputBorder(),
                prefixIcon: Icon(
                  Icons.production_quantity_limits,
                ),
              ),

              validator: (value) {
                if (value == null ||
                    value.trim().isEmpty) {
                  return "Please enter production";
                }

                return null;
              },
            ),

            const SizedBox(height: 15),

            // =====================================
            // REJECT
            // =====================================

            TextFormField(
              controller: rejectController,
              keyboardType:
              TextInputType.number,

              decoration: const InputDecoration(
                labelText: "Reject",
                hintText:
                "Enter reject quantity",
                border: OutlineInputBorder(),
                prefixIcon: Icon(
                  Icons.cancel,
                ),
              ),

              validator: (value) {
                if (value == null ||
                    value.trim().isEmpty) {
                  return "Please enter reject";
                }

                return null;
              },
            ),

            const SizedBox(height: 15),

            // =====================================
            // DOWNTIME
            // =====================================

            TextFormField(
              controller: downtimeController,

              decoration: const InputDecoration(
                labelText: "Downtime",
                hintText: "Example: 2 hrs",
                border: OutlineInputBorder(),
                prefixIcon: Icon(
                  Icons.timer_off,
                ),
              ),

              validator: (value) {
                if (value == null ||
                    value.trim().isEmpty) {
                  return "Please enter downtime";
                }

                return null;
              },
            ),

            const SizedBox(height: 15),

            // =====================================
            // DOWNTIME REASON
            // =====================================

            TextFormField(
              controller: reasonController,

              decoration: const InputDecoration(
                labelText: "Downtime Reason",
                hintText:
                "Example: Sensor Problem",
                border: OutlineInputBorder(),
                prefixIcon: Icon(
                  Icons.warning_amber,
                ),
              ),

              validator: (value) {
                if (value == null ||
                    value.trim().isEmpty) {
                  return "Please enter downtime reason";
                }

                return null;
              },
            ),

            const SizedBox(height: 15),

            // =====================================
            // REMARKS
            // =====================================

            TextFormField(
              controller: remarksController,
              maxLines: 4,

              decoration: const InputDecoration(
                labelText: "Remarks",
                hintText:
                "Enter shift remarks",
                border: OutlineInputBorder(),
                prefixIcon: Icon(
                  Icons.notes,
                ),
              ),
            ),

            const SizedBox(height: 25),

            // =====================================
            // SUBMIT
            // =====================================

            SizedBox(
              width: double.infinity,
              height: 55,

              child: ElevatedButton.icon(
                icon: const Icon(
                  Icons.save,
                ),

                label: const Text(
                  "Submit Handover",
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                onPressed: _submitHandover,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =============================================
  // SUBMIT HANDOVER
  // =============================================

  void _submitHandover() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final int production =
        int.tryParse(
          productionController.text.trim(),
        ) ??
            0;

    final int reject =
        int.tryParse(
          rejectController.text.trim(),
        ) ??
            0;

    final int target =
        int.tryParse(
          targetController.text.trim(),
        ) ??
            0;

    final int goodProduction =
        production - reject;

    final double achievement =
    target == 0
        ? 0
        : (production / target) * 100;

    final String dateTime =
    DateTime.now().toString().substring(
      0,
      16,
    );

    HandoverData.addHandover(
      factoryId: widget.factoryId,
      line: selectedLine,
      machine: selectedMachine,
      operator: operatorController.text.trim(),
      shift: selectedShift,
      target: "$target pcs",
      production: "$production pcs",
      reject: "$reject pcs",
      goodProduction: "$goodProduction pcs",
      achievement:
      "${achievement.toStringAsFixed(1)}%",
      downtime:
      downtimeController.text.trim(),
      reason:
      reasonController.text.trim(),
      remarks:
      remarksController.text.trim().isEmpty
          ? "No remarks"
          : remarksController.text.trim(),
      dateTime: dateTime,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Shift handover saved successfully",
        ),
      ),
    );

    productionController.clear();
    rejectController.clear();
    targetController.clear();
    downtimeController.clear();
    reasonController.clear();
    remarksController.clear();
    operatorController.clear();

    setState(() {
      selectedShift = "Day";
    });
  }
}