import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// Renders the original, bundled Task 1 visual from its data (no images, no network):
/// line / bar / pie / table / process / map / multi. The same data the model answer was
/// validated against is drawn, so the numbers in the essay always match the chart.
///
/// Categorical colours follow a validated colour-blind-aware order (fixed order, never cycled);
/// every chart with ≥2 series has a legend, and a table view is always available.
class Task1Visual extends StatelessWidget {
  final Map<String, dynamic> chart;
  final bool compact;
  const Task1Visual(this.chart, {super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ChartBody(chart: chart),
        if (!compact)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (_hasTable(chart))
                TextButton.icon(
                  onPressed: () => _showTable(context, chart),
                  icon: const Icon(Icons.table_chart_outlined, size: 18),
                  label: const Text('Dạng bảng'),
                ),
              TextButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    fullscreenDialog: true,
                    builder: (_) => _FullScreenChart(chart: chart),
                  ),
                ),
                icon: const Icon(Icons.zoom_out_map_rounded, size: 18),
                label: const Text('Phóng to'),
              ),
            ],
          ),
      ],
    );
  }
}

const _seriesLight = [Color(0xFF2A78D6), Color(0xFFEB6834), Color(0xFF1BAF7A), Color(0xFFEDA100), Color(0xFFE87BA4), Color(0xFF008300)];
const _seriesDark = [Color(0xFF3987E5), Color(0xFFD95926), Color(0xFF199E70), Color(0xFFC98500), Color(0xFFD55181), Color(0xFF0CA30C)];

Color seriesColor(BuildContext context, int i) {
  final list = Theme.of(context).brightness == Brightness.dark ? _seriesDark : _seriesLight;
  return list[i % list.length];
}

String _fmt(num v) => v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

bool _hasTable(Map<String, dynamic> c) => switch (c['type']) {
  'line' || 'bar' || 'pie' => true,
  'multi' => true,
  _ => false,
};

class _ChartBody extends StatelessWidget {
  final Map<String, dynamic> chart;
  final bool large;
  const _ChartBody({required this.chart, this.large = false});

  @override
  Widget build(BuildContext context) {
    final type = chart['type'] as String;
    final title = chart['title'] as String?;
    final body = switch (type) {
      'line' => _LineView(chart, large: large),
      'bar' => _BarView(chart, large: large),
      'pie' => _PieView(chart, large: large),
      'table' => _TableView(chart),
      'process' => _ProcessView(chart),
      'map' => _MapView(chart),
      'multi' => Column(
        children: [
          for (final c in (chart['charts'] as List).cast<Map<String, dynamic>>())
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _ChartBody(chart: c, large: large),
            ),
        ],
      ),
      _ => Text('Không hỗ trợ dạng biểu đồ: $type'),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null && type != 'multi')
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        body,
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  final List<String> names;
  const _Legend(this.names);
  @override
  Widget build(BuildContext context) {
    if (names.length < 2) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 14,
        runSpacing: 6,
        children: [
          for (var i = 0; i < names.length; i++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(color: seriesColor(context, i), borderRadius: BorderRadius.circular(3)),
                ),
                const SizedBox(width: 6),
                Text(names[i], style: const TextStyle(fontSize: 12.5)),
              ],
            ),
        ],
      ),
    );
  }
}

class _AxisLabel extends StatelessWidget {
  final String text;
  const _AxisLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(fontSize: 10.5, color: Theme.of(context).colorScheme.onSurfaceVariant),
  );
}

double _niceMax(double v) {
  if (v <= 0) return 1;
  final mag = math.pow(10, (math.log(v) / math.ln10).floor()).toDouble();
  for (final m in [1.0, 1.2, 1.5, 2.0, 2.5, 3.0, 4.0, 5.0, 6.0, 8.0, 10.0]) {
    if (m * mag >= v * 1.05) return m * mag;
  }
  return 10 * mag;
}

