import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/constants.dart';
import '../../../../shared/models/job.dart';

class JobDetailPage extends StatefulWidget {
  final String jobId;

  const JobDetailPage({
    required this.jobId,
    super.key,
  });

  @override
  State<JobDetailPage> createState() => _JobDetailPageState();
}

class _JobDetailPageState extends State<JobDetailPage> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadJob();
  }

  Future<void> _loadJob() async {
    await Future.delayed(const Duration(milliseconds: 300));
    // Laden aus Dummy-Daten
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text(AppStrings.jobDetailsTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // Finde den Job aus Dummy-Daten (später vom Provider)
    final jobs = [
      Job(
        id: 'job-001',
        title: 'Wartung Kompressor A',
        description: 'Halbjahreswartung durchführen, Öl wechseln, Filter prüfen',
        customerId: 'customer-001',
        customerName: 'Acme GmbH',
        location: 'Hauptstr. 42, 10115 Berlin',
        priority: JobPriority.high,
        dueDate: DateTime.now().add(const Duration(days: 2)),
        assignedTo: 'worker-001',
        assignedToName: 'John Müller',
        status: JobStatus.open,
        checklist: [
          ChecklistItem(id: '1', label: 'Geräte-Seriennummer prüfen'),
          ChecklistItem(id: '2', label: 'Drucktest durchführen'),
          ChecklistItem(id: '3', label: 'Öl wechseln'),
        ],
        createdBy: 'admin-001',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        updatedAt: DateTime.now(),
      ),
      Job(
        id: 'job-002',
        title: 'Inspektionen Gebäude B',
        description: 'Brandschutz- und Sicherheitsinspektionen durchführen',
        customerId: 'customer-002',
        customerName: 'TechCorp',
        location: 'Friedrichstr. 123, 10117 Berlin',
        priority: JobPriority.critical,
        dueDate: DateTime.now().add(const Duration(hours: 4)),
        assignedTo: 'worker-001',
        assignedToName: 'John Müller',
        status: JobStatus.inProgress,
        checklist: [
          ChecklistItem(id: '1', label: 'Fluchtwege überprüfen', completed: true),
          ChecklistItem(id: '2', label: 'Feuerlöscher kontrollieren'),
          ChecklistItem(id: '3', label: 'Notausgänge überprüfen'),
        ],
        createdBy: 'admin-001',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        updatedAt: DateTime.now(),
      ),
    ];

    final job = jobs.firstWhere(
      (j) => j.id == widget.jobId,
      orElse: () => jobs[0],
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.jobDetailsTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title & Priority
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        job.title,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Color(job.priority.color),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              job.priority.label,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _statusColor(job.status),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              job.status.label,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Details Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DetailRow(label: 'Kunde', value: job.customerName),
                    const Divider(),
                    _DetailRow(label: 'Standort', value: job.location),
                    const Divider(),
                    _DetailRow(label: 'Zugewiesen an', value: job.assignedToName),
                    const Divider(),
                    _DetailRow(
                      label: 'Fällig am',
                      value: job.dueDate.toString().split(' ')[0],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Description
            Text(
              'Beschreibung',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(job.description),
            const SizedBox(height: 24),

            // Checklist
            Text(
              'Checkliste',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...job.checklist.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Checkbox(value: item.completed, onChanged: null),
                  Expanded(child: Text(item.label)),
                ],
              ),
            )),
            const SizedBox(height: 24),

            // Action Buttons
            if (job.status != JobStatus.completed)
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Status aktualisiert'),
                          ),
                        );
                      },
                      child: const Text('Status aktualisieren'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(JobStatus status) {
    switch (status) {
      case JobStatus.open:
        return Colors.blue;
      case JobStatus.inProgress:
        return Colors.orange;
      case JobStatus.pendingApproval:
        return Colors.purple;
      case JobStatus.completed:
        return Colors.green;
      case JobStatus.cancelled:
        return Colors.red;
    }
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
