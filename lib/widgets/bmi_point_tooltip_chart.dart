import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/models.dart';

/// Menampilkan rincian saat jari menyentuh atau bergeser di atas grafik,
/// tanpa mengubah pelukis grafik Riwayat BMI maupun ProgressBMIku.
class BmiPointTooltipChart extends StatefulWidget {
  const BmiPointTooltipChart({
    super.key,
    required this.history,
    required this.painter,
    this.useBmi = true,
    this.targetBmi,
  });

  final List<BmiResult> history;
  final CustomPainter painter;
  final bool useBmi;
  final double? targetBmi;

  @override
  State<BmiPointTooltipChart> createState() => _BmiPointTooltipChartState();
}

class _BmiPointTooltipChartState extends State<BmiPointTooltipChart> {
  static const _blue = Color(0xFF2962EF);
  static const _navy = Color(0xFF192F52);
  static const _muted = Color(0xFF788BAB);
  static const _tooltipWidth = 158.0;
  static const _tooltipHeight = 88.0;
  String? _selectedId;

  List<BmiResult> get _ordered => List<BmiResult>.of(widget.history)
    ..sort((a, b) {
      final byDate = a.createdAt.compareTo(b.createdAt);
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    });

  List<Offset> _points(List<BmiResult> records, Size size) {
    if (records.isEmpty) return const [];
    final values = records
        .map((record) => widget.useBmi ? record.bmi : record.weightKg)
        .toList();
    // Gunakan batas dan padding sama persis dengan CustomPainter aslinya.
    final allValues = <double>[
      ...values,
      if (widget.targetBmi != null) widget.targetBmi!,
    ];
    var minValue = allValues.reduce(math.min);
    var maxValue = allValues.reduce(math.max);
    final padding = math.max(0.5, (maxValue - minValue) * 0.25);
    minValue = math.max(0.0, minValue - padding);
    maxValue += padding;
    if (maxValue - minValue < 0.01) maxValue = minValue + 1;

    const left = 41.0;
    const top = 10.0;
    const right = 14.0;
    const bottom = 40.0;
    final plotWidth = math.max(1.0, size.width - left - right);
    final plotHeight = math.max(1.0, size.height - top - bottom);

    return List<Offset>.generate(records.length, (index) {
      final x = left + (records.length == 1
          ? plotWidth / 2
          : plotWidth * index / (records.length - 1));
      final y = top + plotHeight *
          (1 - (values[index] - minValue) / (maxValue - minValue));
      return Offset(x, y);
    });
  }

  void _onChartTouch(Offset position, List<BmiResult> records, Size size) {
    // Sentuhan di area grafik langsung memilih titik dengan posisi X terdekat,
    // tanpa harus mengenai lingkaran kecil secara presisi atau melepas jari.
    // Saat jari digeser, rincian mengikuti pemeriksaan yang paling dekat.
    const left = 41.0;
    const top = 10.0;
    const right = 14.0;
    const bottom = 40.0;
    final insidePlot = records.isNotEmpty &&
        position.dx >= left - 12 &&
        position.dx <= size.width - right + 12 &&
        position.dy >= top - 12 &&
        position.dy <= size.height - bottom + 12;

    String? nextId;
    if (insidePlot) {
      final points = _points(records, size);
      var nearest = 0;
      var nearestDistance = double.infinity;
      for (var i = 0; i < points.length; i++) {
        final distance = (points[i].dx - position.dx).abs();
        if (distance < nearestDistance) {
          nearest = i;
          nearestDistance = distance;
        }
      }
      nextId = records[nearest].id;
    }

    // Hindari rebuild berulang selama jari masih berada di titik yang sama.
    if (_selectedId != nextId) {
      setState(() => _selectedId = nextId);
    }
  }

  String _decimal(double number) =>
      number.toStringAsFixed(1).replaceAll('.', ',');

  String _dateLabel(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '${date.day} ${months[date.month - 1]} ${date.year} • $hour:$minute';
  }

  Widget _tooltip(BmiResult record) => Container(
    width: _tooltipWidth,
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0xFFCDDBF5)),
      borderRadius: BorderRadius.circular(12),
      boxShadow: const [BoxShadow(
        color: Color(0x260F2753),
        blurRadius: 12,
        offset: Offset(0, 4),
      )],
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_dateLabel(record.createdAt),
          style: const TextStyle(color: _muted, fontSize: 9.5)),
        const SizedBox(height: 5),
        Text('BMI: ${_decimal(record.bmi)}',
          style: const TextStyle(color: _blue, fontSize: 13,
            fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text('Berat badan: ${_decimal(record.weightKg)} kg',
          style: const TextStyle(color: _navy, fontSize: 10.5,
            fontWeight: FontWeight.w600)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final size = Size(constraints.maxWidth, constraints.maxHeight);
      final records = _ordered;
      final selectedIndex = records.indexWhere((r) => r.id == _selectedId);
      final selectedPoint = selectedIndex < 0
          ? null : _points(records, size)[selectedIndex];
      final left = selectedPoint == null ? 0.0 :
          (selectedPoint.dx - _tooltipWidth / 2)
              .clamp(4.0, math.max(4.0, size.width - _tooltipWidth - 4))
              .toDouble();
      final top = selectedPoint == null ? 0.0 :
          (selectedPoint.dy >= _tooltipHeight + 14
              ? selectedPoint.dy - _tooltipHeight - 10
              : selectedPoint.dy + 12)
              .clamp(4.0, math.max(4.0, size.height - _tooltipHeight - 4))
              .toDouble();

      return Stack(fit: StackFit.expand, children: [
        CustomPaint(painter: widget.painter, child: const SizedBox.expand()),
        // Listener merespons pointer down/move segera dan tidak ikut berebut
        // gesture dengan SingleChildScrollView horizontal pembungkus grafik.
        Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (event) =>
              _onChartTouch(event.localPosition, records, size),
          onPointerMove: (event) =>
              _onChartTouch(event.localPosition, records, size),
          onPointerHover: (event) =>
              _onChartTouch(event.localPosition, records, size),
          child: const SizedBox.expand(),
        ),
        if (selectedPoint != null)
          Positioned(
            left: left,
            top: top,
            child: IgnorePointer(child: _tooltip(records[selectedIndex])),
          ),
      ]);
    });
  }
}
