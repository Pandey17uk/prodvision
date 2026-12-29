import 'package:flutter/material.dart';

import '../dashboard_data.dart';
import '../machine_data.dart';

import 'alerts_screen.dart';
import 'machine_status_screen.dart';
import 'shift_handover_screen.dart';
import 'handover_history_screen.dart';
import 'production_report_screen.dart';
import 'breakdown_screen.dart';
import 'history_screen.dart';
import 'breakdown_history_screen.dart';
import 'production_entry_screen.dart';

class DashboardScreen extends StatefulWidget {
  final String factoryId;
  final String factoryName;

  const DashboardScreen({
    super.key,
    this.factoryId = "F-01",
    this.factoryName = "Factory A",
  });

  @override
  State<DashboardScreen> createState() =>
      _DashboardScreenState();
}

class _DashboardScreenState
    extends State<DashboardScreen> {
  DateTime lastUpdated = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final target =
    DashboardData.totalTarget(widget.factoryId);

    final production =
    DashboardData.totalProduction(widget.factoryId);

    final reject =
    DashboardData.totalReject(widget.factoryId);

    final goodProduction =
    DashboardData.goodProduction(widget.factoryId);

    final achievement =
    DashboardData.achievement(widget.factoryId);

    final progress =
    (achievement / 100).clamp(0.0, 1.0);

    final breakdowns =
    DashboardData.totalBreakdowns(widget.factoryId);

    final running =
    DashboardData.runningMachines(widget.factoryId);

    final stopped =
    DashboardData.stoppedMachines(widget.factoryId);

    final maintenance =
    DashboardData.maintenanceMachines(
      widget.factoryId,
    );

    final machines =
    MachineData.getMachinesByFactory(
      widget.factoryId,
    );

    final lineGroups =
    <String, List<Map<String, dynamic>>>{};

    for (final machine in machines) {
      final line =
          machine["line"]?.toString() ?? "L-01";

      lineGroups.putIfAbsent(
        line,
            () => [],
      );

      lineGroups[line]!.add(machine);
    }

    final alerts = machines.where((machine) {
      final status =
          machine["status"]?.toString() ?? "";

      return status == "STOPPED" ||
          status == "MAINTENANCE";
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.factoryName),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: "Refresh",
            onPressed: () {
              setState(() {
                lastUpdated = DateTime.now();
              });

              ScaffoldMessenger.of(context)
                  .showSnackBar(
                const SnackBar(
                  content: Text(
                    "Dashboard refreshed",
                  ),
                  duration: Duration(seconds: 1),
                ),
              );
            },
            icon: const Icon(
              Icons.refresh,
            ),
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            lastUpdated = DateTime.now();
          });
        },

        child: ListView(
          padding: const EdgeInsets.all(16),

          children: [
            // ==================================
            // LIVE HEADER
            // ==================================

            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(16),
              ),

              child: Padding(
                padding:
                const EdgeInsets.all(16),

                child: Row(
                  children: [
                    Container(
                      width: 55,
                      height: 55,

                      decoration:
                      BoxDecoration(
                        color: Colors.blue
                            .withOpacity(0.1),
                        borderRadius:
                        BorderRadius.circular(
                          14,
                        ),
                      ),

                      child: const Icon(
                        Icons.factory,
                        size: 32,
                        color: Colors.blue,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,

                        children: [
                          Text(
                            widget.factoryName,
                            style:
                            const TextStyle(
                              fontSize: 21,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 3),

                          Text(
                            widget.factoryId,
                            style:
                            const TextStyle(
                              color: Colors.grey,
                            ),
                          ),

                          const SizedBox(height: 7),

                          Row(
                            children: [
                              Container(
                                width: 9,
                                height: 9,

                                decoration:
                                const BoxDecoration(
                                  color:
                                  Colors.green,
                                  shape:
                                  BoxShape.circle,
                                ),
                              ),

                              const SizedBox(
                                width: 6,
                              ),

                              const Text(
                                "SYSTEM ONLINE",
                                style:
                                TextStyle(
                                  color:
                                  Colors.green,
                                  fontSize: 11,
                                  fontWeight:
                                  FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.end,

                      children: [
                        const Text(
                          "LIVE",
                          style: TextStyle(
                            color:
                            Colors.green,
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),

                        const SizedBox(
                          height: 4,
                        ),

                        Text(
                          _formatTime(
                            lastUpdated,
                          ),
                          style:
                          const TextStyle(
                            fontSize: 11,
                            color:
                            Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ==================================
            // PRODUCTION
            // ==================================

            const Text(
              "Today's Production",
              style: TextStyle(
                fontSize: 22,
                fontWeight:
                FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _summaryCard(
                    "Target",
                    "$target pcs",
                    Icons.flag,
                    Colors.blue,
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: _summaryCard(
                    "Actual",
                    "$production pcs",
                    Icons.factory,
                    Colors.green,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: _summaryCard(
                    "Good Production",
                    "$goodProduction pcs",
                    Icons.check_circle,
                    Colors.teal,
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: _summaryCard(
                    "Reject",
                    "$reject pcs",
                    Icons.cancel,
                    Colors.red,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // ==================================
            // ACHIEVEMENT
            // ==================================

            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(15),
              ),

              child: Padding(
                padding:
                const EdgeInsets.all(18),

                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.trending_up,
                          color:
                          Colors.orange,
                        ),

                        const SizedBox(width: 8),

                        const Expanded(
                          child: Text(
                            "Production Achievement",
                            style:
                            TextStyle(
                              fontSize: 18,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                        ),

                        Text(
                          "${achievement.toStringAsFixed(1)}%",
                          style:
                          const TextStyle(
                            color:
                            Colors.orange,
                            fontSize: 18,
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    ClipRRect(
                      borderRadius:
                      BorderRadius.circular(
                        10,
                      ),

                      child:
                      LinearProgressIndicator(
                        value: progress,
                        minHeight: 12,
                        backgroundColor:
                        Colors.grey.shade300,
                        valueColor:
                        const AlwaysStoppedAnimation<
                            Color>(
                          Colors.orange,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment
                          .spaceBetween,

                      children: [
                        Text(
                          "$production / $target pcs",
                          style:
                          const TextStyle(
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),

                        Text(
                          achievement >= 100
                              ? "Target Achieved 🎯"
                              : "${(100 - achievement).toStringAsFixed(1)}% remaining",
                          style:
                          const TextStyle(
                            color:
                            Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            // ==================================
            // MACHINE STATUS
            // ==================================

            const Text(
              "Live Machine Status",
              style: TextStyle(
                fontSize: 22,
                fontWeight:
                FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _summaryCard(
                    "Running",
                    "$running",
                    Icons.play_circle,
                    Colors.green,
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: _summaryCard(
                    "Stopped",
                    "$stopped",
                    Icons.stop_circle,
                    Colors.red,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: _summaryCard(
                    "Maintenance",
                    "$maintenance",
                    Icons.build_circle,
                    Colors.orange,
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: _summaryCard(
                    "Breakdowns",
                    "$breakdowns",
                    Icons.warning,
                    Colors.red,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ==================================
            // ALERTS
            // ==================================

            if (alerts.isNotEmpty) ...[
              Row(
                children: [
                  const Icon(
                    Icons.notifications_active,
                    color: Colors.red,
                  ),

                  const SizedBox(width: 8),

                  const Expanded(
                    child: Text(
                      "Active Alerts",
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),
                  ),

                  Container(
                    padding:
                    const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),

                    decoration:
                    BoxDecoration(
                      color: Colors.red
                          .withOpacity(0.1),
                      borderRadius:
                      BorderRadius.circular(
                        15,
                      ),
                    ),

                    child: Text(
                      "${alerts.length}",
                      style:
                      const TextStyle(
                        color: Colors.red,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              ...alerts.map(
                    (machine) {
                  return _alertCard(
                    machine,
                  );
                },
              ),

              const SizedBox(height: 15),
            ],

            // ==================================
            // LINE OVERVIEW
            // ==================================

            const Text(
              "Production Line Overview",
              style: TextStyle(
                fontSize: 22,
                fontWeight:
                FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            ...lineGroups.entries.map(
                  (entry) {
                return _lineCard(
                  entry.key,
                  entry.value,
                );
              },
            ),

            const SizedBox(height: 10),

            // ==================================
            // QUICK ACTIONS
            // ==================================

            const Text(
              "Quick Actions",
              style: TextStyle(
                fontSize: 22,
                fontWeight:
                FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            GridView.count(
              shrinkWrap: true,
              physics:
              const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,

              children: [
                // ALERTS
                _dashboardCard(
                  context,
                  "Alerts",
                  Icons.notifications_active,
                  Colors.red,
                  AlertsScreen(
                    factoryId:
                    widget.factoryId,
                  ),
                ),

                // MACHINE MONITORING
                _dashboardCard(
                  context,
                  "Machine Monitoring",
                  Icons.precision_manufacturing,
                  Colors.blue,
                  MachineStatusScreen(
                    factoryId:
                    widget.factoryId,
                  ),
                ),

                // SHIFT HANDOVER
                _dashboardCard(
                  context,
                  "Shift Handover",
                  Icons.swap_horiz,
                  Colors.green,
                  ShiftHandoverScreen(
                    factoryId:
                    widget.factoryId,
                  ),
                ),

                // HANDOVER HISTORY
                _dashboardCard(
                  context,
                  "Handover History",
                  Icons.assignment,
                  Colors.teal,
                  const HandoverHistoryScreen(),
                ),
                // PRODUCTION ENTRY
                _dashboardCard(
                  context,
                  "Production Entry",
                  Icons.add_chart,
                  Colors.green,
                  ProductionEntryScreen(
                    factoryId: widget.factoryId,
                    factoryName: widget.factoryName,
                  ),
                ),

                // PRODUCTION REPORT
                _dashboardCard(
                  context,
                  "Production Report",
                  Icons.bar_chart,
                  Colors.orange,
                  const ProductionReportScreen(),
                ),

                // BREAKDOWN
                _dashboardCard(
                  context,
                  "Breakdown",
                  Icons.warning,
                  Colors.red,
                  const BreakdownScreen(),
                ),

                // BREAKDOWN HISTORY
                _dashboardCard(
                  context,
                  "Breakdown History",
                  Icons.manage_search,
                  Colors.deepOrange,
                  const BreakdownHistoryScreen(),
                ),

                // HISTORY
                _dashboardCard(
                  context,
                  "History",
                  Icons.history,
                  Colors.purple,
                  const HistoryScreen(),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ==================================
            // FUTURE IoT NOTE
            // ==================================

            Card(
              color:
              Colors.blue.withOpacity(0.05),

              child: const Padding(
                padding:
                EdgeInsets.all(15),

                child: Row(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [
                    Icon(
                      Icons.sensors,
                      color: Colors.blue,
                    ),

                    SizedBox(width: 10),

                    Expanded(
                      child: Text(
                        "Live machine data will be connected through PLC/IoT integration in the next stage.",
                        style: TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================
  // ALERT CARD
  // ============================================

  Widget _alertCard(
      Map<String, dynamic> machine,
      ) {
    final status =
        machine["status"]?.toString() ?? "";

    final machineName =
        machine["machine"]?.toString() ??
            "Machine";

    final line =
        machine["line"]?.toString() ??
            "L-01";

    final reason =
        machine["downtimeReason"]
            ?.toString() ??
            "No reason available";

    final downtime =
        machine["downtime"]?.toString() ??
            "0 hrs";

    final bool maintenance =
        status == "MAINTENANCE";

    final Color color =
    maintenance
        ? Colors.orange
        : Colors.red;

    final IconData icon =
    maintenance
        ? Icons.build_circle
        : Icons.warning;

    return Card(
      elevation: 3,

      margin:
      const EdgeInsets.only(
        bottom: 10,
      ),

      child: ListTile(
        leading: Container(
          width: 45,
          height: 45,

          decoration:
          BoxDecoration(
            color:
            color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),

          child: Icon(
            icon,
            color: color,
          ),
        ),

        title: Text(
          "$machineName • $line",
          style:
          const TextStyle(
            fontWeight:
            FontWeight.bold,
          ),
        ),

        subtitle: Text(
          maintenance
              ? "Maintenance • $reason"
              : "STOPPED • $reason\nDowntime: $downtime",
        ),

        trailing: Text(
          maintenance
              ? "MAINTENANCE"
              : "STOPPED",
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight:
            FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // ============================================
  // LINE CARD
  // ============================================

  Widget _lineCard(
      String line,
      List<Map<String, dynamic>> machines,
      ) {
    int production = 0;
    int target = 0;
    int running = 0;
    int stopped = 0;
    int maintenance = 0;

    for (final machine in machines) {
      production +=
          int.tryParse(
            machine["production"]
                ?.toString() ??
                "0",
          ) ??
              0;

      target +=
          int.tryParse(
            machine["target"]
                ?.toString() ??
                "0",
          ) ??
              0;

      final status =
          machine["status"]
              ?.toString() ??
              "";

      if (status == "RUNNING") {
        running++;
      } else if (status == "STOPPED") {
        stopped++;
      } else if (status == "MAINTENANCE") {
        maintenance++;
      }
    }

    final achievement =
    target == 0
        ? 0.0
        : (production / target) * 100;

    return Card(
      elevation: 3,

      margin:
      const EdgeInsets.only(
        bottom: 12,
      ),

      child: Padding(
        padding:
        const EdgeInsets.all(15),

        child: Column(
          children: [
            Row(
              children: [
                const Icon(
                  Icons.conveyor_belt,
                  color: Colors.blue,
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    line,
                    style:
                    const TextStyle(
                      fontSize: 18,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                ),

                Text(
                  "${achievement.toStringAsFixed(1)}%",
                  style:
                  const TextStyle(
                    color:
                    Colors.orange,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            LinearProgressIndicator(
              value:
              (achievement / 100)
                  .clamp(0.0, 1.0),
              minHeight: 7,
              backgroundColor:
              Colors.grey.shade300,
              valueColor:
              const AlwaysStoppedAnimation<
                  Color>(
                Colors.orange,
              ),
            ),

            const SizedBox(height: 12),

            Row(
              mainAxisAlignment:
              MainAxisAlignment
                  .spaceAround,

              children: [
                _miniStat(
                  "Production",
                  "$production",
                  Colors.blue,
                ),

                _miniStat(
                  "Target",
                  "$target",
                  Colors.grey,
                ),

                _miniStat(
                  "Running",
                  "$running",
                  Colors.green,
                ),

                _miniStat(
                  "Stopped",
                  "$stopped",
                  Colors.red,
                ),

                _miniStat(
                  "PM",
                  "$maintenance",
                  Colors.orange,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ============================================
  // MINI STAT
  // ============================================

  Widget _miniStat(
      String title,
      String value,
      Color color,
      ) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight:
            FontWeight.bold,
            color: color,
          ),
        ),

        const SizedBox(height: 3),

        Text(
          title,
          style:
          const TextStyle(
            fontSize: 9,
            color: Colors.grey,
          ),
        ),
      ],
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
        const EdgeInsets.all(14),

        child: Column(
          children: [
            Icon(
              icon,
              size: 30,
              color: color,
            ),

            const SizedBox(height: 6),

            Text(
              title,
              textAlign:
              TextAlign.center,

              style:
              const TextStyle(
                fontSize: 11,
                color: Colors.grey,
                fontWeight:
                FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              value,
              textAlign:
              TextAlign.center,

              style: TextStyle(
                fontSize: 18,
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
  // DASHBOARD CARD
  // ============================================

  Widget _dashboardCard(
      BuildContext context,
      String title,
      IconData icon,
      Color color,
      Widget screen,
      ) {
    return InkWell(
      borderRadius:
      BorderRadius.circular(15),

      onTap: () {
        Navigator.push(
          context,

          MaterialPageRoute(
            builder: (context) =>
            screen,
          ),
        );
      },

      child: Card(
        elevation: 5,

        shape:
        RoundedRectangleBorder(
          borderRadius:
          BorderRadius.circular(15),
        ),

        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,

          children: [
            Icon(
              icon,
              size: 45,
              color: color,
            ),

            const SizedBox(height: 10),

            Padding(
              padding:
              const EdgeInsets.symmetric(
                horizontal: 8,
              ),

              child: Text(
                title,
                textAlign:
                TextAlign.center,

                style:
                const TextStyle(
                  fontSize: 16,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================
  // TIME FORMAT
  // ============================================

  String _formatTime(
      DateTime time,
      ) {
    final hour =
    time.hour.toString().padLeft(
      2,
      '0',
    );

    final minute =
    time.minute.toString().padLeft(
      2,
      '0',
    );

    final second =
    time.second.toString().padLeft(
      2,
      '0',
    );

    return "$hour:$minute:$second";
  }
}