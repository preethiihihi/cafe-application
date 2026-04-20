import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cafe_application/utils/chart_scale_helper.dart';

class ProfitLineChart extends StatelessWidget {
  final List<String> labels;
  final List<double> data;

  const ProfitLineChart({
    super.key,
    required this.labels,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Center(child: Text("No data available for this selection"));
    }

    final scale = ChartScaleHelper.calculateScale(data);
    final double minY = scale.minY;
    final double maxY = scale.maxY;
    final double leftInterval = scale.interval;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate chart width based on data points to enable horizontal scrolling
        // Minimum width is the container width, otherwise 70px per data point
        final double chartWidth = (labels.length * 70.0).clamp(constraints.maxWidth, double.infinity);

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ================= FIXED Y-AXIS =================
            SizedBox(
              width: 40,
              height: 250,
              child: Column(
                children: [
                  Expanded(
                    child: LineChart(
                      LineChartData(
                        minY: minY,
                        maxY: maxY,
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: [FlSpot(0, minY), FlSpot(0, maxY)],
                            show: false,
                          )
                        ],
                        titlesData: FlTitlesData(
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              interval: leftInterval,
                              reservedSize: 40,
                              getTitlesWidget: (value, meta) {
                                if (value == meta.max) return const SizedBox();
                                return Text(
                                  "₹${value.toInt()}",
                                  textAlign: TextAlign.left,
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: const Color(0xFF8B6B5E),
                                    fontWeight: FontWeight.w600,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 35), // Matches reservedSize of bottomTitles in scrolling chart
                ],
              ),
            ),

            // ================= SCROLLING CONTENT =================
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: SizedBox(
                  width: chartWidth,
                  child: LineChart(
                    duration: const Duration(milliseconds: 1000),
                    curve: Curves.easeOutQuart,
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: const Color(0xFFF5EBE1).withOpacity(0.5),
                          strokeWidth: 1,
                        ),
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 35,
                            interval: 1,
                            getTitlesWidget: (value, meta) {
                              // Only show titles for integer values to avoid duplicates at boundaries
                              if (value % 1 != 0) return const SizedBox();

                              int index = value.toInt();
                              if (index < 0 || index >= labels.length) return const SizedBox();

                              return Padding(
                                padding: const EdgeInsets.only(top: 10.0),
                                child: Text(
                                  labels[index],
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: const Color(0xFF4A3C31),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      minX: -0.4, // Added offset so "Apr" isn't cut off
                      maxX: (data.length - 1).toDouble() + 0.2,
                      minY: minY,
                      maxY: maxY,
                      lineBarsData: [
                        LineChartBarData(
                          spots: List.generate(data.length, (i) => FlSpot(i.toDouble(), data[i])),
                          isCurved: true,
                          curveSmoothness: 0.2, // Reduced for natural look
                          preventCurveOverShooting: true, // Fixes dip in May
                          color: const Color(0xFFA68A73),
                          barWidth: 5,
                          isStrokeCapRound: true,
                          dotData: FlDotData(
                            show: true,
                            getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                              radius: 5,
                              color: Colors.white,
                              strokeWidth: 2.5,
                              strokeColor: const Color(0xFFA68A73),
                            ),
                          ),
                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFFA68A73).withOpacity(0.4),
                                const Color(0xFFA68A73).withOpacity(0.0),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ],
                      lineTouchData: LineTouchData(
                        handleBuiltInTouches: true,
                        touchSpotThreshold: 20, // More sensitive to taps
                        getTouchedSpotIndicator: (LineChartBarData barData, List<int> spotIndexes) {
                          return spotIndexes.map((index) {
                            return TouchedSpotIndicatorData(
                              FlLine(color: const Color(0xFFA68A73).withOpacity(0.5), strokeWidth: 2, dashArray: [5, 5]),
                              FlDotData(
                                show: true,
                                getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                                  radius: 8,
                                  color: const Color(0xFFA68A73),
                                  strokeWidth: 3,
                                  strokeColor: Colors.white,
                                ),
                              ),
                            );
                          }).toList();
                        },
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipColor: (spot) => const Color(0xFF4A3C31),
                          tooltipBorderRadius: BorderRadius.circular(12),
                          tooltipPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          getTooltipItems: (List<LineBarSpot> touchedSpots) {
                            return touchedSpots.map((barSpot) {
                              return LineTooltipItem(
                                '${labels[barSpot.x.toInt()]}\n',
                                GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                                children: [
                                  TextSpan(
                                    text: '₹${barSpot.y.toStringAsFixed(1)}',
                                    style: GoogleFonts.poppins(
                                      color: const Color(0xFFE3D5CA),
                                      fontWeight: FontWeight.w500,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              );
                            }).toList();
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
