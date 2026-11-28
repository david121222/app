/// 统一分页结果（后端 PageResult：records/page/pageSize/total）。
class PageResult<T> {
  PageResult({
    required this.records,
    required this.page,
    required this.pageSize,
    required this.total,
  });

  final List<T> records;
  final int page;
  final int pageSize;
  final int total;

  bool get hasMore => records.isNotEmpty && page * pageSize < total;

  factory PageResult.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonRecord,
  ) {
    return PageResult<T>(
      records: ((json['records'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(fromJsonRecord)
          .toList(),
      page: (json['page'] as num?)?.toInt() ?? 1,
      pageSize: (json['pageSize'] as num?)?.toInt() ?? 20,
      total: (json['total'] as num?)?.toInt() ?? 0,
    );
  }
}
