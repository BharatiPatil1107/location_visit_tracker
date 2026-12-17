import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:location_visit_tracker/controllers/history_controller.dart';
import 'package:location_visit_tracker/controllers/auth_controller.dart';
import 'package:location_visit_tracker/widgets/visit_card.dart';
import 'package:location_visit_tracker/widgets/loading_overlay.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final historyController = Get.find<HistoryController>();
  final authController = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    historyController.loadVisits();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Visit History'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.blue.shade900,
      ),
      body: Obx(
        () => Stack(
          children: [
            Column(
              children: [
                // Filter Buttons
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Filter by Date',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => SegmentedButton<FilterType>(
                          segments: const [
                            ButtonSegment(
                              value: FilterType.today,
                              label: Text('Today'),
                            ),
                            ButtonSegment(
                              value: FilterType.weekly,
                              label: Text('Weekly'),
                            ),
                            ButtonSegment(
                              value: FilterType.monthly,
                              label: Text('Monthly'),
                            ),
                          ],
                          selected: {historyController.currentFilter.value},
                          onSelectionChanged: (newSelection) {
                            historyController.setFilter(newSelection.first);
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Statistics Summary
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  margin: const EdgeInsets.only(bottom: 16),
                  child: GridView.count(
                    crossAxisCount: 4,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    children: [
                      _buildStatItem(
                        context,
                        'Total',
                        historyController.getTotalVisitsCount().toString(),
                        Colors.blue,
                      ),
                      _buildStatItem(
                        context,
                        'Done',
                        historyController.getCompletedCount().toString(),
                        Colors.green,
                      ),
                      _buildStatItem(
                        context,
                        'Pending',
                        historyController.getPendingCount().toString(),
                        Colors.orange,
                      ),
                      _buildStatItem(
                        context,
                        'Cancelled',
                        historyController.getCancelledCount().toString(),
                        Colors.red,
                      ),
                    ],
                  ),
                ),

                // Search Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  margin: const EdgeInsets.only(bottom: 16),
                  child: TextField(
                    onChanged: historyController.setSearchQuery,
                    decoration: InputDecoration(
                      hintText: 'Search by client name...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.blue,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),

                // Visits List
                Expanded(
                  child: Obx(
                    () => historyController.filteredVisits.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.inbox_outlined,
                                  size: 64,
                                  color: Colors.grey.shade400,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No visits found',
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(color: Colors.grey),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Start tracking your visits to see them here',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: Colors.grey.shade500),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: () => historyController.loadVisits(),
                            child: ListView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              itemCount:
                                  historyController.filteredVisits.length,
                              itemBuilder: (context, index) {
                                final visit =
                                    historyController.filteredVisits[index];
                                return VisitCard(
                                  visit: visit,
                                  onTap: () =>
                                      _showVisitDetails(context, visit),
                                  onDelete: authController.isAdmin
                                      ? () => historyController.deleteVisit(
                                          visit.id,
                                        )
                                      : null,
                                );
                              },
                            ),
                          ),
                  ),
                ),
              ],
            ),
            if (historyController.isLoading.value)
              LoadingOverlay(isLoading: true, message: 'Loading visits...'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(100), width: 1),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  void _showVisitDetails(BuildContext context, dynamic visit) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                visit.clientName,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildDetailTile(
                'Date & Time',
                DateFormat('MMM dd, yyyy - hh:mm a').format(visit.startTime),
                Icons.calendar_today,
              ),
              _buildDetailTile(
                'Duration',
                visit.duration ?? 'N/A',
                Icons.schedule,
              ),
              _buildDetailTile(
                'Purpose',
                visit.purpose ?? 'N/A',
                Icons.category,
              ),
              _buildDetailTile(
                'Status',
                visit.status.toString().split('.').last.toUpperCase(),
                Icons.info_outline,
              ),
              if (visit.address != null)
                _buildDetailTile(
                  'Location',
                  visit.address!,
                  Icons.location_on_outlined,
                ),
              if (visit.notes != null && visit.notes!.isNotEmpty)
                _buildDetailTile('Notes', visit.notes!, Icons.description),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailTile(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.blue),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(
                    Get.context!,
                  ).textTheme.labelSmall?.copyWith(color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(value, style: Theme.of(Get.context!).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
