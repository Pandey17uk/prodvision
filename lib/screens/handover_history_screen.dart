import 'package:flutter/material.dart';
import '../handover_data.dart';

class HandoverHistoryScreen extends StatefulWidget {
  final String factoryId;

  const HandoverHistoryScreen({
    super.key,
    this.factoryId = "F-01",
  });

  @override
  State<HandoverHistoryScreen> createState() =>
      _HandoverHistoryScreenState();
}

class _HandoverHistoryScreenState
    extends State<HandoverHistoryScreen> {
  @override
  Widget build(BuildContext context) {
    final handovers = HandoverData.getByFactory(
      widget.factoryId,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text("Handover History"),
        centerTitle: true,
      ),

      body: handovers.isEmpty
          ? const Center(
        child: Text(
          "No handover records found",
          style: TextStyle(
            fontSize: 18,
          ),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: handovers.length,

        itemBuilder: (context, index) {
          final handover = handovers[index];

          return _handoverCard(
            machine:
            handover["machine"] ?? "",
            shift:
            handover["shift"] ?? "",
            production:
            handover["production"] ?? "",
            reject:
            handover["reject"] ?? "",
            downtime:
            handover["downtime"] ?? "",
            reason:
            handover["reason"] ?? "",
            remarks:
            handover["remarks"] ?? "",
          );
        },
      ),
    );
  }

  Widget _handoverCard({
    required String machine,
    required String shift,
    required String production,
    required String reject,
    required String downtime,
    required String reason,
    required String remarks,
  }) {
    return Card(
      elevation: 4,

      margin: const EdgeInsets.only(
        bottom: 16,
      ),

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),

      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,

          children: [
            Row(
              children: [
                const Icon(
                  Icons.assignment,
                  size: 32,
                  color: Colors.blue,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    machine,

                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                Container(
                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),

                  decoration: BoxDecoration(
                    color:
                    Colors.blue.withOpacity(0.1),

                    borderRadius:
                    BorderRadius.circular(20),
                  ),

                  child: Text(
                    "$shift Shift",

                    style: const TextStyle(
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const Divider(height: 25),

            _infoRow(
              "Production",
              production,
              Icons.production_quantity_limits,
            ),

            _infoRow(
              "Reject",
              reject,
              Icons.cancel,
            ),

            _infoRow(
              "Downtime",
              downtime,
              Icons.timer_off,
            ),

            _infoRow(
              "Reason",
              reason,
              Icons.warning_amber,
            ),

            const SizedBox(height: 10),

            const Text(
              "Remarks",

              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              remarks,

              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(
      String title,
      String value,
      IconData icon,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 7,
      ),

      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              title,

              style: const TextStyle(
                color: Colors.grey,
              ),
            ),
          ),

          Text(
            value,

            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}