import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

/// AppTable — Widget tabel reusable dengan sorting, filter, dan pagination.
///
/// Contoh penggunaan:
/// ```dart
/// AppTable<Map<String, dynamic>>(
///   columns: [
///     AppTableColumn(key: 'nama', label: 'Nama', sortable: true),
///     AppTableColumn(key: 'status', label: 'Status', filterable: true),
///   ],
///   data: dataList,
///   cellBuilder: (row, colKey) => Text(row[colKey]?.toString() ?? '-'),
///   rowsPerPage: 10,
/// )
/// ```
class AppTableColumn {
  final String key;
  final String label;
  final bool sortable;
  final bool filterable;
  final double? width;
  final TextAlign textAlign;

  const AppTableColumn({
    required this.key,
    required this.label,
    this.sortable = false,
    this.filterable = false,
    this.width,
    this.textAlign = TextAlign.left,
  });
}

class AppTable<T> extends StatefulWidget {
  final List<AppTableColumn> columns;
  final List<T> data;
  final Widget Function(T row, String columnKey) cellBuilder;
  final List<T> Function(List<T> data, String key, bool ascending)? onSort;
  final List<T> Function(List<T> data, String query)? onFilter;
  final int rowsPerPage;
  final bool showSearch;
  final String? searchHint;
  final Widget? trailingAction;

  const AppTable({
    super.key,
    required this.columns,
    required this.data,
    required this.cellBuilder,
    this.onSort,
    this.onFilter,
    this.rowsPerPage = 10,
    this.showSearch = true,
    this.searchHint,
    this.trailingAction,
  });

  @override
  State<AppTable<T>> createState() => _AppTableState<T>();
}

class _AppTableState<T> extends State<AppTable<T>> {
  int _currentPage = 0;
  String? _sortKey;
  bool _ascending = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<T> get _processedData {
    List<T> result = List.from(widget.data);
    if (_searchQuery.isNotEmpty && widget.onFilter != null) {
      result = widget.onFilter!(result, _searchQuery);
    }
    if (_sortKey != null && widget.onSort != null) {
      result = widget.onSort!(result, _sortKey!, _ascending);
    }
    return result;
  }

  List<T> get _pagedData {
    final start = _currentPage * widget.rowsPerPage;
    final end = (start + widget.rowsPerPage).clamp(0, _processedData.length);
    return _processedData.sublist(start, end);
  }

  int get _totalPages =>
      (_processedData.length / widget.rowsPerPage).ceil().clamp(1, 9999);

  void _handleSort(String key) {
    setState(() {
      if (_sortKey == key) {
        _ascending = !_ascending;
      } else {
        _sortKey = key;
        _ascending = true;
      }
      _currentPage = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showSearch || widget.trailingAction != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                if (widget.showSearch)
                  Expanded(
                    child: _SearchField(
                      controller: _searchController,
                      hint: widget.searchHint ?? 'Cari data...',
                      onChanged: (val) {
                        setState(() {
                          _searchQuery = val;
                          _currentPage = 0;
                        });
                      },
                    ),
                  ),
                if (widget.trailingAction != null) ...[
                  const SizedBox(width: 12),
                  widget.trailingAction!,
                ],
              ],
            ),
          ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(AppColors.surfaceVariant),
                headingTextStyle: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
                dataTextStyle: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
                dividerThickness: 1,
                columnSpacing: 24,
                horizontalMargin: 16,
                columns: widget.columns.map((col) {
                  return DataColumn(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(col.label),
                        if (col.sortable) ...[
                          const SizedBox(width: 4),
                          Icon(
                            _sortKey == col.key
                                ? (_ascending
                                    ? LucideIcons.arrowUp
                                    : LucideIcons.arrowDown)
                                : LucideIcons.chevronsUpDown,
                            size: 14,
                            color: _sortKey == col.key
                                ? AppColors.primary
                                : AppColors.textTertiary,
                          ),
                        ],
                      ],
                    ),
                    onSort: col.sortable ? (_, __) => _handleSort(col.key) : null,
                  );
                }).toList(),
                rows: _pagedData.isEmpty
                    ? [
                        DataRow(cells: [
                          DataCell(
                            SizedBox(
                              width: 300,
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 24),
                                  child: Text(
                                    'Tidak ada data',
                                    style: GoogleFonts.poppins(
                                        color: AppColors.textTertiary, fontSize: 13),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          ...List.generate(
                            widget.columns.length - 1,
                            (_) => const DataCell(SizedBox.shrink()),
                          ),
                        ]),
                      ]
                    : _pagedData.map((row) {
                        return DataRow(
                          cells: widget.columns
                              .map((col) => DataCell(widget.cellBuilder(row, col.key)))
                              .toList(),
                        );
                      }).toList(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _PaginationBar(
          currentPage: _currentPage,
          totalPages: _totalPages,
          totalItems: _processedData.length,
          rowsPerPage: widget.rowsPerPage,
          onPageChanged: (page) => setState(() => _currentPage = page),
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;

  const _SearchField({
    required this.controller,
    required this.hint,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.poppins(fontSize: 13, color: AppColors.textTertiary),
          prefixIcon: const Icon(LucideIcons.search, size: 18, color: AppColors.textTertiary),
          filled: true,
          fillColor: AppColors.surfaceVariant,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
        ),
      ),
    );
  }
}

class _PaginationBar extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int rowsPerPage;
  final ValueChanged<int> onPageChanged;

  const _PaginationBar({
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.rowsPerPage,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final start = totalItems == 0 ? 0 : currentPage * rowsPerPage + 1;
    final end = ((currentPage + 1) * rowsPerPage).clamp(0, totalItems);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Menampilkan $start–$end dari $totalItems data',
          style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
        ),
        Row(
          children: [
            _PageBtn(
              icon: LucideIcons.chevronsLeft,
              enabled: currentPage > 0,
              onTap: () => onPageChanged(0),
            ),
            _PageBtn(
              icon: LucideIcons.chevronLeft,
              enabled: currentPage > 0,
              onTap: () => onPageChanged(currentPage - 1),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '${currentPage + 1} / $totalPages',
                style: GoogleFonts.poppins(
                    fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
            _PageBtn(
              icon: LucideIcons.chevronRight,
              enabled: currentPage < totalPages - 1,
              onTap: () => onPageChanged(currentPage + 1),
            ),
            _PageBtn(
              icon: LucideIcons.chevronsRight,
              enabled: currentPage < totalPages - 1,
              onTap: () => onPageChanged(totalPages - 1),
            ),
          ],
        ),
      ],
    );
  }
}

class _PageBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _PageBtn({required this.icon, required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 32,
        height: 32,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: enabled ? AppColors.surfaceVariant : AppColors.border,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: 16,
            color: enabled ? AppColors.textSecondary : AppColors.textTertiary),
      ),
    );
  }
}
