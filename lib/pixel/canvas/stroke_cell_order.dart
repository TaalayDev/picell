import 'dart:typed_data';

import '../pixel_point.dart';

/// Orders a fixed-size batch of in-bounds cells without reordering the stroke.
/// Two stable counting passes avoid per-chunk copies and comparator calls.
class StrokeCellOrder {
  StrokeCellOrder(int size)
      : assert(size > 0 && size <= 65535),
        _byColumn = Uint16List(size),
        _byRow = Uint16List(size);

  final Uint16List _byColumn;
  final Uint16List _byRow;
  Uint16List _columns = Uint16List(0);
  Uint16List _rows = Uint16List(0);

  /// Returns offsets relative to [first], valid until the next call.
  Uint16List rowMajor(List<PixelPoint<int>> cells, int first, int width, int height) {
    if (_columns.length < width) _columns = Uint16List(width);
    if (_rows.length < height) _rows = Uint16List(height);
    _columns.fillRange(0, width, 0);
    _rows.fillRange(0, height, 0);
    for (var i = 0; i < _byRow.length; i++) {
      final cell = cells[first + i];
      _columns[cell.x]++;
      _rows[cell.y]++;
    }
    _toOffsets(_columns, width);
    _toOffsets(_rows, height);
    for (var i = 0; i < _byColumn.length; i++) {
      _byColumn[_columns[cells[first + i].x]++] = i;
    }
    for (final i in _byColumn) {
      _byRow[_rows[cells[first + i].y]++] = i;
    }
    return _byRow;
  }

  void _toOffsets(Uint16List counts, int length) {
    var start = 0;
    for (var i = 0; i < length; i++) {
      final count = counts[i];
      counts[i] = start;
      start += count;
    }
  }
}
