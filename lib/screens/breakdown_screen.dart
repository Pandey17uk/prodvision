import 'package:flutter/material.dart';
import '../breakdown_data.dart';

class BreakdownScreen extends StatefulWidget {
  final String factoryId;

  const BreakdownScreen({
    super.key,
    this.factoryId = "F-01",
  });

  @override
  State<BreakdownScreen> createState() =>
      _BreakdownScreenState();
}

class _BreakdownScreenState extends State<BreakdownScreen> {
  final machineController = TextEditingController();
  final descriptionController = TextEditingController();
  final actionController = TextEditingController();

  String problemType = "Sensor Problem";

  @override
  void dispose() {
    machineController.dispose();
    descriptionController.dispose();
    actionController.dispose();
    super.dispose();
  }

  void _saveBreakdown() {
    final machine =
    machineController.text.trim();

    final description =
    descriptionController.text.trim();

    final action =
    actionController.text.trim();

    if (machine.isEmpty || description.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please enter Machine Number and Problem Description",
          ),
        ),
      );
      return;
    }

    BreakdownData.records.add({
      "factoryId": widget.factoryId,
      "machine": machine,
      "problemType": problemType,
      "description": description,
      "action": action.isEmpty
          ? "No action entered"
          : action,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Breakdown Report Saved Successfully",
        ),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Breakdown Report"),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            // FACTORY
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.factory,
                  color: Colors.blue,
                ),
                title: const Text(
                  "Factory",
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),
                subtitle: Text(
                  widget.factoryId,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: machineController,

              decoration: const InputDecoration(
                labelText: "Machine Number",
                hintText: "Example: M-01",
                border: OutlineInputBorder(),
                prefixIcon: Icon(
                  Icons.precision_manufacturing,
                ),
              ),
            ),

            const SizedBox(height: 15),

            DropdownButtonFormField<String>(
              value: problemType,

              decoration: const InputDecoration(
                labelText: "Problem Type",
                border: OutlineInputBorder(),
                prefixIcon: Icon(
                  Icons.warning_amber,
                ),
              ),

              items: const [
                DropdownMenuItem(
                  value: "Sensor Problem",
                  child: Text("Sensor Problem"),
                ),
                DropdownMenuItem(
                  value: "Motor Problem",
                  child: Text("Motor Problem"),
                ),
                DropdownMenuItem(
                  value: "PLC Problem",
                  child: Text("PLC Problem"),
                ),
                DropdownMenuItem(
                  value: "Conveyor Problem",
                  child: Text("Conveyor Problem"),
                ),
                DropdownMenuItem(
                  value: "Other",
                  child: Text("Other"),
                ),
              ],

              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    problemType = value;
                  });
                }
              },
            ),

            const SizedBox(height: 15),

            TextField(
              controller: descriptionController,
              maxLines: 4,

              decoration: const InputDecoration(
                labelText: "Problem Description",
                hintText:
                "Describe the machine problem",
                border: OutlineInputBorder(),
                prefixIcon: Icon(
                  Icons.description,
                ),
                alignLabelWithHint: true,
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: actionController,
              maxLines: 4,

              decoration: const InputDecoration(
                labelText: "Action Taken",
                hintText:
                "What action was taken?",
                border: OutlineInputBorder(),
                prefixIcon: Icon(
                  Icons.build,
                ),
                alignLabelWithHint: true,
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 52,

              child: ElevatedButton.icon(
                icon: const Icon(
                  Icons.save,
                ),

                label: const Text(
                  "Save Breakdown",
                  style: TextStyle(
                    fontSize: 17,
                  ),
                ),

                onPressed: _saveBreakdown,
              ),
            ),
          ],
        ),
      ),
    );
  }
}