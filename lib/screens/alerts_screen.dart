import 'package:flutter/material.dart';
import '../dashboard_data.dart';

class AlertsScreen extends StatelessWidget {
  final String factoryId;

  const AlertsScreen({
    super.key,
    this.factoryId = "F-01",
  });

  @override
  Widget build(BuildContext context) {
    final alerts =
    DashboardData.getAlerts(factoryId);

    final critical =
    DashboardData.criticalAlertCount(
      factoryId,
    );

    final high =
    DashboardData.highAlertCount(
      factoryId,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text("Alerts"),
        centerTitle: true,
      ),

      body: alerts.isEmpty
          ? _emptyState()
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ============================
          // ALERT SUMMARY
          // ============================

          Row(
            children: [
              Expanded(
                child: _summaryCard(
                  "Total",
                  "${alerts.length}",
                  Icons.notifications,
                  Colors.blue,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: _summaryCard(
                  "Critical",
                  "$critical",
                  Icons.dangerous,
                  Colors.red,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: _summaryCard(
                  "High",
                  "$high",
                  Icons.warning,
                  Colors.orange,
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          const Text(
            "Active Alerts",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          // ============================
          // ALERT LIST
          // ============================

          ...alerts.map(
                (alert) {
              return _alertCard(
                context,
                alert,
              );
            },
          ),
        ],
      ),
    );
  }

  // ============================================
  // ALERT CARD
  // ============================================

  Widget _alertCard(
      BuildContext context,
      Map<String, String> alert,
      ) {
    final priority =
        alert["priority"] ?? "MEDIUM";

    final type =
        alert["type"] ?? "";

    final machine =
        alert["machine"] ?? "Unknown";

    final line =
        alert["line"] ?? "Unknown";

    final title =
        alert["title"] ?? "Alert";

    final message =
        alert["message"] ?? "";

    final details =
        alert["details"] ?? "";

    Color color;
    IconData icon;

    if (priority == "CRITICAL") {
      color = Colors.red;
      icon = Icons.dangerous;
    } else if (priority == "HIGH") {
      color = Colors.redAccent;
      icon = Icons.warning;
    } else {
      color = Colors.orange;
      icon = Icons.build_circle;
    }

    return Card(
      elevation: 4,

      margin: const EdgeInsets.only(
        bottom: 14,
      ),

      shape: RoundedRectangleBorder(
        borderRadius:
        BorderRadius.circular(15),
      ),

      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,

          children: [
            // ============================
            // HEADER
            // ============================

            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,

                  decoration:
                  BoxDecoration(
                    color:
                    color.withOpacity(0.1),

                    shape: BoxShape.circle,
                  ),

                  child: Icon(
                    icon,
                    color: color,
                    size: 28,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [
                      Text(
                        title,
                        style:
                        const TextStyle(
                          fontSize: 17,
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                      const SizedBox(
                        height: 4,
                      ),

                      Text(
                        "$machine • $line",
                        style:
                        const TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),

                _priorityBadge(
                  priority,
                  color,
                ),
              ],
            ),

            const Divider(
              height: 25,
            ),

            // ============================
            // MESSAGE
            // ============================

            Row(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [
                Icon(
                  type == "BREAKDOWN"
                      ? Icons.error_outline
                      : Icons.info_outline,
                  size: 20,
                  color: color,
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    message,
                    style:
                    const TextStyle(
                      fontSize: 15,
                      fontWeight:
                      FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // ============================
            // DETAILS
            // ============================

            Container(
              width: double.infinity,

              padding:
              const EdgeInsets.all(12),

              decoration: BoxDecoration(
                color:
                Colors.grey.withOpacity(
                  0.08,
                ),

                borderRadius:
                BorderRadius.circular(10),
              ),

              child: Text(
                details,
                style:
                const TextStyle(
                  color: Colors.grey,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ============================
            // ACTION
            // ============================

            SizedBox(
              width: double.infinity,

              child: OutlinedButton.icon(
                icon: const Icon(
                  Icons.visibility,
                ),

                label: const Text(
                  "View Machine",
                ),

                onPressed: () {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(
                    SnackBar(
                      content: Text(
                        "Machine: $machine",
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================
  // PRIORITY BADGE
  // ============================================

  Widget _priorityBadge(
      String priority,
      Color color,
      ) {
    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),

      decoration: BoxDecoration(
        color:
        color.withOpacity(0.1),

        borderRadius:
        BorderRadius.circular(20),
      ),

      child: Text(
        priority,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight:
          FontWeight.bold,
        ),
      ),
    );
  }

  // ============================================
  // SUMMARY CARD
  // ============================================

  Widget _summaryCard(
      String title,
      String value,
      IconData icon,
      Color color,
      ) {
    return Card(
      elevation: 3,

      child: Padding(
        padding:
        const EdgeInsets.all(12),

        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 27,
            ),

            const SizedBox(height: 5),

            Text(
              title,
              style:
              const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 3),

            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================
  // EMPTY STATE
  // ============================================

  Widget _emptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment:
        MainAxisAlignment.center,

        children: [
          Icon(
            Icons.notifications_none,
            size: 80,
            color: Colors.green,
          ),

          SizedBox(height: 15),

          Text(
            "No Active Alerts",
            style: TextStyle(
              fontSize: 22,
              fontWeight:
              FontWeight.bold,
            ),
          ),

          SizedBox(height: 8),

          Text(
            "All machines are operating normally.",
            style: TextStyle(
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}