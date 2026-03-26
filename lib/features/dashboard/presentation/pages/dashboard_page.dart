import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/constants.dart';
import '../../../../shared/models/job.dart';

// Dummy Data Provider
final jobsProvider = FutureProvider<List<Job>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 300));

  return [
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
    Job(
      id: 'job-003',
      title: 'Reparatur Überflutungssystem',
      description: 'Leck im Überflutungssystem finden und beheben',
      customerId: 'customer-003',
      customerName: 'IndustrialWorks',
      location: 'Industriepark 5, 12305 Berlin',
      priority: JobPriority.medium,
      dueDate: DateTime.now().add(const Duration(days: 5)),
      assignedTo: 'worker-002',
      assignedToName: 'Max Schulze',
      status: JobStatus.open,
      createdBy: 'admin-001',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      updatedAt: DateTime.now(),
    ),
  ];
});

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobsAsync = ref.watch(jobsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.dashboardTitle)),
      body: jobsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Fehler: $err')),
        data: (jobs) {
          final openCount = jobs.where((j) => j.status == JobStatus.open).length;
          final inProgressCount = jobs.where((j) => j.status == JobStatus.inProgress).length;
          final pendingCount = jobs.where((j) => j.status == JobStatus.pendingApproval).length;
          final completedCount = jobs.where((j) => j.status == JobStatus.completed).length;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Übersicht',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  children: [
                    _StatCard(
                      title: 'Offen',
                      count: openCount,
                      color: Colors.blue,
                      icon: Icons.assignment,
                    ),
                    _StatCard(
                      title: 'In Bearbeitung',
                      count: inProgressCount,
                      color: Colors.orange,
                      icon: Icons.hourglass_bottom,
                    ),
                    _StatCard(
                      title: 'Freigabe',
                      count: pendingCount,
                      color: Colors.purple,
                      icon: Icons.pending_actions,
                    ),
                    _StatCard(
                      title: 'Fertig',
                      count: completedCount,
                      color: Colors.green,
                      icon: Icons.check_circle,
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                Text(
                  'Letzte Aufträge',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: jobs.length.clamp(0, 3),
                  itemBuilder: (context, index) {
                    final job = jobs[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(job.title),
                        subtitle: Text('${job.customerName} • ${job.assignedToName}'),
                        trailing: Container(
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
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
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

class _StatCard extends StatelessWidget {
  final String title;
  final int count;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withValues(alpha: 0.3),
              color.withValues(alpha: 0.1),
            ],
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              count.toString(),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
