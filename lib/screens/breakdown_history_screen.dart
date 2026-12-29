import 'package:flutter/material.dart';
import '../breakdown_data.dart';

class BreakdownHistoryScreen extends StatefulWidget {
  final String factoryId;

  const BreakdownHistoryScreen({
    super.key,
    this.factoryId = "F-01",
  });

  @override
  State<BreakdownHistoryScreen> createState() =>
      _BreakdownHistoryScreenState();
}

class _BreakdownHistoryScreenState
    extends State<BreakdownHistoryScreen> {
  @override
  Widget build(BuildContext context) {
    final records = BreakdownData.records
        .where(
          (record) =>
      record["factoryId"] == widget.factoryId,
    )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Breakdown History"),
        centerTitle: true,
      ),

      body: records.isEmpty
          ? const Center(
        child: Text(
          "No breakdown records for this factory",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
          ),
        ),
      )
          : Column(
        children: [
          // FACTORY
          Card(
            margin: const EdgeInsets.all(16),
            elevation: 4,

            child: ListTile(
              leading: const Icon(
                Icons.factory,
                color: Colors.blue,
                size: 35,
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

          // TOTAL BREAKDOWNS
          Card(
            margin: const EdgeInsets.symmetric(
              horizontal: 16,
            ),

            elevation: 4,

            child: Padding(
              padding: const EdgeInsets.all(20),

              child: Row(
                mainAxisAlignment:
                MainAxisAlignment.center,

                children: [
                  const Icon(
                    Icons.warning,
                    color: Colors.red,
                    size: 35,
                  ),

                  const SizedBox(width: 15),

                  Column(
                    children: [
                      const Text(
                        "Total Breakdowns",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                      Text(
                        "${records.length}",
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight:
                          FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 15),

          // BREAKDOWN LIST
          Expanded(
            child: ListView.builder(
              padding:
              const EdgeInsets.symmetric(
                horizontal: 16,
              ),

              itemCount: records.length,

              itemBuilder:
                  (context, index) {
                final record =
                records[index];

                return Card(
                  elevation: 4,

                  margin:
                  const EdgeInsets.only(
                    bottom: 12,
                  ),

                  child: ListTile(
                    contentPadding:
                    const EdgeInsets.all(
                      12,
                    ),

                    leading: const Icon(
                      Icons.warning,
                      color: Colors.red,
                      size: 35,
                    ),

                    title: Text(
                      "${record["machine"]} • "
                          "${record["problemType"]}",

                      style:
                      const TextStyle(
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),

                    subtitle: Padding(
                      padding:
                      const EdgeInsets.only(
                        top: 8,
                      ),

                      child: Text(
                        "Problem: "
                            "${record["description"]}\n\n"
                            "Action: "
                            "${record["action"]}",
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
                          record,
                        );
                      },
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

  void _deleteRecord(
      BuildContext context,
      Map<String, String> record,
      ) {
    showDialog(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            "Delete Breakdown?",
          ),

          content: const Text(
            "Are you sure you want to delete "
                "this breakdown record?",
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
                  BreakdownData.records
                      .remove(record);
                });

                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context)
                    .showSnackBar(
                  const SnackBar(
                    content: Text(
                      "Breakdown deleted successfully",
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