class MachineData {
  static final List<Map<String, dynamic>> machines = [
    // =========================
    // FACTORY A
    // =========================

    {
      "factoryId": "F-01",
      "line": "L-01",
      "machine": "M-01",
      "status": "RUNNING",
      "operator": "Manish",
      "shift": "Night",
      "production": "1250",
      "reject": "15",
      "target": "1500",
      "efficiency": "98.8%",
      "runtime": "10 hrs",
      "downtime": "2 hrs",
      "downtimeReason": "Sensor Problem",
    },
    {
      "factoryId": "F-01",
      "line": "L-01",
      "machine": "M-02",
      "status": "STOPPED",
      "operator": "Amit",
      "shift": "Day",
      "production": "980",
      "reject": "40",
      "target": "1200",
      "efficiency": "95.9%",
      "runtime": "7 hrs",
      "downtime": "3 hrs",
      "downtimeReason": "Motor Problem",
    },
    {
      "factoryId": "F-01",
      "line": "L-02",
      "machine": "M-03",
      "status": "MAINTENANCE",
      "operator": "Rahul",
      "shift": "Day",
      "production": "1100",
      "reject": "20",
      "target": "1300",
      "efficiency": "98.2%",
      "runtime": "5 hrs",
      "downtime": "4 hrs",
      "downtimeReason": "Preventive Maintenance",
    },

    // =========================
    // FACTORY B
    // =========================

    {
      "factoryId": "F-02",
      "line": "L-01",
      "machine": "M-01",
      "status": "RUNNING",
      "operator": "Operator B1",
      "shift": "Day",
      "production": "1450",
      "reject": "18",
      "target": "1600",
      "efficiency": "97.5%",
      "runtime": "11 hrs",
      "downtime": "1 hr",
      "downtimeReason": "No Major Issue",
    },
    {
      "factoryId": "F-02",
      "line": "L-01",
      "machine": "M-02",
      "status": "STOPPED",
      "operator": "Operator B2",
      "shift": "Night",
      "production": "890",
      "reject": "25",
      "target": "1200",
      "efficiency": "92.4%",
      "runtime": "6 hrs",
      "downtime": "4 hrs",
      "downtimeReason": "Conveyor Problem",
    },
  ];

  static List<Map<String, dynamic>> getMachinesByFactory(
      String factoryId,
      ) {
    return machines
        .where(
          (machine) =>
      machine["factoryId"] == factoryId,
    )
        .toList();
  }

  static List<Map<String, dynamic>> getMachinesByLine(
      String factoryId,
      String lineId,
      ) {
    return machines
        .where(
          (machine) =>
      machine["factoryId"] == factoryId &&
          machine["line"] == lineId,
    )
        .toList();
  }
}