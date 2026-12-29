class LiveMachineData {
  // ==========================================
  // LIVE MACHINE DATA
  // ==========================================

  static final Map<String, Map<String, dynamic>> data = {
    "M-01": {
      "status": "RUNNING",
      "production": 1250,
      "target": 1500,
      "reject": 15,
      "efficiency": 98.8,
      "runtime": "10 hrs",
      "downtime": "2 hrs",
      "downtimeReason": "Sensor Problem",
      "operator": "Manish",
      "shift": "Night",
      "plcConnected": false,
    },

    "M-02": {
      "status": "STOPPED",
      "production": 980,
      "target": 1200,
      "reject": 40,
      "efficiency": 95.9,
      "runtime": "7 hrs",
      "downtime": "3 hrs",
      "downtimeReason": "Motor Problem",
      "operator": "Amit",
      "shift": "Day",
      "plcConnected": false,
    },

    "M-03": {
      "status": "MAINTENANCE",
      "production": 1100,
      "target": 1300,
      "reject": 20,
      "efficiency": 98.2,
      "runtime": "5 hrs",
      "downtime": "4 hrs",
      "downtimeReason":
      "Preventive Maintenance",
      "operator": "Rahul",
      "shift": "Day",
      "plcConnected": false,
    },
  };

  // ==========================================
  // GET MACHINE
  // ==========================================

  static Map<String, dynamic>? getMachine(
      String machineId,
      ) {
    return data[machineId];
  }

  // ==========================================
  // UPDATE MACHINE
  // ==========================================

  static void updateMachine(
      String machineId, {
        String? status,
        int? production,
        int? target,
        int? reject,
        double? efficiency,
        String? runtime,
        String? downtime,
        String? downtimeReason,
        String? operator,
        String? shift,
        bool? plcConnected,
      }) {
    final machine = data[machineId];

    if (machine == null) {
      return;
    }

    if (status != null) {
      machine["status"] = status;
    }

    if (production != null) {
      machine["production"] = production;
    }

    if (target != null) {
      machine["target"] = target;
    }

    if (reject != null) {
      machine["reject"] = reject;
    }

    if (efficiency != null) {
      machine["efficiency"] = efficiency;
    }

    if (runtime != null) {
      machine["runtime"] = runtime;
    }

    if (downtime != null) {
      machine["downtime"] = downtime;
    }

    if (downtimeReason != null) {
      machine["downtimeReason"] =
          downtimeReason;
    }

    if (operator != null) {
      machine["operator"] = operator;
    }

    if (shift != null) {
      machine["shift"] = shift;
    }

    if (plcConnected != null) {
      machine["plcConnected"] =
          plcConnected;
    }
  }
}