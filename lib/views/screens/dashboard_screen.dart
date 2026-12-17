import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:location_visit_tracker/controllers/dashboard_controller.dart';
import 'package:location_visit_tracker/widgets/custom_card.dart';
import 'package:location_visit_tracker/widgets/stat_card.dart';
import 'package:location_visit_tracker/widgets/loading_overlay.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final dashboardController = Get.find<DashboardController>();

  @override
  void initState() {
    super.initState();
    dashboardController.loadDashboardData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.blue.shade900,
      ),
      body: Obx(
        () => Stack(
          children: [
            RefreshIndicator(
              onRefresh: () => dashboardController.loadDashboardData(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Card
                      CustomCard(
                        backgroundColor: Colors.blue.shade900,
                        padding: 20,
                        margin: const EdgeInsets.only(bottom: 20),
                        borderRadius: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Today\'s Activity',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              dashboardController.getFormattedStatistics(),
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: Colors.blue.shade100),
                            ),
                          ],
                        ),
                      ),

                      // Statistics Grid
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
                              value: dashboardController.totalVisits.toString(),
                              icon: Icons.location_on,
                              backgroundColor: Colors.blue.shade50,
                              iconColor: Colors.blue,
                            ),
                          ),
                          Obx(
                            () => StatCard(
                              label: 'Completed',
                              value: dashboardController.completedVisits
                                  .toString(),
                              icon: Icons.check_circle_outline,
                              backgroundColor: Colors.green.shade50,
                              iconColor: Colors.green,
                            ),
                          ),
                          Obx(
                            () => StatCard(
                              label: 'Pending',
                              value: dashboardController.pendingVisits
                                  .toString(),
                              icon: Icons.schedule,
                              backgroundColor: Colors.orange.shade50,
                              iconColor: Colors.orange,
                            ),
                          ),
                          Obx(
                            () => StatCard(
                              label: 'Working Time',
                              value: dashboardController.totalWorkingTime.value,
                              icon: Icons.access_time,
                              backgroundColor: Colors.purple.shade50,
                              iconColor: Colors.purple,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Additional Info Cards
                      Text(
                        'Summary',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),

                      CustomCard(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Total Distance',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: Colors.grey),
                                ),
                                const SizedBox(height: 8),
                                Obx(
                                  () => Text(
                                    '${dashboardController.totalDistance.value.toStringAsFixed(2)} km',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                            Icon(
                              Icons.directions_car,
                              size: 40,
                              color: Colors.blue,
                            ),
                          ],
                        ),
                      ),

                      CustomCard(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Completion Rate',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: Colors.grey),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${dashboardController.getCompletionPercentage().toStringAsFixed(1)}%',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            Icon(
                              Icons.trending_up,
                              size: 40,
                              color: Colors.green,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
            if (dashboardController.isLoading.value)
              LoadingOverlay(isLoading: true, message: 'Loading dashboard...'),
          ],
        ),
      ),
    );
  }
}

// Helper child widget (this structure helps with LoadingOverlay)
extension BuildContextExt on Obx {
  Obx withLoadingOverlay() {
    return this;
  }
}
