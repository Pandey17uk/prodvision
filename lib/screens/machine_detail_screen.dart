import 'package:flutter/material.dart';

class MachineDetailScreen extends StatelessWidget {
  final String factoryId;
  final String line;
  final String machine;
  final String status;
  final String operator;
  final String shift;
  final String production;
  final String reject;
  final String target;
  final String efficiency;
  final String runtime;
  final String downtime;
  final String downtimeReason;

  const MachineDetailScreen({
    super.key,
    this.factoryId = "F-01",
    this.line = "L-01",
    required this.machine,
    required this.status,
    required this.operator,
    required this.shift,
    required this.production,
    required this.reject,
    required this.target,
    required this.efficiency,
    required this.runtime,
    required this.downtime,
    required this.downtimeReason,
  });

  @override
  Widget build(BuildContext context) {
    final int productionValue =
        int.tryParse(production) ?? 0;

    final int rejectValue =
        int.tryParse(reject) ?? 0;

    final int targetValue =
        int.tryParse(target) ?? 0;

    final int goodProduction =
        productionValue - rejectValue;

    final double achievement =
    targetValue == 0
        ? 0
        : (productionValue / targetValue) * 100;

    final double progress =
    (achievement / 100).clamp(0.0, 1.0);

    final double rejectRate =
    productionValue == 0
        ? 0
        : (rejectValue / productionValue) * 100;

    Color statusColor;
    IconData statusIcon;

    if (status == "RUNNING") {
      statusColor = Colors.green;
      statusIcon = Icons.play_circle;
    } else if (status == "STOPPED") {
      statusColor = Colors.red;
      statusIcon = Icons.stop_circle;
    } else {
      statusColor = Colors.orange;
      statusIcon = Icons.build_circle;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("$machine Details"),
        centerTitle: true,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),

        children: [
          // ==================================
          // LIVE STATUS HEADER
          // ==================================

          Card(
            elevation: 5,

            shape: RoundedRectangleBorder(
              borderRadius:
              BorderRadius.circular(18),
            ),

            child: Padding(
              padding:
              const EdgeInsets.all(20),

              child: Column(
                children: [
                  Icon(
                    Icons.precision_manufacturing,
                    size: 70,
                    color: statusColor,
                  ),

                  const SizedBox(height: 10),

                  Text(
                    machine,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.center,

                    children: [
                      Container(
                        width: 10,
                        height: 10,

                        decoration:
                        BoxDecoration(
                          color: statusColor,
                          shape:
                          BoxShape.circle,
                        ),
                      ),

                      const SizedBox(width: 7),

                      Text(
                        status,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight:
                          FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    "Machine Status",
                    style: TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 15),

          // ==================================
          // FACTORY + LINE
          // ==================================

          Row(
            children: [
              Expanded(
                child: _summaryCard(
                  "Factory",
                  factoryId,
                  Icons.factory,
                  Colors.blue,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: _summaryCard(
                  "Line",
                  line,
                  Icons.conveyor_belt,
                  Colors.teal,
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          // ==================================
          // PRODUCTION SUMMARY
          // ==================================

          const Text(
            "Production Summary",
            style: TextStyle(
              fontSize: 21,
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
                  "$targetValue pcs",
                  Icons.flag,
                  Colors.blue,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: _summaryCard(
                  "Production",
                  "$productionValue pcs",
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
                  "$rejectValue pcs",
                  Icons.cancel,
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
                  "Achievement",
                  "${achievement.toStringAsFixed(1)}%",
                  Icons.trending_up,
                  Colors.orange,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: _summaryCard(
                  "Efficiency",
                  efficiency,
                  Icons.speed,
                  Colors.purple,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: _summaryCard(
                  "Reject Rate",
                  "${rejectRate.toStringAsFixed(1)}%",
                  Icons.error_outline,
                  Colors.red,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: _summaryCard(
                  "Status",
                  status,
                  statusIcon,
                  statusColor,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ==================================
          // TARGET PROGRESS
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
                        color: Colors.orange,
                      ),

                      const SizedBox(width: 8),

                      const Expanded(
                        child: Text(
                          "Production Achievement",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                      ),

                      Text(
                        "${achievement.toStringAsFixed(1)}%",
                        style: const TextStyle(
                          color: Colors.orange,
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
                    BorderRadius.circular(10),

                    child:
                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 13,
                      backgroundColor:
                      Colors.grey.shade300,

                      valueColor:
                      const AlwaysStoppedAnimation<
                          Color>(
                        Colors.orange,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment
                        .spaceBetween,

                    children: [
                      Text(
                        "$productionValue / $targetValue pcs",
                        style:
                        const TextStyle(
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                      Text(
                        achievement >= 100
                            ? "Target Achieved 🎯"
                            : "${(100 - achievement).toStringAsFixed(1)}% Remaining",
                        style:
                        const TextStyle(
                          color: Colors.grey,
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
          // ALERT
          // ==================================

          if (status != "RUNNING")
            Card(
              elevation: 3,

              color: status == "STOPPED"
                  ? Colors.red.withOpacity(0.08)
                  : Colors.orange.withOpacity(0.08),

              child: Padding(
                padding:
                const EdgeInsets.all(16),

                child: Row(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [
                    Icon(
                      status == "STOPPED"
                          ? Icons.warning
                          : Icons.build,
                      color:
                      status == "STOPPED"
                          ? Colors.red
                          : Colors.orange,
                      size: 30,
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,

                        children: [
                          Text(
                            status == "STOPPED"
                                ? "Machine Stopped"
                                : "Maintenance Active",
                            style:
                            TextStyle(
                              fontSize: 17,
                              fontWeight:
                              FontWeight.bold,
                              color:
                              status ==
                                  "STOPPED"
                                  ? Colors.red
                                  : Colors.orange,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            downtimeReason,
                            style:
                            const TextStyle(
                              fontSize: 14,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            "Downtime: $downtime",
                            style:
                            const TextStyle(
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

          if (status != "RUNNING")
            const SizedBox(height: 20),

          // ==================================
          // MACHINE INFORMATION
          // ==================================

          const Text(
            "Machine Information",
            style: TextStyle(
              fontSize: 21,
              fontWeight:
              FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          _infoCard(
            "Factory",
            factoryId,
            Icons.factory,
          ),

          _infoCard(
            "Production Line",
            line,
            Icons.conveyor_belt,
          ),

          _infoCard(
            "Operator",
            operator,
            Icons.person,
          ),

          _infoCard(
            "Shift",
            shift,
            Icons.access_time,
          ),

          _infoCard(
            "Runtime",
            runtime,
            Icons.timer,
          ),

          _infoCard(
            "Downtime",
            downtime,
            Icons.timer_off,
          ),

          _infoCard(
            "Downtime Reason",
            downtimeReason,
            Icons.warning_amber,
          ),

          const SizedBox(height: 20),

          // ==================================
          // FUTURE IoT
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
                      "Future PLC/IoT integration can provide live machine values on this screen.",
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

            const SizedBox(height: 7),

            Text(
              title,
              textAlign:
              TextAlign.center,

              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontWeight:
                FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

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
  // INFO CARD
  // ============================================

  Widget _infoCard(
      String title,
      String value,
      IconData icon,
      ) {
    return Card(
      margin:
      const EdgeInsets.only(
        bottom: 12,
      ),

      child: ListTile(
        leading: Icon(icon),

        title: Text(
          title,
          style: const TextStyle(
            color: Colors.grey,
          ),
        ),

        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight:
            FontWeight.bold,
          ),
        ),
      ),
    );
  }
}