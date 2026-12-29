import 'breakdown_data.dart';
import 'machine_data.dart';

class DashboardData {
  // =========================
  // TOTAL PRODUCTION
  // =========================

  static int totalProduction(String factoryId) {
    int total = 0;

    final machines =
    MachineData.getMachinesByFactory(factoryId);

    for (final machine in machines) {
      total +=
          int.tryParse(
            machine["production"]?.toString() ?? "0",
          ) ??
              0;
    }

    return total;
  }

  // =========================
  // TOTAL TARGET
  // =========================

  static int totalTarget(String factoryId) {
    int total = 0;

    final machines =
    MachineData.getMachinesByFactory(factoryId);

    for (final machine in machines) {
      total +=
          int.tryParse(
            machine["target"]?.toString() ?? "0",
          ) ??
              0;
    }

    return total;
  }

  // =========================
  // TOTAL REJECT
  // =========================

  static int totalReject(String factoryId) {
    int total = 0;

    final machines =
    MachineData.getMachinesByFactory(factoryId);

    for (final machine in machines) {
      total +=
          int.tryParse(
            machine["reject"]?.toString() ?? "0",
          ) ??
              0;
    }

    return total;
  }

  // =========================
  // GOOD PRODUCTION
  // =========================

  static int goodProduction(String factoryId) {
    final production =
    totalProduction(factoryId);

    final reject =
    totalReject(factoryId);

    return production - reject;
  }

  // =========================
  // ACHIEVEMENT %
  // =========================

  static double achievement(String factoryId) {
    final target =
    totalTarget(factoryId);

    final production =
    totalProduction(factoryId);

    if (target == 0) {
      return 0;
    }

    return (production / target) * 100;
  }

  // =========================
  // BREAKDOWNS
  // =========================

  static int totalBreakdowns(String factoryId) {
    return BreakdownData.records.where(
          (record) =>
      record["factoryId"] == factoryId,
    ).length;
  }

  // =========================
  // RUNNING MACHINES
  // =========================

  static int runningMachines(String factoryId) {
    return MachineData
        .getMachinesByFactory(factoryId)
        .where(
          (machine) =>
      machine["status"] == "RUNNING",
    )
        .length;
  }

  // =========================
  // STOPPED MACHINES
  // =========================

  static int stoppedMachines(String factoryId) {
    return MachineData
        .getMachinesByFactory(factoryId)
        .where(
          (machine) =>
      machine["status"] == "STOPPED",
    )
        .length;
  }

  // =========================
  // MAINTENANCE MACHINES
  // =========================

  static int maintenanceMachines(
      String factoryId,
      ) {
    return MachineData
        .getMachinesByFactory(factoryId)
        .where(
          (machine) =>
      machine["status"] == "MAINTENANCE",
    )
        .length;
  }

  // ==================================================
  // ALERTS
  // ==================================================

  static List<Map<String, String>> getAlerts(
      String factoryId,
      ) {
    final List<Map<String, String>> alerts = [];

    final machines =
    MachineData.getMachinesByFactory(factoryId);

    // ================================================
    // MACHINE STATUS ALERTS
    // ================================================

    for (final machine in machines) {
      final machineName =
          machine["machine"]?.toString() ??
              "Unknown";

      final line =
          machine["line"]?.toString() ??
              "Unknown";

      final status =
          machine["status"]?.toString() ??
              "UNKNOWN";

      final reason =
          machine["downtimeReason"]?.toString() ??
              "No reason available";

      final downtime =
          machine["downtime"]?.toString() ??
              "0 hrs";

      // STOPPED
      if (status == "STOPPED") {
        alerts.add({
          "type": "STOPPED",
          "machine": machineName,
          "line": line,
          "title": "$machineName Stopped",
          "message": reason,
          "details": "Downtime: $downtime",
          "priority": "HIGH",
        });
      }

      // MAINTENANCE
      if (status == "MAINTENANCE") {
        alerts.add({
          "type": "MAINTENANCE",
          "machine": machineName,
          "line": line,
          "title": "$machineName Maintenance",
          "message": reason,
          "details": "Machine under maintenance",
          "priority": "MEDIUM",
        });
      }
    }

    // ================================================
    // BREAKDOWN ALERTS
    // ================================================

    final breakdowns =
    BreakdownData.records.where(
          (record) =>
      record["factoryId"] == factoryId,
    );

    for (final breakdown in breakdowns) {
      alerts.add({
        "type": "BREAKDOWN",
        "machine":
        breakdown["machine"] ?? "Unknown",
        "line":
        breakdown["line"] ?? "Unknown",
        "title": "Breakdown Reported",
        "message":
        breakdown["problemType"] ??
            "Unknown Problem",
        "details":
        breakdown["description"] ??
            "No description",
        "priority": "CRITICAL",
      });
    }

    return alerts;
  }

  // ==================================================
  // CRITICAL ALERT COUNT
  // ==================================================

  static int criticalAlertCount(
      String factoryId,
      ) {
    return getAlerts(factoryId)
        .where(
          (alert) =>
      alert["priority"] == "CRITICAL",
    )
        .length;
  }

  // ==================================================
  // HIGH ALERT COUNT
  // ==================================================

  static int highAlertCount(
      String factoryId,
      ) {
    return getAlerts(factoryId)
        .where(
          (alert) =>
      alert["priority"] == "HIGH",
    )
        .length;
  }

  // ==================================================
  // TOTAL ALERT COUNT
  // ==================================================

  static int totalAlerts(
      String factoryId,
      ) {
    return getAlerts(factoryId).length;
  }

  // ==================================================
  // TARGET STATUS
  // ==================================================

  static String targetStatus(
      String factoryId,
      ) {
    final value =
    achievement(factoryId);

    if (value >= 100) {
      return "TARGET ACHIEVED";
    }

    if (value >= 80) {
      return "ON TRACK";
    }

    if (value >= 60) {
      return "BELOW TARGET";
    }

    return "CRITICAL";
  }
}