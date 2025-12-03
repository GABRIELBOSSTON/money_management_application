import 'package:flutter/material.dart';
import 'dart:math' as math;

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  // Konfigurasi Warna sesuai CSS
  static const Color colorPrimary = Color(0xFF008774); // Hijau Tosca
  static const Color colorPrimaryLight = Color(0xFFE0F2F1);
  static const Color colorTextDark = Color(0xFF1A1A1A);
  static const Color colorRed = Color(0xFFFF5252);
  static const Color colorOrange = Color(0xFFFF9800);
  static const Color colorYellow = Color(0xFFFDD835);
  static const Color colorGrayBg = Color(0xFFF5F5F5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Background utama putih sesuai desain
      body: SafeArea(
        child: Column(
          children: [
            // 1. Header (Jam & Baterai - Mockup Style)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "16.15",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Row(
                    children: const [
                      Text("....", style: TextStyle(fontSize: 12)),
                      Text(" 🔋", style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),

            // Konten Scrollable
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 2. Title & Dropdown
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(
                          width: 60,
                        ), // Spacer agar Title di tengah
                        const Text(
                          "Overview",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: colorTextDark,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: colorPrimaryLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: const [
                              Text(
                                "📊 All",
                                style: TextStyle(
                                  color: colorPrimary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(
                                Icons.arrow_drop_down,
                                color: colorPrimary,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // 3. Month Scroll
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children:
                            [
                              "Jul 2025",
                              "Aug 2025",
                              "Sep 2025",
                              "Oct 2025",
                            ].map((m) {
                              bool active = m == "Oct 2025";
                              return Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: active ? colorPrimary : colorGrayBg,
                                  borderRadius: BorderRadius.circular(30),
                                  boxShadow: active
                                      ? [
                                          BoxShadow(
                                            color: colorPrimary.withOpacity(
                                              0.3,
                                            ),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : [],
                                ),
                                child: Text(
                                  m,
                                  style: TextStyle(
                                    color: active
                                        ? Colors.white
                                        : Colors.grey[500],
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              );
                            }).toList(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 4. Tabs (Stats, Insight, etc)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildTab("📊", "Stats", true),
                          _buildTab("ılı", "Insight", false),
                          _buildTab("📅", "Calendar", false),
                          _buildTab("🔁", "Recurring", false),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // 5. Finance Health Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.grey[100]!),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Text(
                                    "Finance Health",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green[50],
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      "88%",
                                      style: TextStyle(
                                        color: Colors.green[700],
                                        fontWeight: FontWeight.bold,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green[50],
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.green[200]!),
                                ),
                                child: Text(
                                  "Exceptional",
                                  style: TextStyle(
                                    color: Colors.green[700],
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Progress Blocks
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Colors.green[300]!,
                                    width: 2,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: List.generate(
                                    8,
                                    (i) => Container(
                                      width: 10,
                                      height: 28,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: i < 7
                                            ? Colors.green[500]
                                            : Colors.grey[200],
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "Outstanding financial health! Saving 80% with strong asset management.",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                        height: 1.3,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        const Text(
                                          "🍏 80% saved",
                                          style: TextStyle(
                                            color: Colors.green,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const Spacer(),
                                        Icon(
                                          Icons.info_outline,
                                          size: 14,
                                          color: Colors.grey[300],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    // 6. Expenses Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: const [
                        Text(
                          "Expenses",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "\$ 595",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // 7. CHART SECTION (Donut + Legend)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Custom Painted Donut Chart
                        SizedBox(
                          width: 140,
                          height: 140,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CustomPaint(
                                size: const Size(140, 140),
                                painter: DonutChartPainter(
                                  colors: [
                                    colorRed,
                                    colorOrange,
                                    colorYellow,
                                    colorYellow,
                                    colorGrayBg,
                                  ],
                                  stops: [
                                    0.84,
                                    0.09,
                                    0.03,
                                    0.03,
                                    0.01,
                                  ], // Total 1.0
                                ),
                              ),
                              // Lubang tengah (Putih)
                              Container(
                                width: 60,
                                height: 60,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              // Floating Icons
                              Positioned(
                                top: 10,
                                right: 10,
                                child: _floatIcon("🧾"),
                              ),
                              Positioned(
                                bottom: 20,
                                left: 5,
                                child: _floatIcon("🛒"),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        // Legend List
                        Expanded(
                          child: Column(
                            children: const [
                              _LegendItem(
                                color: colorRed,
                                label: "Bills & Fees",
                                percent: "84%",
                              ),
                              _LegendItem(
                                color: colorOrange,
                                label: "Food & Drink",
                                percent: "9%",
                              ),
                              _LegendItem(
                                color: colorYellow,
                                label: "Transport",
                                percent: "3%",
                              ),
                              _LegendItem(
                                color: colorYellow,
                                label: "Groceries",
                                percent: "3%",
                              ),
                              _LegendItem(
                                color: Colors.grey,
                                label: "----",
                                percent: "0%",
                                isMuted: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),

                    // 8. Detail List (Bawah)
                    Column(
                      children: const [
                        _DetailRow(
                          percent: "84%",
                          color: colorRed,
                          icon: "🧾",
                          title: "Bills & Fees",
                          amount: "\$ 500",
                        ),
                        _DetailRow(
                          percent: "9%",
                          color: colorOrange,
                          icon: "🍔",
                          title: "Food & Drink",
                          amount: "\$ 55",
                        ),
                        _DetailRow(
                          percent: "3%",
                          color: colorYellow,
                          icon: "🚌",
                          title: "Transport",
                          amount: "\$ 20",
                        ),
                        _DetailRow(
                          percent: "3%",
                          color: colorYellow,
                          icon: "🛒",
                          title: "Groceries",
                          amount: "\$ 20",
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(String icon, String label, bool active) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: active ? colorPrimary : colorGrayBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : Colors.grey[500],
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _floatIcon(String emoji) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4),
        ],
      ),
      child: Text(emoji, style: const TextStyle(fontSize: 10)),
    );
  }
}

// --- WIDGET PENDUKUNG ---

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final String percent;
  final bool isMuted;

  const _LegendItem({
    required this.color,
    required this.label,
    required this.percent,
    this.isMuted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isMuted ? Colors.grey[300] : color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Text(
            percent,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String percent;
  final Color color;
  final String icon;
  final String title;
  final String amount;

  const _DetailRow({
    required this.percent,
    required this.color,
    required this.icon,
    required this.title,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              // Badge Persen
              Container(
                width: 45,
                padding: const EdgeInsets.symmetric(vertical: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  percent,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Icon & Title
              Row(
                children: [
                  Text(
                    icon,
                    style: TextStyle(fontSize: 16, color: color),
                  ), // Emoji diwarnai dengan text color trick kalau font mendukung, atau default
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Color(0xFF333333),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Text(
            amount,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: Color(0xFF333333),
            ),
          ),
        ],
      ),
    );
  }
}

// --- CUSTOM PAINTER UNTUK CHART (Meniru CSS Conic Gradient) ---
class DonutChartPainter extends CustomPainter {
  final List<Color> colors;
  final List<double> stops; // Persentase masing-masing slice (0.84, 0.09, dst)

  DonutChartPainter({required this.colors, required this.stops});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    double startAngle = -math.pi / 2; // Mulai dari jam 12

    for (int i = 0; i < colors.length; i++) {
      final sweepAngle = (stops[i] * 2 * math.pi);
      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.fill;

      canvas.drawArc(rect, startAngle, sweepAngle, true, paint);
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
