import 'package:flutter/material.dart';
import '../machine_data.dart';

class ProductionReportScreen extends StatelessWidget {
  final String factoryId;

  const ProductionReportScreen({
    super.key,
    this.factoryId = "F-01",
  });

  int _getNumber(dynamic value) {
    return int.tryParse(
      value?.toString().replaceAll("pcs", "").trim() ?? "0",
    ) ??
        0;
  }

  @override
  Widget build(BuildContext context) {
    final machines =
    MachineData.getMachinesByFactory(factoryId);

    // =========================================
    // GROUP MACHINES BY PRODUCTION LINE
    // =========================================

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

    // =========================================
    // FACTORY TOTALS
    // =========================================

    int totalTarget = 0;
    int totalOutput = 0;
    int totalReject = 0;

    for (final machine in machines) {
      totalTarget += _getNumber(
        machine["target"],
      );

      totalOutput += _getNumber(
        machine["production"],
      );

      totalReject += _getNumber(
        machine["reject"],
      );
    }

    final int goodProduction =
        totalOutput - totalReject;

    final double achievement =
    totalTarget == 0
        ? 0
        : (totalOutput / totalTarget) * 100;

    final double quality =
    totalOutput == 0
        ? 0
        : (goodProduction / totalOutput) * 100;

    final double progress =
    (achievement / 100).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Production Dashboard",
        ),
        centerTitle: true,
      ),

      body: machines.isEmpty
          ? const Center(
        child: Text(
          "No production data available",
          style: TextStyle(
            fontSize: 18,
          ),
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            // =================================
            // FACTORY HEADER
            // =================================

            Card(
              elevation: 4,

              shape:
              RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(
                  15,
                ),
              ),

              child: ListTile(
                contentPadding:
                const EdgeInsets.all(
                  16,
                ),

                leading: Container(
                  width: 52,
                  height: 52,

                  decoration:
                  BoxDecoration(
                    color: Colors.blue
                        .withOpacity(
                      0.1,
                    ),

                    borderRadius:
                    BorderRadius
                        .circular(
                      12,
                    ),
                  ),

                  child: const Icon(
                    Icons.factory,
                    size: 30,
                    color: Colors.blue,
                  ),
                ),

                title: const Text(
                  "Production Dashboard",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),

                subtitle: Padding(
                  padding:
                  const EdgeInsets.only(
                    top: 5,
                  ),

                  child: Text(
                    "Factory: $factoryId • "
                        "${lineGroups.length} Lines • "
                        "${machines.length} Machines",
                  ),
                ),
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            // =================================
            // FACTORY SUMMARY
            // =================================

            const Align(
              alignment:
              Alignment.centerLeft,

              child: Text(
                "Factory Overview",
                style: TextStyle(
                  fontSize: 21,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            Row(
              children: [
                Expanded(
                  child: _summaryCard(
                    "Target",
                    "$totalTarget pcs",
                    Icons.flag,
                    Colors.blue,
                  ),
                ),

                const SizedBox(
                  width: 10,
                ),

                Expanded(
                  child: _summaryCard(
                    "Production",
                    "$totalOutput pcs",
                    Icons.factory,
                    Colors.green,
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
                  child: _summaryCard(
                    "Good Production",
                    "$goodProduction pcs",
                    Icons.check_circle,
                    Colors.teal,
                  ),
                ),

                const SizedBox(
                  width: 10,
                ),

                Expanded(
                  child: _summaryCard(
                    "Reject",
                    "$totalReject pcs",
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
                  child: _summaryCard(
                    "Achievement",
                    "${achievement.toStringAsFixed(1)}%",
                    Icons.trending_up,
                    Colors.orange,
                  ),
                ),

                const SizedBox(
                  width: 10,
                ),

                Expanded(
                  child: _summaryCard(
                    "Quality",
                    "${quality.toStringAsFixed(1)}%",
                    Icons.verified,
                    Colors.purple,
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 20,
            ),

            // =================================
            // ACHIEVEMENT PROGRESS
            // =================================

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
                  18,
                ),

                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons
                              .trending_up,
                          color:
                          Colors.orange,
                        ),

                        SizedBox(
                          width: 8,
                        ),

                        Text(
                          "Overall Achievement",
                          style:
                          TextStyle(
                            fontSize: 18,
                            fontWeight:
                            FontWeight
                                .bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 15,
                    ),

                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment
                          .spaceBetween,

                      children: [
                        Text(
                          "$totalOutput / "
                              "$totalTarget pcs",

                          style:
                          const TextStyle(
                            fontWeight:
                            FontWeight
                                .bold,
                          ),
                        ),

                        Text(
                          "${achievement.toStringAsFixed(1)}%",

                          style:
                          const TextStyle(
                            color:
                            Colors.orange,
                            fontWeight:
                            FontWeight
                                .bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    ClipRRect(
                      borderRadius:
                      BorderRadius
                          .circular(
                        10,
                      ),

                      child:
                      LinearProgressIndicator(
                        value:
                        progress,
                        minHeight: 12,
                        backgroundColor:
                        Colors.grey
                            .shade300,
                        valueColor:
                        const AlwaysStoppedAnimation<
                            Color>(
                          Colors.orange,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(
              height: 25,
            ),

            // =================================
            // LINE-WISE DASHBOARD
            // =================================

            const Align(
              alignment:
              Alignment.centerLeft,

              child: Text(
                "Line-wise Production",
                style: TextStyle(
                  fontSize: 21,
                  fontWeight:
                  FontWeight.bold,
                ),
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
              height: 15,
            ),

            // =================================
            // MACHINE DETAILS
            // =================================

            const Align(
              alignment:
              Alignment.centerLeft,

              child: Text(
                "Machine Production Details",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(
              height: 10,
            ),

            SingleChildScrollView(
              scrollDirection:
              Axis.horizontal,

              child: DataTable(
                columns: const [
                  DataColumn(
                    label:
                    Text("Machine"),
                  ),
                  DataColumn(
                    label:
                    Text("Line"),
                  ),
                  DataColumn(
                    label:
                    Text("Target"),
                  ),
                  DataColumn(
                    label:
                    Text("Output"),
                  ),
                  DataColumn(
                    label:
                    Text("Reject"),
                  ),
                  DataColumn(
                    label:
                    Text("Status"),
                  ),
                ],

                rows: machines.map(
                      (machine) {
                    return DataRow(
                      cells: [
                        DataCell(
                          Text(
                            machine[
                            "machine"]
                                ?.toString() ??
                                "",
                          ),
                        ),

                        DataCell(
                          Text(
                            machine[
                            "line"]
                                ?.toString() ??
                                "",
                          ),
                        ),

                        DataCell(
                          Text(
                            "${machine["target"]} pcs",
                          ),
                        ),

                        DataCell(
                          Text(
                            "${machine["production"]} pcs",
                          ),
                        ),

                        DataCell(
                          Text(
                            "${machine["reject"]} pcs",
                          ),
                        ),

                        DataCell(
                          Text(
                            machine[
                            "status"]
                                ?.toString() ??
                                "",
                          ),
                        ),
                      ],
                    );
                  },
                ).toList(),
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
    int target = 0;
    int output = 0;
    int reject = 0;

    int running = 0;
    int stopped = 0;
    int maintenance = 0;

    for (final machine in machines) {
      target += _getNumber(
        machine["target"],
      );

      output += _getNumber(
        machine["production"],
      );

      reject += _getNumber(
        machine["reject"],
      );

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

    final int good =
        output - reject;

    final double achievement =
    target == 0
        ? 0
        : (output / target) * 100;

    final double quality =
    output == 0
        ? 0
        : (good / output) * 100;

    final double progress =
    (achievement / 100)
        .clamp(0.0, 1.0);

    return Card(
      elevation: 4,

      margin:
      const EdgeInsets.only(
        bottom: 15,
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
        const EdgeInsets.all(16),

        child: Column(
          children: [
            // LINE HEADER
            Row(
              children: [
                Container(
                  width: 45,
                  height: 45,

                  decoration:
                  BoxDecoration(
                    color: Colors.blue
                        .withOpacity(
                      0.1,
                    ),

                    borderRadius:
                    BorderRadius.circular(
                      12,
                    ),
                  ),

                  child: const Icon(
                    Icons.conveyor_belt,
                    color: Colors.blue,
                  ),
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
                        line,
                        style:
                        const TextStyle(
                          fontSize: 19,
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                      Text(
                        "${machines.length} Machines",
                        style:
                        const TextStyle(
                          color:
                          Colors.grey,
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
                    color: Colors.green
                        .withOpacity(
                      0.1,
                    ),

                    borderRadius:
                    BorderRadius.circular(
                      20,
                    ),
                  ),

                  child: const Row(
                    mainAxisSize:
                    MainAxisSize.min,

                    children: [
                      Icon(
                        Icons.circle,
                        size: 9,
                        color:
                        Colors.green,
                      ),

                      SizedBox(
                        width: 5,
                      ),

                      Text(
                        "ACTIVE",
                        style:
                        TextStyle(
                          color:
                          Colors.green,
                          fontSize: 10,
                          fontWeight:
                          FontWeight
                              .bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const Divider(
              height: 25,
            ),

            // LINE KPIs
            Row(
              children: [
                Expanded(
                  child: _lineStat(
                    "Target",
                    "$target",
                    Colors.blue,
                  ),
                ),

                Expanded(
                  child: _lineStat(
                    "Production",
                    "$output",
                    Colors.green,
                  ),
                ),

                Expanded(
                  child: _lineStat(
                    "Good",
                    "$good",
                    Colors.teal,
                  ),
                ),

                Expanded(
                  child: _lineStat(
                    "Reject",
                    "$reject",
                    Colors.red,
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 15,
            ),

            // ACHIEVEMENT
            Row(
              mainAxisAlignment:
              MainAxisAlignment
                  .spaceBetween,

              children: [
                const Text(
                  "Achievement",
                  style:
                  TextStyle(
                    color: Colors.grey,
                  ),
                ),

                Text(
                  "${achievement.toStringAsFixed(1)}%",
                  style:
                  const TextStyle(
                    fontWeight:
                    FontWeight.bold,
                    color:
                    Colors.orange,
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 7,
            ),

            ClipRRect(
              borderRadius:
              BorderRadius.circular(
                10,
              ),

              child:
              LinearProgressIndicator(
                value: progress,
                minHeight: 9,
                backgroundColor:
                Colors.grey.shade300,
                valueColor:
                const AlwaysStoppedAnimation<
                    Color>(
                  Colors.orange,
                ),
              ),
            ),

            const SizedBox(
              height: 15,
            ),

            // QUALITY
            Row(
              mainAxisAlignment:
              MainAxisAlignment
                  .spaceBetween,

              children: [
                const Text(
                  "Quality",
                  style:
                  TextStyle(
                    color: Colors.grey,
                  ),
                ),

                Text(
                  "${quality.toStringAsFixed(1)}%",
                  style:
                  const TextStyle(
                    fontWeight:
                    FontWeight.bold,
                    color:
                    Colors.purple,
                  ),
                ),
              ],
            ),

            const Divider(
              height: 25,
            ),

            // MACHINE STATUS
            Row(
              mainAxisAlignment:
              MainAxisAlignment
                  .spaceAround,

              children: [
                _statusCount(
                  "Running",
                  running,
                  Colors.green,
                  Icons.play_circle,
                ),

                _statusCount(
                  "Stopped",
                  stopped,
                  Colors.red,
                  Icons.stop_circle,
                ),

                _statusCount(
                  "Maintenance",
                  maintenance,
                  Colors.orange,
                  Icons.build_circle,
                ),
              ],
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
        const EdgeInsets.all(14),

        child: Column(
          children: [
            Icon(
              icon,
              size: 30,
              color: color,
            ),

            const SizedBox(
              height: 7,
            ),

            Text(
              title,
              textAlign:
              TextAlign.center,

              style:
              const TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontWeight:
                FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 5,
            ),

            Text(
              value,
              textAlign:
              TextAlign.center,

              style:
              TextStyle(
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
          textAlign:
          TextAlign.center,

          style:
          TextStyle(
            fontSize: 15,
            fontWeight:
            FontWeight.bold,
            color: color,
          ),
        ),

        const SizedBox(
          height: 4,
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
  // STATUS COUNT
  // ============================================

  Widget _statusCount(
      String title,
      int count,
      Color color,
      IconData icon,
      ) {
    return Column(
      children: [
        Icon(
          icon,
          color: color,
          size: 25,
        ),

        const SizedBox(
          height: 4,
        ),

        Text(
          "$count",
          style:
          TextStyle(
            fontSize: 18,
            fontWeight:
            FontWeight.bold,
            color: color,
          ),
        ),

        Text(
          title,
          style:
          const TextStyle(
            fontSize: 10,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}