import 'package:flutter/material.dart';
import '../handover_data.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  Widget build(BuildContext context) {
    final records = HandoverData.records;

    return Scaffold(
      appBar: AppBar(
        title: const Text("History"),
        centerTitle: true,
      ),

      body: records.isEmpty
          ? const Center(
        child: Text(
          "No handover records yet",
          style: TextStyle(
            fontSize: 18,
          ),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),

        itemCount: records.length,

        itemBuilder: (context, index) {
          final record = records[index];

          return Card(
            elevation: 4,

            margin: const EdgeInsets.only(
              bottom: 12,
            ),

            child: ListTile(
              contentPadding:
              const EdgeInsets.all(12),

              leading: const Icon(
                Icons.history,
                size: 35,
                color: Colors.blue,
              ),

              title: Text(
                "${record["machine"]} • "
                    "${record["shift"]} Shift",

                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),

              subtitle: Padding(
                padding: const EdgeInsets.only(
                  top: 8,
                ),

                child: Text(
                  "Production: "
                      "${record["production"] ?? "0"}\n"
                      "Reject: "
                      "${record["reject"] ?? "0"}\n"
                      "Downtime: "
                      "${record["downtime"] ?? "0"}\n"
                      "Remarks: "
                      "${record["remarks"] ?? "No remarks"}",
                ),
              ),

              trailing: IconButton(
                icon: const Icon(
                  Icons.delete,
                  color: Colors.red,
                ),

                onPressed: () {
                  _deleteRecord(
                    context,
                    index,
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  void _deleteRecord(
      BuildContext context,
      int index,
      ) {
    showDialog(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            "Delete Record?",
          ),

          content: const Text(
            "Are you sure you want to delete "
                "this handover record?",
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },

              child: const Text(
                "Cancel",
              ),
            ),

            ElevatedButton(
              onPressed: () {
                setState(() {
                  HandoverData.records.removeAt(index);
                });

                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context)
                    .showSnackBar(
                  const SnackBar(
                    content: Text(
                      "Record deleted successfully",
                    ),
                  ),
                );
              },

              child: const Text(
                "Delete",
              ),
            ),
          ],
        );
      },
    );
  }
}