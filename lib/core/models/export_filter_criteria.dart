import 'package:flutter/material.dart';

/// Enhanced filter criteria model for export functionality
/// Supports filtering by account, category, transaction type, and date range
class ExportFilterCriteria {
  /// List of account IDs to include in export (null means all accounts)
  final List<int>? accountIds;

  /// List of categories to include in export (null means all categories)
  final List<String>? categories;

  /// Transaction type filter (null means both expenses and income)
  final TransactionType? transactionType;

  /// Date range filter (null means all dates)
  final DateTimeRange? dateRange;

  /// Minimum amount filter (null means no minimum)
  final double? minAmount;

  /// Maximum amount filter (null means no maximum)
  final double? maxAmount;

  /// Sort order for the exported data
  final SortOrder sortOrder;

  /// Sort field for organizing data
  final SortField sortField;

  /// Include deleted transactions in export
  final bool includeDeleted;

  /// Constructor with all optional parameters
  const ExportFilterCriteria({
    this.accountIds,
    this.categories,
    this.transactionType,
    this.dateRange,
    this.minAmount,
    this.maxAmount,
    this.sortOrder = SortOrder.descending,
    this.sortField = SortField.date,
    this.includeDeleted = false,
  });

  /// Create criteria for all data (no filters)
  factory ExportFilterCriteria.all() {
    return const ExportFilterCriteria();
  }

  /// Create criteria for expenses only
  factory ExportFilterCriteria.expensesOnly({
    List<int>? accountIds,
    List<String>? categories,
    DateTimeRange? dateRange,
    double? minAmount,
    double? maxAmount,
    SortOrder sortOrder = SortOrder.descending,
    SortField sortField = SortField.date,
  }) {
    return ExportFilterCriteria(
      accountIds: accountIds,
      categories: categories,
      transactionType: TransactionType.expense,
      dateRange: dateRange,
      minAmount: minAmount,
      maxAmount: maxAmount,
      sortOrder: sortOrder,
      sortField: sortField,
    );
  }

  /// Create criteria for income only
  factory ExportFilterCriteria.incomeOnly({
    List<int>? accountIds,
    List<String>? categories,
    DateTimeRange? dateRange,
    double? minAmount,
    double? maxAmount,
    SortOrder sortOrder = SortOrder.descending,
    SortField sortField = SortField.date,
  }) {
    return ExportFilterCriteria(
      accountIds: accountIds,
      categories: categories,
      transactionType: TransactionType.income,
      dateRange: dateRange,
      minAmount: minAmount,
      maxAmount: maxAmount,
      sortOrder: sortOrder,
      sortField: sortField,
    );
  }

  /// Check if criteria has any filters applied
  bool get hasFilters {
    return accountIds != null ||
           categories != null ||
           transactionType != null ||
           dateRange != null ||
           minAmount != null ||
           maxAmount != null ||
           includeDeleted;
  }

  /// Get human-readable description of the criteria
  String getDescription(String locale) {
    final descriptions = <String>[];

    if (accountIds != null && accountIds!.isNotEmpty) {
      descriptions.add('${_getLocalizedText('accounts', locale)}: ${accountIds!.length}');
    }

    if (categories != null && categories!.isNotEmpty) {
      descriptions.add('${_getLocalizedText('categories', locale)}: ${categories!.length}');
    }

    if (transactionType != null) {
      descriptions.add(_getLocalizedText(
        transactionType == TransactionType.expense ? 'expenses_only' : 'income_only',
        locale,
      ));
    }

    if (dateRange != null) {
      descriptions.add('${_getLocalizedText('date_range', locale)}: '
        '${_formatDateRange(dateRange!, locale)}');
    }

    if (minAmount != null || maxAmount != null) {
      final minText = minAmount != null ? '${minAmount!.toStringAsFixed(2)}' : '0';
      final maxText = maxAmount != null ? maxAmount!.toStringAsFixed(2) : '∞';
      descriptions.add('${_getLocalizedText('amount_range', locale)}: $minText - $maxText');
    }

    if (includeDeleted) {
      descriptions.add(_getLocalizedText('include_deleted', locale));
    }

    return descriptions.isEmpty 
        ? _getLocalizedText('all_data', locale)
        : descriptions.join(', ');
  }

  /// Convert criteria to JSON for persistence
  Map<String, dynamic> toJson() {
    return {
      'accountIds': accountIds,
      'categories': categories,
      'transactionType': transactionType?.name,
      'dateRange': dateRange != null ? {
        'start': dateRange!.start.toIso8601String(),
        'end': dateRange!.end.toIso8601String(),
      } : null,
      'minAmount': minAmount,
      'maxAmount': maxAmount,
      'sortOrder': sortOrder.name,
      'sortField': sortField.name,
      'includeDeleted': includeDeleted,
    };
  }

