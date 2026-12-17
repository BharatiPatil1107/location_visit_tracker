import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:location_visit_tracker/controllers/location_tracker_controller.dart';
import 'package:location_visit_tracker/models/visit_model.dart';
import 'package:location_visit_tracker/widgets/custom_button.dart';
import 'package:location_visit_tracker/widgets/custom_card.dart';
import 'package:location_visit_tracker/widgets/custom_textfield.dart';
import 'package:location_visit_tracker/widgets/loading_overlay.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location_visit_tracker/controllers/auth_controller.dart';

class LocationTrackerScreen extends StatefulWidget {
  const LocationTrackerScreen({super.key});

  @override
  State<LocationTrackerScreen> createState() => _LocationTrackerScreenState();
}

class _LocationTrackerScreenState extends State<LocationTrackerScreen> {
  final trackerController = Get.find<LocationTrackerController>();
  final authController = Get.find<AuthController>();
  late TextEditingController clientNameController;
  late TextEditingController purposeController;
  late TextEditingController notesController;

  @override
  void initState() {
    super.initState();
    clientNameController = TextEditingController();
    purposeController = TextEditingController();
    notesController = TextEditingController();
  }

  @override
  void dispose() {
    clientNameController.dispose();
    purposeController.dispose();
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Location Tracker'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.blue.shade900,
      ),
      body: Obx(
        () => Stack(
          children: [
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Map Container
                    CustomCard(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: 0,
                      borderRadius: 12,
                      child: SizedBox(
                        height: 250,
                        child: Obx(
                          () => GoogleMap(
                            initialCameraPosition: CameraPosition(
                              target: LatLng(
                                trackerController.currentLatitude.value,
                                trackerController.currentLongitude.value,
                              ),
                              zoom: 15,
                            ),
                            myLocationEnabled: true,
                            myLocationButtonEnabled: true,
                            polylines: {
                              Polyline(
                                polylineId: const PolylineId('route'),
                                color: Colors.blue,
                                width: 4,
                                points: trackerController.routePoints,
                              ),
                            },
                            markers: {
                              Marker(
                                markerId: const MarkerId('current'),
                                position: LatLng(
                                  trackerController.currentLatitude.value,
                                  trackerController.currentLongitude.value,
                                ),
                              ),
                            },
                          ),
                        ),
                      ),
                    ),

                    // Current Location Info
                    CustomCard(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Current Location',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              Icon(
                                Icons.location_on_outlined,
                                color: Colors.blue,
                                size: 20,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Obx(
                            () => Text(
                              trackerController.currentAddress.value,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Obx(
                            () => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Coordinates:',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(color: Colors.grey),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Lat: ${trackerController.currentLatitude.value.toStringAsFixed(6)}\nLng: ${trackerController.currentLongitude.value.toStringAsFixed(6)}',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(fontFamily: 'monospace'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Visit Control Buttons
                    Obx(
                      () => !trackerController.hasActiveVisit()
                          ? CustomButton(
                              label: 'Start Visit',
                              icon: Icons.play_arrow,
                              onPressed: trackerController.startVisit,
                              backgroundColor: Colors.green,
                            )
                          : Column(
                              children: [
                                CustomCard(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  backgroundColor: Colors.orange.shade50,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text('Active Visit'),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.orange,
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: const Text(
                                              'Recording',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Obx(
                                        () => Text(
                                          'Duration: ${trackerController.getElapsedTime()}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomButton(
                                        label: 'Update Location',
                                        icon: Icons.refresh,
                                        onPressed: trackerController
                                            .getCurrentLocation,
                                        backgroundColor: Colors.blue,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: CustomButton(
                                        label: 'End Visit',
                                        icon: Icons.stop,
                                        onPressed: trackerController.endVisit,
                                        backgroundColor: Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                    ),

                    const SizedBox(height: 24),

                    // Visit Details Form
                    Obx(
                      () => trackerController.isTrackingActive.value
                          ? const SizedBox.shrink()
                          : _buildVisitDetailsForm(context),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            if (trackerController.isLoading.value)
              LoadingOverlay(isLoading: true, message: 'Fetching location...'),
          ],
        ),
      ),
    );
  }

  Widget _buildVisitDetailsForm(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Visit Details',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Client Name *',
          hint: 'Enter client name',
          controller: clientNameController,
          prefixIcon: Icons.business,
          onChanged: trackerController.updateClientName,
        ),
        const SizedBox(height: 16),
        // if admin, allow selecting assigned user
        Obx(() {
          if (!authController.isAdmin) return const SizedBox.shrink();
          final users = authController.getDemoAccounts();
          return DropdownButtonFormField<String>(
            initialValue: trackerController.assignedUserId.value.isNotEmpty
                ? trackerController.assignedUserId.value
                : null,
            decoration: const InputDecoration(labelText: 'Assign to *'),
            items: users
                .map(
                  (u) => DropdownMenuItem(
                    value: u['email']?.split('@').first,
                    child: Text(u['name'] ?? ''),
                  ),
                )
                .toList(),
            onChanged: (v) {
              trackerController.assignedUserId.value = v ?? '';
            },
          );
        }),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Purpose *',
          hint: 'Enter visit purpose',
          controller: purposeController,
          prefixIcon: Icons.edit_note,
          onChanged: trackerController.updateVisitPurpose,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Notes',
          hint: 'Add any additional notes',
          controller: notesController,
          prefixIcon: Icons.description,
          maxLines: 3,
          onChanged: trackerController.updateVisitNotes,
        ),
        const SizedBox(height: 16),
        Text(
          'Status',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Obx(
          () => SegmentedButton<VisitStatus>(
            segments: const [
              ButtonSegment(
                value: VisitStatus.completed,
                label: Text('Completed'),
              ),
              ButtonSegment(value: VisitStatus.pending, label: Text('Pending')),
              ButtonSegment(
                value: VisitStatus.cancelled,
                label: Text('Cancelled'),
              ),
            ],
            selected: {trackerController.visitStatus.value},
            onSelectionChanged: (newSelection) {
              trackerController.updateVisitStatus(newSelection.first);
            },
          ),
        ),
        const SizedBox(height: 24),
        Obx(() {
          return CustomButton(
            label: 'Save Visit Details',
            onPressed: () => _saveVisitDetails(),
            icon: Icons.save,
            backgroundColor: Colors.blue.shade600,
            isLoading: trackerController.isLoading.value,
          );
        }),
        const SizedBox(height: 16),
      ],
    );
  }

  void _saveVisitDetails() async {
    trackerController.updateClientName(clientNameController.text);
    trackerController.updateVisitPurpose(purposeController.text);
    trackerController.updateVisitNotes(notesController.text);

    await trackerController.saveVisitDetails();

    if (trackerController.errorMessage.value.isEmpty) {
      clientNameController.clear();
      purposeController.clear();
      notesController.clear();
    } else {
      Get.snackbar(
        'Error',
        trackerController.errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade300,
      );
    }
  }
}
