class HandoverData {
  static final List<Map<String, String>> records = [
    {
      "factoryId": "F-01",
      "line": "L-01",
      "machine": "M-01",
      "operator": "Manish",
      "shift": "Day",
      "target": "1500 pcs",
      "production": "1250 pcs",
      "reject": "15 pcs",
      "goodProduction": "1235 pcs",
      "achievement": "83.3%",
      "downtime": "2 hrs",
      "reason": "Sensor Problem",
      "remarks": "Machine running normally.",
      "dateTime": "2026-08-15 10:00",
    },
  ];

  static List<Map<String, String>> get handovers =>
      records;

  static void addHandover({
    required String factoryId,
    required String line,
    required String machine,
    required String operator,
    required String shift,
    required String target,
    required String production,
    required String reject,
    required String goodProduction,
    required String achievement,
    required String downtime,
    required String reason,
    required String remarks,
    required String dateTime,
  }) {
    records.insert(0, {
      "factoryId": factoryId,
      "line": line,
      "machine": machine,
      "operator": operator,
      "shift": shift,
      "target": target,
      "production": production,
      "reject": reject,
      "goodProduction": goodProduction,
      "achievement": achievement,
      "downtime": downtime,
      "reason": reason,
      "remarks": remarks,
      "dateTime": dateTime,
    });
  }

  static List<Map<String, String>> getByFactory(
      String factoryId,
      ) {
    return records
        .where(
          (record) =>
      record["factoryId"] == factoryId,
    )
        .toList();
  }

  static void removeHandover(int index) {
    if (index >= 0 &&
        index < records.length) {
      records.removeAt(index);
    }
  }

  static void clearAll() {
    records.clear();
  }
}