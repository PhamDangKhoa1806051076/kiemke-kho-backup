enum UnitCategory {
  temperature('Nhiệt độ'),
  mass('Khối lượng'),
  length('Độ dài'),
  area('Diện tích'),
  volume('Thể tích');

  const UnitCategory(this.label);

  final String label;
}