  /// Create criteria from JSON
  factory ExportFilterCriteria.fromJson(Map<String, dynamic> json) {
    return ExportFilterCriteria(
      accountIds: (json['accountIds'] as List<dynamic>?)?.cast<int>(),
      categories: (json['categories'] as List<dynamic>?)?.cast<String>(),
      transactionType: json['transactionType'] != null 
          ? TransactionType.values.firstWhere(
              (type) => type.name == json['transactionType'],
              orElse: () => TransactionType.both,
            )
          : null,
      dateRange: json['dateRange'] != null ? DateTimeRange(
        start: DateTime.parse(json['dateRange']['start']),
        end: DateTime.parse(json['dateRange']['end']),
      ) : null,
      minAmount: json['minAmount']?.toDouble(),
      maxAmount: json['maxAmount']?.toDouble(),
      sortOrder: SortOrder.values.firstWhere(
        (order) => order.name == json['sortOrder'],
        orElse: () => SortOrder.descending,
      ),
      sortField: SortField.values.firstWhere(
        (field) => field.name == json['sortField'],
        orElse: () => SortField.date,
      ),
      includeDeleted: json['includeDeleted'] ?? false,
    );
  }

  /// Create a copy with updated values
  ExportFilterCriteria copyWith({
    List<int>? accountIds,
    List<String>? categories,
    TransactionType? transactionType,
    DateTimeRange? dateRange,
    double? minAmount,
    double? maxAmount,
    SortOrder? sortOrder,
    SortField? sortField,
    bool? includeDeleted,
  }) {
    return ExportFilterCriteria(
      accountIds: accountIds ?? this.accountIds,
      categories: categories ?? this.categories,
      transactionType: transactionType ?? this.transactionType,
      dateRange: dateRange ?? this.dateRange,
      minAmount: minAmount ?? this.minAmount,
      maxAmount: maxAmount ?? this.maxAmount,
      sortOrder: sortOrder ?? this.sortOrder,
      sortField: sortField ?? this.sortField,
      includeDeleted: includeDeleted ?? this.includeDeleted,
    );
  }

  String _getLocalizedText(String key, String locale) {
    // This would integrate with your localization system
    const Map<String, Map<String, String>> translations = {
      'en': {
        'accounts': 'Accounts',
        'categories': 'Categories',
        'expenses_only': 'Expenses Only',
        'income_only': 'Income Only',
        'date_range': 'Date Range',
        'amount_range': 'Amount Range',
        'include_deleted': 'Include Deleted',
        'all_data': 'All Data',
      },
      'ps': {
        'accounts': 'حسابونه',
        'categories': 'کټګوري',
        'expenses_only': 'یوازې لګښتونه',
        'income_only': 'یوازې عواید',
        'date_range': 'نیټه سلسله',
        'amount_range': 'د پیسو اندازه',
        'include_deleted': 'ړنګ شوي شامل کړه',
        'all_data': 'ټول معلومات',
      },
      'fa': {
        'accounts': 'حساب‌ها',
        'categories': 'دسته‌بندی',
        'expenses_only': 'فقط مخارج',
        'income_only': 'فقط درآمد',
        'date_range': 'محدوده تاریخ',
        'amount_range': 'محدوده مبلغ',
        'include_deleted': 'شامل کردن حذف شده‌ها',
        'all_data': 'تمام اطلاعات',
      },
    };

    return translations[locale]?[key] ?? translations['en']?[key] ?? key;
  }

  String _formatDateRange(DateTimeRange range, String locale) {
    // This would integrate with your date formatting system
    final startStr = '${range.start.day}/${range.start.month}/${range.start.year}';
    final endStr = '${range.end.day}/${range.end.month}/${range.end.year}';
    return '$startStr - $endStr';
  }

  @override
  String toString() {
    return 'ExportFilterCriteria{'
        'accountIds: $accountIds, '
        'categories: $categories, '
        'transactionType: $transactionType, '
        'dateRange: $dateRange, '
        'minAmount: $minAmount, '
        'maxAmount: $maxAmount, '
        'sortOrder: $sortOrder, '
        'sortField: $sortField, '
        'includeDeleted: $includeDeleted'
        '}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExportFilterCriteria &&
          runtimeType == other.runtimeType &&
          accountIds == other.accountIds &&
          categories == other.categories &&
          transactionType == other.transactionType &&
          dateRange == other.dateRange &&
          minAmount == other.minAmount &&
          maxAmount == other.maxAmount &&
          sortOrder == other.sortOrder &&
          sortField == other.sortField &&
          includeDeleted == other.includeDeleted;

  @override
  int get hashCode =>
      accountIds.hashCode ^
      categories.hashCode ^
      transactionType.hashCode ^
      dateRange.hashCode ^
      minAmount.hashCode ^
      maxAmount.hashCode ^
      sortOrder.hashCode ^
      sortField.hashCode ^
      includeDeleted.hashCode;
}

/// Transaction type enum
enum TransactionType {
  /// Include both expenses and income
  both,
  /// Include only expenses
  expense,
  /// Include only income
  income,
}

/// Sort order enum
enum SortOrder {
  /// Ascending order
  ascending,
  /// Descending order
  descending,
}

/// Sort field enum
enum SortField {
  /// Sort by date
  date,
  /// Sort by amount
  amount,
  /// Sort by category
  category,
  /// Sort by account
  account,
  /// Sort by title
  title,
}