import 'dart:io';

import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

import 'order_by_action.dart';
import 'where_action.dart';

class AdvancedCustomFilterPage extends StatefulWidget {
  const AdvancedCustomFilterPage({
    super.key,
    required this.builder,
  });

  final Widget Function(BuildContext context, CustomFilter filter) builder;

  @override
  State<AdvancedCustomFilterPage> createState() =>
      _AdvancedCustomFilterPageState();
}

class _AdvancedCustomFilterPageState extends State<AdvancedCustomFilterPage> {
  List<WhereConditionItem> _where = [];
  List<OrderByItem> _orderBy = [
    OrderByItem.named(
      column: CustomColumns.base.createDate,
      isAsc: false,
    ),
  ];

  // Album title filter — iOS/macOS only.
  // Kept as a separate field because AlbumTitleWhereCondition is not a
  // column-based predicate and cannot be entered via the generic Where dialog.
  String _albumTitleOperator = '==';
  String _albumTitleValue = '';

  late CustomFilter filter;

  @override
  void initState() {
    super.initState();
    filter = _createFilter();
  }

  AdvancedCustomFilter _createFilter() {
    final where = List<WhereConditionItem>.from(_where);
    if (_isDarwin && _albumTitleValue.isNotEmpty) {
      where.add(
        AlbumTitleWhereCondition(
          operator: _albumTitleOperator,
          value: _albumTitleValue,
        ),
      );
    }
    return AdvancedCustomFilter(orderBy: _orderBy, where: where);
  }

  bool get _isDarwin => Platform.isIOS || Platform.isMacOS;

  void _rebuild() {
    if (!mounted) return;
    setState(() {
      filter = _createFilter();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Advanced Custom Filter Example'),
        actions: [
          WhereAction(
            items: _where,
            onChanged: (value) {
              if (!mounted) return;
              setState(() {
                _where = value;
                filter = _createFilter();
              });
            },
          ),
          OrderByAction(
            items: _orderBy,
            onChanged: (values) {
              if (!mounted) return;
              setState(() {
                _orderBy = values;
                filter = _createFilter();
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (_isDarwin) _buildAlbumTitleFilter(),
          Expanded(
            child: widget.builder(context, filter),
          ),
        ],
      ),
    );
  }

  /// A compact bar that lets the user filter assets by album title.
  /// Only shown on iOS / macOS where [AlbumTitleWhereCondition] is supported.
  Widget _buildAlbumTitleFilter() {
    const operators = ['==', '!=', 'CONTAINS[c]', 'BEGINSWITH[c]', 'ENDSWITH[c]'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          const Text('Album title:'),
          const SizedBox(width: 8),
          DropdownButton<String>(
            value: _albumTitleOperator,
            items: operators
                .map((op) => DropdownMenuItem(value: op, child: Text(op)))
                .toList(),
            onChanged: (op) {
              if (op == null) return;
              _albumTitleOperator = op;
              _rebuild();
            },
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'e.g. Recents',
                isDense: true,
              ),
              onChanged: (v) {
                _albumTitleValue = v.trim();
                _rebuild();
              },
            ),
          ),
        ],
      ),
    );
  }
}
