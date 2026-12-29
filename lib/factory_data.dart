class FactoryData {
  static final List<Map<String, dynamic>> factories = [
    {
      "id": "F-01",
      "name": "Factory A",
      "location": "Production Unit 1",
      "lines": [
        {
          "id": "L-01",
          "name": "Line 1",
          "machines": ["M-01", "M-02"],
        },
        {
          "id": "L-02",
          "name": "Line 2",
          "machines": ["M-03"],
        },
      ],
    },
    {
      "id": "F-02",
      "name": "Factory B",
      "location": "Production Unit 2",
      "lines": [
        {
          "id": "L-01",
          "name": "Line 1",
          "machines": ["M-01", "M-02"],
        },
      ],
    },
  ];
}