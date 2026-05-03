import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class GlobalAnalyticsPage extends StatefulWidget {
  final String? selectedPest;
  const GlobalAnalyticsPage({super.key, this.selectedPest});

  @override
  State<GlobalAnalyticsPage> createState() => _GlobalAnalyticsPageState();
}

class _GlobalAnalyticsPageState extends State<GlobalAnalyticsPage> {
  int? touchedIndex; // ✅ Track which slice is selected

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 49, 97, 49),
      appBar: AppBar(
        title: const Text(
          "Global Pest Analytics",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color.fromARGB(255, 49, 97, 49),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.fromARGB(255, 139, 178, 133),
              Color.fromARGB(255, 49, 97, 49),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("global_stats")
                  .orderBy("count", descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  );
                }

                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return const Center(
                    child: Text(
                      "No Global Data Yet",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }

                final Map<String, int> counts = {
                  for (var doc in docs)
                    doc.id.replaceAll("_", " ").toUpperCase(): doc["count"]
                };

                final keys = counts.keys.toList();

                final sections = List.generate(keys.length, (i) {
                  final pest = keys[i];
                  final value = counts[pest]!.toDouble();
                  final isSelected = i == touchedIndex;
                  final color = Colors.primaries[i % Colors.primaries.length];

                  return PieChartSectionData(
                    value: value,
                    title: isSelected ? pest.split(" ").first : "",
                    color: color,
                    radius: isSelected ? 80 : 60,
                    titleStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  );
                });

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      // ✅ Highlight card
                      if (widget.selectedPest != null)
                        Container(
                          padding: const EdgeInsets.all(14),
                          margin: const EdgeInsets.only(bottom: 18),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.92),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color: Colors.green.shade900, width: 1.4),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 8,
                                offset: const Offset(2, 4),
                              ),
                            ],
                          ),
                          child: Text(
                            "Showing Analytics for: ${widget.selectedPest!.toUpperCase()}",
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color.fromARGB(255, 1, 40, 1),
                            ),
                          ),
                        ),

                      // ✅ Interactive Pie Chart
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 8,
                              offset: const Offset(2, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            const Text(
                              "Global Pest Distribution",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color.fromARGB(255, 1, 40, 1),
                              ),
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              height: 280,
                              child: PieChart(
                                PieChartData(
                                  centerSpaceRadius: 45,
                                  sectionsSpace: 4,
                                  sections: sections,
                                  pieTouchData: PieTouchData(
                                    touchCallback: (event, response) {
                                      setState(() {
                                        if (!event.isInterestedForInteractions ||
                                            response == null ||
                                            response.touchedSection == null) {
                                          touchedIndex = -1;
                                          return;
                                        }
                                        touchedIndex = response.touchedSection!
                                            .touchedSectionIndex;
                                      });
                                    },
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),

                            // ✅ Interactive Legend
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              alignment: WrapAlignment.center,
                              children: List.generate(keys.length, (i) {
                                final pest = keys[i];
                                final color =
                                    Colors.primaries[i % Colors.primaries.length];
                                final isSelected = i == touchedIndex;

                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      touchedIndex =
                                          (touchedIndex == i) ? -1 : i;
                                    });
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? color.withOpacity(0.3)
                                          : color.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(10),
                                      border:
                                          Border.all(color: color, width: 1),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 12,
                                          height: 12,
                                          decoration: BoxDecoration(
                                            color: color,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          pest,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: isSelected
                                                ? Colors.black
                                                : const Color.fromARGB(
                                                    255, 1, 40, 1),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          "(${counts[pest]})",
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.redAccent,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),

                      // ✅ Leaderboard
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 8,
                              offset: const Offset(2, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.public,
                                    color: Color.fromARGB(255, 1, 65, 12)),
                                const SizedBox(width: 8),
                                Text(
                                  "Top Detected Pests Worldwide",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: Colors.green.shade900,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            ...counts.entries.map((entry) {
                              final index = keys.indexOf(entry.key);
                              final isHighlighted = index == touchedIndex;

                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    touchedIndex =
                                        (touchedIndex == index) ? -1 : index;
                                  });
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: isHighlighted
                                        ? Colors.green.shade100
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          entry.key,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: isHighlighted
                                                ? Colors.green.shade900
                                                : const Color.fromARGB(
                                                    255, 1, 40, 1),
                                          ),
                                          softWrap: true,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        "${entry.value} detections",
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.red,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                      const SizedBox(height: 25),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
