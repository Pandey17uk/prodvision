import 'dart:async';

import 'package:flutter/material.dart';
import '../live_machine_data.dart';
import '../machine_data.dart';
import 'machine_detail_screen.dart';

class MachineStatusScreen extends StatefulWidget {
  final String factoryId;

  const MachineStatusScreen({
    super.key,
    this.factoryId = "F-01",
  });

  @override
  State<MachineStatusScreen> createState() =>
      _MachineStatusScreenState();
}

class _MachineStatusScreenState
    extends State<MachineStatusScreen> {
  Timer? _refreshTimer;

  DateTime _lastRefresh = DateTime.now();

  @override
  void initState() {
    super.initState();

    _refreshTimer = Timer.periodic(
      const Duration(seconds: 5),
          (_) {
        if (mounted) {
          setState(() {
            _lastRefresh = DateTime.now();
          });
        }
      },
    );
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  String _formatTime() {
    final hour = _lastRefresh.hour
        .toString()
        .padLeft(2, '0');

    final minute = _lastRefresh.minute
        .toString()
        .padLeft(2, '0');

    final second = _lastRefresh.second
        .toString()
        .padLeft(2, '0');

    return "$hour:$minute:$second";
  }

  @override
  Widget build(BuildContext context) {
    final machines =
    MachineData.getMachinesByFactory(
      widget.factoryId,
    );

    final liveM01 =
    LiveMachineData.getMachine("M-01");

    print("LIVE M-01: $liveM01");
    // ==========================================
    // GROUP MACHINES BY LINE
    // ==========================================

    final Map<String, List<Map<String, dynamic>>>
    lineGroups = {};

    for (final machine in machines) {
      final line =
          machine["line"]?.toString() ?? "L-01";

      lineGroups.putIfAbsent(
        line,
            () => [],
      );

      lineGroups[line]!.add(machine);
    }

    // ==========================================
    // FACTORY TOTALS
    // ==========================================

    int totalProduction = 0;
    int totalReject = 0;
    int running = 0;
    int stopped = 0;
    int maintenance = 0;

    for (final machine in machines) {
      totalProduction +=
          int.tryParse(
            machine["production"]
                ?.toString() ??
                "0",
          ) ??
              0;

      totalReject +=
          int.tryParse(
            machine["reject"]?.toString() ??
                "0",
          ) ??
              0;

      final status =
          machine["status"]?.toString() ??
              "UNKNOWN";

      if (status == "RUNNING") {
        running++;
      } else if (status == "STOPPED") {
        stopped++;
      } else if (status == "MAINTENANCE") {
        maintenance++;
      }
    }

    return Scaffold(
      // ========================================
      // APP BAR
      // ========================================

      appBar: AppBar(
        title: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            const Text(
              "Machine Monitoring",
            ),

            Text(
              "Updated: ${_formatTime()}",
              style: const TextStyle(
                fontSize: 11,
                fontWeight:
                FontWeight.normal,
              ),
            ),
          ],
        ),

        centerTitle: false,

        actions: [
          Padding(
            padding:
            const EdgeInsets.only(
              right: 12,
            ),

            child: Row(
              children: [
                Container(
                  width: 9,
                  height: 9,

                  decoration:
                  const BoxDecoration(
                    color: Colors.green,
                    shape:
                    BoxShape.circle,
                  ),
                ),

                const SizedBox(width: 5),

                const Text(
                  "LIVE",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      // ========================================
      // BODY
      // ========================================

      body: machines.isEmpty
          ? const Center(
        child: Text(
          "No machines found",
          style: TextStyle(
            fontSize: 18,
          ),
        ),
      )
          : RefreshIndicator(
        onRefresh: () async {
          setState(() {
            _lastRefresh =
                DateTime.now();
          });
        },

        child: ListView(
          padding:
          const EdgeInsets.all(16),

          children: [
            // ==================================
            // FACTORY SUMMARY
            // ==================================

            Card(
              elevation: 4,

              shape:
              RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(
                  15,
                ),
              ),

              child: Padding(
                padding:
                const EdgeInsets.all(
                  16,
                ),

                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.factory,
                          size: 35,
                          color:
                          Colors.blue,
                        ),

                        const SizedBox(
                          width: 10,
                        ),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment
                                .start,

                            children: [
                              const Text(
                                "Factory",
                                style:
                                TextStyle(
                                  color:
                                  Colors
                                      .grey,
                                  fontSize:
                                  13,
                                ),
                              ),

                              Text(
                                widget
                                    .factoryId,
                                style:
                                const TextStyle(
                                  fontSize:
                                  21,
                                  fontWeight:
                                  FontWeight
                                      .bold,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const Icon(
                          Icons.sensors,
                          color:
                          Colors.green,
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 18,
                    ),

                    Row(
                      children: [
                        Expanded(
                          child:
                          _summaryCard(
                            "Production",
                            "$totalProduction",
                            Icons
                                .production_quantity_limits,
                            Colors.blue,
                          ),
                        ),

                        const SizedBox(
                          width: 10,
                        ),

                        Expanded(
                          child:
                          _summaryCard(
                            "Reject",
                            "$totalReject",
                            Icons.cancel,
                            Colors.red,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    Row(
                      children: [
                        Expanded(
                          child:
                          _summaryCard(
                            "Running",
                            "$running",
                            Icons
                                .play_circle,
                            Colors.green,
                          ),
                        ),

                        const SizedBox(
                          width: 10,
                        ),

                        Expanded(
                          child:
                          _summaryCard(
                            "Stopped",
                            "$stopped",
                            Icons
                                .stop_circle,
                            Colors.red,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    Row(
                      children: [
                        Expanded(
                          child:
                          _summaryCard(
                            "Maintenance",
                            "$maintenance",
                            Icons
                                .build_circle,
                            Colors.orange,
                          ),
                        ),

                        const SizedBox(
                          width: 10,
                        ),

                        Expanded(
                          child:
                          _summaryCard(
                            "Total Machines",
                            "${machines.length}",
                            Icons
                                .precision_manufacturing,
                            Colors.purple,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            // ==================================
            // LINE OVERVIEW
            // ==================================

            const Text(
              "Production Lines",
              style: TextStyle(
                fontSize: 22,
                fontWeight:
                FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            ...lineGroups.entries.map(
                  (entry) {
                return _lineCard(
                  entry.key,
                  entry.value,
                );
              },
            ),

            const SizedBox(
              height: 8,
            ),

            // ==================================
            // MACHINE LIST
            // ==================================

            const Text(
              "Machines",
              style: TextStyle(
                fontSize: 22,
                fontWeight:
                FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            ...machines.map(
                  (machine) {
                return _machineCard(
                  context,
                  machine,
                );
              },
            ),
          ],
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
              size: 27,
              color: color,
            ),

            const SizedBox(
              height: 5,
            ),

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

            const SizedBox(
              height: 3,
            ),

            Text(
              value,
              textAlign:
              TextAlign.center,

              style: TextStyle(
                fontSize: 17,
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
  // LINE CARD
  // ============================================

  Widget _lineCard(
      String line,
      List<Map<String, dynamic>> machines,
      ) {
    int production = 0;
    int reject = 0;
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

      reject +=
          int.tryParse(
            machine["reject"]?.toString() ??
                "0",
          ) ??
              0;

      final status =
          machine["status"]?.toString() ??
              "UNKNOWN";

      if (status == "RUNNING") {
        running++;
      } else if (status == "STOPPED") {
        stopped++;
      } else if (status == "MAINTENANCE") {
        maintenance++;
      }
    }

    return Card(
      elevation: 3,

      margin:
      const EdgeInsets.only(
        bottom: 12,
      ),

      child: Padding(
        padding:
        const EdgeInsets.all(14),

        child: Column(
          children: [
            Row(
              children: [
                const Icon(
                  Icons.conveyor_belt,
                  color: Colors.blue,
                ),

                const SizedBox(
                  width: 8,
                ),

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
                  "${machines.length} Machines",
                  style:
                  const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 12,
            ),

            Row(
              mainAxisAlignment:
              MainAxisAlignment
                  .spaceAround,

              children: [
                _lineStat(
                  "Production",
                  "$production",
                  Colors.blue,
                ),

                _lineStat(
                  "Reject",
                  "$reject",
                  Colors.red,
                ),

                _lineStat(
                  "Running",
                  "$running",
                  Colors.green,
                ),

                _lineStat(
                  "Stopped",
                  "$stopped",
                  Colors.red,
                ),

                _lineStat(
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
  // LINE STAT
  // ============================================

  Widget _lineStat(
      String title,
      String value,
      Color color,
      ) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 17,
            fontWeight:
            FontWeight.bold,
            color: color,
          ),
        ),

        const SizedBox(
          height: 3,
        ),

        Text(
          title,
          textAlign:
          TextAlign.center,

          style:
          const TextStyle(
            fontSize: 10,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  // ============================================
  // MACHINE CARD
  // ============================================

  Widget _machineCard(
      BuildContext context,
      Map<String, dynamic> machine,
      ) {
    final machineName =
        machine["machine"]?.toString() ??
            "Machine";

    final line =
        machine["line"]?.toString() ??
            "L-01";

    final liveData =
    LiveMachineData.getMachine(machineName);

    final status =
        liveData?["status"]?.toString() ??
            machine["status"]?.toString() ??
            "UNKNOWN";

    final production =
        liveData?["production"]?.toString() ??
            machine["production"]?.toString() ??
            "0";

    final reject =
        liveData?["reject"]?.toString() ??
            machine["reject"]?.toString() ??
            "0";

    final target =
        liveData?["target"]?.toString() ??
            machine["target"]?.toString() ??
            "0";

    final efficiency =
        liveData?["efficiency"]?.toString() ??
            machine["efficiency"]?.toString() ??
            "0%";

    final operator =
        machine["operator"]?.toString() ??
            "Unknown";

    final shift =
        machine["shift"]?.toString() ??
            "Unknown";

    final runtime =
        machine["runtime"]?.toString() ??
            "0 hrs";

    final downtime =
        machine["downtime"]?.toString() ??
            "0 hrs";

    final downtimeReason =
        machine["downtimeReason"]
            ?.toString() ??
            "No Reason";

    Color statusColor;
    IconData statusIcon;

    if (status == "RUNNING") {
      statusColor = Colors.green;
      statusIcon =
          Icons.play_circle;
    } else if (status == "STOPPED") {
      statusColor = Colors.red;
      statusIcon =
          Icons.stop_circle;
    } else {
      statusColor = Colors.orange;
      statusIcon =
          Icons.build_circle;
    }

    return Card(
      elevation: 4,

      margin:
      const EdgeInsets.only(
        bottom: 14,
      ),

      shape:
      RoundedRectangleBorder(
        borderRadius:
        BorderRadius.circular(
          15,
        ),
      ),

      child: Padding(
        padding:
        const EdgeInsets.all(14),

        child: Column(
          children: [
            // ================================
            // MACHINE HEADER
            // ================================

            Row(
              children: [
                Icon(
                  statusIcon,
                  color: statusColor,
                  size: 35,
                ),

                const SizedBox(
                  width: 10,
                ),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                    children: [
                      Text(
                        machineName,
                        style:
                        const TextStyle(
                          fontSize: 21,
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                      Text(
                        line,
                        style:
                        const TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),

                Container(
                  padding:
                  const EdgeInsets
                      .symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),

                  decoration:
                  BoxDecoration(
                    color: statusColor
                        .withOpacity(0.1),
                    borderRadius:
                    BorderRadius
                        .circular(
                      20,
                    ),
                  ),

                  child: Text(
                    status,
                    style:
                    TextStyle(
                      color:
                      statusColor,
                      fontWeight:
                      FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),

            const Divider(
              height: 25,
            ),

            // ================================
            // MACHINE STATS
            // ================================

            Row(
              children: [
                Expanded(
                  child: _machineStat(
                    "Production",
                    production,
                    Colors.blue,
                  ),
                ),

                Expanded(
                  child: _machineStat(
                    "Target",
                    target,
                    Colors.grey,
                  ),
                ),

                Expanded(
                  child: _machineStat(
                    "Reject",
                    reject,
                    Colors.red,
                  ),
                ),

                Expanded(
                  child: _machineStat(
                    "Efficiency",
                    efficiency,
                    Colors.orange,
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 15,
            ),

            // ================================
            // MACHINE INFO
            // ================================

            _infoRow(
              "Operator",
              operator,
            ),

            _infoRow(
              "Shift",
              shift,
            ),

            _infoRow(
              "Runtime",
              runtime,
            ),

            _infoRow(
              "Downtime",
              downtime,
            ),

            if (status != "RUNNING")
              _infoRow(
                "Reason",
                downtimeReason,
              ),

            const SizedBox(
              height: 10,
            ),

            // ================================
            // BUTTONS
            // ================================

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(
                      Icons.visibility,
                      size: 18,
                    ),

                    label: const Text(
                      "View Details",
                    ),

                    onPressed: () {
                      Navigator.push(
                        context,

                        MaterialPageRoute(
                          builder:
                              (context) =>
                              MachineDetailScreen(
                                factoryId:
                                widget.factoryId,
                                line: line,
                                machine:
                                machineName,
                                status:
                                status,
                                operator:
                                operator,
                                shift:
                                shift,
                                production:
                                production,
                                reject:
                                reject,
                                target:
                                target,
                                efficiency:
                                efficiency,
                                runtime:
                                runtime,
                                downtime:
                                downtime,
                                downtimeReason:
                                downtimeReason,
                              ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(
                  width: 10,
                ),

                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(
                      Icons.edit,
                      size: 18,
                    ),

                    label: const Text(
                      "Change Status",
                    ),

                    onPressed: () {
                      final index =
                      MachineData.machines
                          .indexOf(
                        machine,
                      );

                      if (index >= 0) {
                        _changeStatus(
                          context,
                          index,
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ============================================
  // MACHINE STAT
  // ============================================

  Widget _machineStat(
      String title,
      String value,
      Color color,
      ) {
    return Column(
      children: [
        Text(
          value,
          textAlign:
          TextAlign.center,

          style: TextStyle(
            fontSize: 14,
            fontWeight:
            FontWeight.bold,
            color: color,
          ),
        ),

        const SizedBox(
          height: 3,
        ),

        Text(
          title,
          textAlign:
          TextAlign.center,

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
  // INFO ROW
  // ============================================

  Widget _infoRow(
      String title,
      String value,
      ) {
    return Padding(
      padding:
      const EdgeInsets.symmetric(
        vertical: 4,
      ),

      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style:
              const TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
          ),

          Flexible(
            child: Text(
              value,
              textAlign:
              TextAlign.right,

              style:
              const TextStyle(
                fontWeight:
                FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================
  // CHANGE STATUS
  // ============================================

  void _changeStatus(
      BuildContext context,
      int index,
      ) {
    showModalBottomSheet(
      context: context,

      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize:
            MainAxisSize.min,

            children: [
              const Padding(
                padding:
                EdgeInsets.all(16),

                child: Text(
                  "Change Machine Status",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),
              ),

              ListTile(
                leading: const Icon(
                  Icons.play_circle,
                  color: Colors.green,
                ),

                title: const Text(
                  "RUNNING",
                ),

                onTap: () {
                  _updateStatus(
                    context,
                    index,
                    "RUNNING",
                  );
                },
              ),

              ListTile(
                leading: const Icon(
                  Icons.stop_circle,
                  color: Colors.red,
                ),

                title: const Text(
                  "STOPPED",
                ),

                onTap: () {
                  _updateStatus(
                    context,
                    index,
                    "STOPPED",
                  );
                },
              ),

              ListTile(
                leading: const Icon(
                  Icons.build_circle,
                  color: Colors.orange,
                ),

                title: const Text(
                  "MAINTENANCE",
                ),

                onTap: () {
                  _updateStatus(
                    context,
                    index,
                    "MAINTENANCE",
                  );
                },
              ),

              const SizedBox(
                height: 10,
              ),
            ],
          ),
        );
      },
    );
  }

  // ============================================
  // UPDATE STATUS
  // ============================================

  void _updateStatus(
      BuildContext context,
      int index,
      String status,
      ) {
    setState(() {
      MachineData.machines[index]["status"] = status;

      LiveMachineData.updateMachine(
        MachineData.machines[index]["machine"],
        status: status,
      );

      // baaki existing code...

      if (status == "RUNNING") {
        MachineData.machines[index]
        ["downtimeReason"] =
        "No Major Issue";
      } else if (status == "STOPPED") {
        MachineData.machines[index]
        ["downtimeReason"] =
        "Machine Stopped";
      } else {
        MachineData.machines[index]
        ["downtimeReason"] =
        "Preventive Maintenance";
      }

      _lastRefresh = DateTime.now();
    });

    Navigator.pop(context);

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(
          "Machine status changed to $status",
        ),
      ),
    );
  }
}