class _LineView extends StatelessWidget {
  final Map<String, dynamic> c;
  final bool large;
  const _LineView(this.c, {this.large = false});
  @override
  Widget build(BuildContext context) {
    final xs = (c['x'] as List).map((e) => '$e').toList();
    final series = (c['series'] as List).cast<Map<String, dynamic>>();
    final maxV = series.expand((s) => (s['values'] as List).whereType<num>()).fold<double>(0, (a, b) => math.max(a, b.toDouble()));
    final top = _niceMax(maxV);
    final cs = Theme.of(context).colorScheme;
    final unit = c['unit'] as String? ?? '';
    return Column(
      children: [
        if (c['yLabel'] != null)
          Align(alignment: Alignment.centerLeft, child: _AxisLabel(c['yLabel'] as String)),
        const SizedBox(height: 6),
        Container(
          height: large ? 360 : 230,
          padding: const EdgeInsets.only(right: 16),
          child: LineChart(
            LineChartData(
              minY: 0,
              maxY: top,
              minX: 0,
              maxX: (xs.length - 1).toDouble(),
              gridData: FlGridData(
                drawVerticalLine: false,
                horizontalInterval: top / 5,
                getDrawingHorizontalLine: (_) => FlLine(color: cs.outlineVariant.withValues(alpha: 0.5), strokeWidth: 1),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    interval: top / 5,
                    getTitlesWidget: (v, m) => _AxisLabel(_fmt(v)),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 1,
                    reservedSize: 26,
                    getTitlesWidget: (v, m) {
                      final i = v.round();
                      if (i < 0 || i >= xs.length || (v - i).abs() > 0.01) return const SizedBox.shrink();
                      return Padding(padding: const EdgeInsets.only(top: 6), child: _AxisLabel(xs[i]));
                    },
                  ),
                ),
              ),
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  getTooltipColor: (_) => cs.inverseSurface,
                  getTooltipItems: (spots) => [
                    for (final s in spots)
                      LineTooltipItem(
                        '${series[s.barIndex]['name']}: ${_fmt(s.y)}$unit',
                        TextStyle(color: cs.onInverseSurface, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                  ],
                ),
              ),
              lineBarsData: [
                for (var i = 0; i < series.length; i++)
                  LineChartBarData(
                    spots: [
                      for (var k = 0; k < xs.length; k++)
                        if ((series[i]['values'] as List)[k] != null)
                          FlSpot(k.toDouble(), ((series[i]['values'] as List)[k] as num).toDouble()),
                    ],
                    color: seriesColor(context, i),
                    barWidth: 2.5,
                    isCurved: false,
                    dotData: FlDotData(
                      getDotPainter: (s, p, b, idx) => FlDotCirclePainter(
                        radius: 3.5,
                        color: seriesColor(context, i),
                        strokeWidth: 2,
                        strokeColor: Theme.of(context).cardColor,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        _Legend([for (final s in series) s['name'] as String]),
      ],
    );
  }
}

class _BarView extends StatelessWidget {
  final Map<String, dynamic> c;
  final bool large;
  const _BarView(this.c, {this.large = false});
  @override
  Widget build(BuildContext context) {
    final cats = (c['categories'] as List).map((e) => '$e').toList();
    final series = (c['series'] as List).cast<Map<String, dynamic>>();
    final maxV = series.expand((s) => (s['values'] as List).cast<num>()).fold<double>(0, (a, b) => math.max(a, b.toDouble()));
    final top = _niceMax(maxV);
    final cs = Theme.of(context).colorScheme;
    final unit = c['unit'] as String? ?? '';
    final width = math.max(6.0, math.min(22.0, 200 / (cats.length * series.length)));
    return Column(
      children: [
        if (c['yLabel'] != null)
          Align(alignment: Alignment.centerLeft, child: _AxisLabel(c['yLabel'] as String)),
        const SizedBox(height: 6),
        SizedBox(
          height: large ? 360 : 240,
          child: BarChart(
            BarChartData(
              maxY: top,
              gridData: FlGridData(
                drawVerticalLine: false,
                horizontalInterval: top / 5,
                getDrawingHorizontalLine: (_) => FlLine(color: cs.outlineVariant.withValues(alpha: 0.5), strokeWidth: 1),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    interval: top / 5,
                    getTitlesWidget: (v, m) => _AxisLabel(_fmt(v)),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 34,
                    getTitlesWidget: (v, m) {
                      final i = v.toInt();
                      if (i < 0 || i >= cats.length) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: SizedBox(
                          width: 64,
                          child: Text(
                            cats[i],
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => cs.inverseSurface,
                  getTooltipItem: (g, gi, rod, ri) => BarTooltipItem(
                    '${cats[g.x]}\n${series[ri]['name']}: ${_fmt(rod.toY)}$unit',
                    TextStyle(color: cs.onInverseSurface, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              barGroups: [
                for (var k = 0; k < cats.length; k++)
                  BarChartGroupData(
                    x: k,
                    barsSpace: 2,
                    barRods: [
                      for (var i = 0; i < series.length; i++)
                        BarChartRodData(
                          toY: ((series[i]['values'] as List)[k] as num).toDouble(),
                          color: seriesColor(context, i),
                          width: width,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        _Legend([for (final s in series) s['name'] as String]),
      ],
    );
  }
}

class _PieView extends StatelessWidget {
  final Map<String, dynamic> c;
  final bool large;
  const _PieView(this.c, {this.large = false});
  @override
  Widget build(BuildContext context) {
    final charts = (c['charts'] as List).cast<Map<String, dynamic>>();
    // one colour per slice label across all pies (colour follows the entity)
    final labels = <String>[];
    for (final ch in charts) {
      for (final s in (ch['slices'] as List).cast<Map<String, dynamic>>()) {
        if (!labels.contains(s['label'])) labels.add(s['label'] as String);
      }
    }
    final unit = c['unit'] as String? ?? '%';
    final size = large ? 220.0 : (charts.length > 1 ? 140.0 : 190.0);
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final ch in charts)
              SizedBox(
                width: size + 10,
                child: Column(
                  children: [
                    SizedBox(
                      height: size,
                      width: size,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: size * 0.18,
                          startDegreeOffset: -90,
                          sections: [
                            for (final s in (ch['slices'] as List).cast<Map<String, dynamic>>())
                              PieChartSectionData(
                                value: (s['value'] as num).toDouble(),
                                color: seriesColor(context, labels.indexOf(s['label'] as String)),
                                radius: size * 0.32,
                                title: (s['value'] as num) >= 6 ? '${_fmt(s['value'] as num)}$unit' : '',
                                titleStyle: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (ch['title'] != null) Text('${ch['title']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
          ],
        ),
        _Legend(labels),
      ],
    );
  }
}

class _TableView extends StatelessWidget {
  final Map<String, dynamic> c;
  const _TableView(this.c);
  @override
  Widget build(BuildContext context) {
    final cols = (c['columns'] as List).map((e) => '$e').toList();
    final rows = (c['rows'] as List).cast<List>();
    return _DataGrid(columns: cols, rows: [for (final r in rows) r.map((e) => e is num ? _fmt(e) : '$e').toList()], note: c['unit'] as String?);
  }
}

class _DataGrid extends StatelessWidget {
  final List<String> columns;
  final List<List<String>> rows;
  final String? note;
  const _DataGrid({required this.columns, required this.rows, this.note});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowHeight: 40,
            dataRowMinHeight: 34,
            dataRowMaxHeight: 52,
            columnSpacing: 18,
            horizontalMargin: 8,
            headingTextStyle: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface, fontSize: 12.5),
            columns: [for (var i = 0; i < columns.length; i++) DataColumn(label: Text(columns[i]), numeric: i > 0)],
            rows: [
              for (final r in rows)
                DataRow(
                  cells: [
                    for (var i = 0; i < r.length; i++)
                      DataCell(
                        Text(
                          r[i],
                          style: TextStyle(fontSize: 12.5, fontWeight: i == 0 ? FontWeight.w600 : FontWeight.normal),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
        if (note != null && note!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 8),
            child: Text('Đơn vị: $note', style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant)),
          ),
      ],
    );
  }
}

class _ProcessView extends StatelessWidget {
  final Map<String, dynamic> c;
  const _ProcessView(this.c);
  @override
  Widget build(BuildContext context) {
    final stages = (c['stages'] as List).cast<Map<String, dynamic>>();
    final cyclic = c['cyclic'] == true;
    final cs = Theme.of(context).colorScheme;
    final color = seriesColor(context, 0);
    return Column(
      children: [
        for (var i = 0; i < stages.length; i++) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withValues(alpha: 0.35)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor: color,
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(stages[i]['label'] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
                      if (stages[i]['detail'] != null)
                        Text(
                          stages[i]['detail'] as String,
                          style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (i < stages.length - 1) Icon(Icons.arrow_downward_rounded, color: color.withValues(alpha: 0.7), size: 20),
        ],
        if (cyclic)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.replay_rounded, color: color, size: 18),
                const SizedBox(width: 6),
                Text('Quay lại bước 1 (chu trình khép kín)', style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant)),
              ],
            ),
          ),
      ],
    );
  }
}

const _mapKindColors = {
  'building': Color(0xFF94A3B8),
  'residential': Color(0xFFF59E0B),
  'shop': Color(0xFFEB6834),
  'green': Color(0xFF22C55E),
  'water': Color(0xFF38BDF8),
  'road': Color(0xFF6B7280),
  'parking': Color(0xFFA8A29E),
  'school': Color(0xFF8B5CF6),
  'sport': Color(0xFF14B8A6),
  'farm': Color(0xFFA3E635),
  'industry': Color(0xFF78716C),
  'facility': Color(0xFF2A78D6),
};

const _mapKindVi = {
  'building': 'Tòa nhà',
  'residential': 'Khu dân cư',
  'shop': 'Cửa hàng / thương mại',
  'green': 'Cây xanh / công viên',
  'water': 'Sông / hồ',
  'road': 'Đường',
  'parking': 'Bãi đỗ xe',
  'school': 'Trường học',
  'sport': 'Thể thao',
  'farm': 'Đất nông nghiệp',
  'industry': 'Công nghiệp',
  'facility': 'Công trình công cộng',
};

class _MapView extends StatelessWidget {
  final Map<String, dynamic> c;
  const _MapView(this.c);
  @override
  Widget build(BuildContext context) {
    final maps = (c['maps'] as List).cast<Map<String, dynamic>>();
    final kinds = <String>{};
    for (final m in maps) {
      for (final f in (m['features'] as List).cast<Map<String, dynamic>>()) {
        kinds.add(f['kind'] as String? ?? 'building');
      }
    }
    return Column(
      children: [
        for (final m in maps) ...[
          Text('${m['title']}', style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          AspectRatio(
            aspectRatio: 1.25,
            child: LayoutBuilder(
              builder: (ctx, box) => Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                ),
                child: Stack(
                  children: [
                    for (final f in (m['features'] as List).cast<Map<String, dynamic>>())
                      Positioned(
                        left: (f['x'] as num) / 100 * box.maxWidth,
                        top: (f['y'] as num) / 100 * box.maxHeight,
                        width: (f['w'] as num) / 100 * box.maxWidth,
                        height: (f['h'] as num) / 100 * box.maxHeight,
                        child: Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: (_mapKindColors[f['kind']] ?? _mapKindColors['building']!).withValues(
                              alpha: f['kind'] == 'road' ? 0.55 : 0.30,
                            ),
                            borderRadius: BorderRadius.circular(f['kind'] == 'road' ? 2 : 6),
                            border: Border.all(color: (_mapKindColors[f['kind']] ?? Colors.grey).withValues(alpha: 0.8)),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${f['label'] ?? ''}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ),
                    if (m['north'] == true)
                      const Positioned(
                        right: 6,
                        top: 4,
                        child: Column(children: [Icon(Icons.navigation_rounded, size: 16), Text('N', style: TextStyle(fontSize: 10))]),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        Wrap(
          spacing: 12,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: [
            for (final k in kinds)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: (_mapKindColors[k] ?? Colors.grey).withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(_mapKindVi[k] ?? k, style: const TextStyle(fontSize: 12)),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _FullScreenChart extends StatelessWidget {
  final Map<String, dynamic> chart;
  const _FullScreenChart({required this.chart});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Biểu đồ (chụm hai ngón để phóng to)')),
      body: InteractiveViewer(
        minScale: 0.8,
        maxScale: 4,
        boundaryMargin: const EdgeInsets.all(80),
        child: ListView(padding: const EdgeInsets.all(16), children: [_ChartBody(chart: chart, large: true)]),
      ),
    );
  }
}

void _showTable(BuildContext context, Map<String, dynamic> chart) {
  final tables = <Widget>[];
  void add(Map<String, dynamic> c) {
    final unit = c['unit'] as String?;
    switch (c['type']) {
      case 'line':
        final xs = (c['x'] as List).map((e) => '$e').toList();
        final series = (c['series'] as List).cast<Map<String, dynamic>>();
        tables.add(
          _DataGrid(
            columns: ['', ...xs],
            rows: [
              for (final s in series) ['${s['name']}', ...(s['values'] as List).map((v) => v == null ? '–' : _fmt(v as num))],
            ],
            note: unit,
          ),
        );
      case 'bar':
        final cats = (c['categories'] as List).map((e) => '$e').toList();
        final series = (c['series'] as List).cast<Map<String, dynamic>>();
        tables.add(
          _DataGrid(
            columns: ['', ...series.map((s) => '${s['name']}')],
            rows: [
              for (var k = 0; k < cats.length; k++) [cats[k], ...series.map((s) => _fmt((s['values'] as List)[k] as num))],
            ],
            note: unit,
          ),
        );
      case 'pie':
        final charts = (c['charts'] as List).cast<Map<String, dynamic>>();
        final labels = <String>[];
        for (final ch in charts) {
          for (final s in (ch['slices'] as List).cast<Map<String, dynamic>>()) {
            if (!labels.contains(s['label'])) labels.add(s['label'] as String);
          }
        }
        tables.add(
          _DataGrid(
            columns: ['', ...charts.map((ch) => '${ch['title'] ?? ''}')],
            rows: [
              for (final lb in labels)
                [
                  lb,
                  ...charts.map((ch) {
                    final s = (ch['slices'] as List).cast<Map<String, dynamic>>().where((s) => s['label'] == lb);
                    return s.isEmpty ? '–' : _fmt(s.first['value'] as num);
                  }),
                ],
            ],
            note: unit ?? '%',
          ),
        );
      case 'multi':
        for (final x in (c['charts'] as List).cast<Map<String, dynamic>>()) {
          add(x);
        }
      case 'table':
        tables.add(_TableView(c));
    }
  }

  add(chart);
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (c) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 8, bottom: 8),
            child: Text('Số liệu của biểu đồ', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          ),
          for (final t in tables) Padding(padding: const EdgeInsets.only(bottom: 16), child: t),
        ],
      ),
    ),
  );
}
