import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:location_visit_tracker/controllers/summary_controller.dart';
import 'package:location_visit_tracker/widgets/stat_card.dart';
import 'package:location_visit_tracker/widgets/custom_card.dart';
import 'package:location_visit_tracker/widgets/loading_overlay.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  final summaryController = Get.find<SummaryController>();

  @override
  void initState() {
    super.initState();
    summaryController.loadSummary();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Summary Report'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.blue.shade900,
      ),
      body: Obx(
        () => Stack(
          children: [
            RefreshIndicator(
              onRefresh: () => summaryController.loadSummary(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Period Selection
                      Text(
                        'Select Period',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => SegmentedButton<SummaryPeriod>(
                          segments: const [
                            ButtonSegment(
                              value: SummaryPeriod.daily,
                              label: Text('Daily'),
                            ),
                            ButtonSegment(
                              value: SummaryPeriod.weekly,
                              label: Text('Weekly'),
                            ),
                            ButtonSegment(
                              value: SummaryPeriod.monthly,
                              label: Text('Monthly'),
                            ),
                          ],
                          selected: {summaryController.currentPeriod.value},
                          onSelectionChanged: (newSelection) {
                            summaryController.setPeriod(newSelection.first);
                          },
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Summary Title
                      Obx(
                        () => Text(
                          summaryController.getPeriodLabel(),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Key Statistics Grid
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        children: [
                          Obx(
                            () => StatCard(
                              label: 'Total Visits',
                              value: summaryController
                                  .getTotalVisits()
                                  .toString(),
                              icon: Icons.location_on,
                              backgroundColor: Colors.blue.shade50,
                              iconColor: Colors.blue,
                            ),
                          ),
                          Obx(
                            () => StatCard(
                              label: 'Completed',
                              value: summaryController
                                  .getCompletedVisits()
                                  .toString(),
                              icon: Icons.check_circle_outline,
                              backgroundColor: Colors.green.shade50,
                              iconColor: Colors.green,
                            ),
                          ),
                          Obx(
                            () => StatCard(
                              label: 'Pending',
                              value: summaryController
                                  .getPendingVisits()
                                  .toString(),
                              icon: Icons.schedule,
                              backgroundColor: Colors.orange.shade50,
                              iconColor: Colors.orange,
                            ),
                          ),
                          Obx(
                            () => StatCard(
                              label: 'Cancelled',
                              value: summaryController
                                  .getCancelledVisits()
                                  .toString(),
                              icon: Icons.cancel_outlined,
                              backgroundColor: Colors.red.shade50,
                              iconColor: Colors.red,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Performance Metrics
                      Text(
                        'Performance Metrics',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 16),

                      // Completion Rate Card
                      Obx(
                        () => CustomCard(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Completion Rate',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(color: Colors.grey),
                                  ),
                                  Text(
                                    '${summaryController.getCompletionRate().toStringAsFixed(1)}%',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.blue,
                                        ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value:
                                      summaryController.getCompletionRate() /
                                      100,
                                  minHeight: 8,
                                  backgroundColor: Colors.grey.shade200,
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                        Colors.blue,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Working Hours Card
                      Obx(
                        () => CustomCard(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Total Working Hours',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(color: Colors.grey),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    summaryController.getTotalWorkingHours(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              Icon(
                                Icons.schedule,
                                size: 40,
                                color: Colors.purple,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Visit Duration Card
                      Obx(
                        () => CustomCard(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Total Visit Duration',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(color: Colors.grey),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    summaryController.getTotalVisitDuration(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              Icon(Icons.timer, size: 40, color: Colors.green),
                            ],
                          ),
                        ),
                      ),

                      // Distance & Average Visit
                      Row(
                        children: [
                          Expanded(
                            child: Obx(
                              () => CustomCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Total Distance',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(color: Colors.grey),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      summaryController
                                          .getFormattedTotalDistance(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Obx(
                              () => CustomCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Avg. Visit Duration',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(color: Colors.grey),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      summaryController
                                          .getAverageVisitDurationFormatted(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Chart Section
                      Text(
                        'Visit Status Distribution',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 16),

                      Obx(
                        () => CustomCard(
                          child: SizedBox(
                            height: 200,
                            child: PieChart(
                              PieChartData(
                                sections: [
                                  PieChartSectionData(
                                    value: summaryController
                                        .getCompletedVisits()
                                        .toDouble(),
                                    color: Colors.green,
                                    title: 'Completed',
                                    radius: 50,
                                    titleStyle: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  PieChartSectionData(
                                    value: summaryController
                                        .getPendingVisits()
                                        .toDouble(),
                                    color: Colors.orange,
                                    title: 'Pending',
                                    radius: 50,
                                    titleStyle: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  PieChartSectionData(
                                    value: summaryController
                                        .getCancelledVisits()
                                        .toDouble(),
                                    color: Colors.red,
                                    title: 'Cancelled',
                                    radius: 50,
                                    titleStyle: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                                sectionsSpace: 0,
                                centerSpaceRadius: 40,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
            if (summaryController.isLoading.value)
              LoadingOverlay(isLoading: true, message: 'Loading summary...'),
          ],
        ),
      ),
    );
  }
}
