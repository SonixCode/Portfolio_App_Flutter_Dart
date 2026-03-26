import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/constants.dart';
import '../../../../shared/models/job.dart';
import '../../../../shared/models/user.dart';
import '../../../../shared/providers/auth_provider.dart';
import '../providers/job_edit_provider.dart';
import '../providers/attachment_upload_provider.dart';

class JobDetailPage extends ConsumerStatefulWidget {
  final String jobId;

  const JobDetailPage({
    required this.jobId,
    super.key,
  });

  @override
  ConsumerState<JobDetailPage> createState() => _JobDetailPageState();
}

class _JobDetailPageState extends ConsumerState<JobDetailPage> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadJob();
  }

  Future<void> _loadJob() async {
    await Future.delayed(const Duration(milliseconds: 300));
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
        notes: [
          JobNote(
            id: 'note-001',
            author: 'worker-001',
            authorName: 'John Müller',
            text: 'Erste 2 Items erledigt, brauche Ersatzteil für 3. Item',
            createdAt: DateTime.now().subtract(const Duration(hours: 2)),
            updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
          ),
        ],
        createdBy: 'admin-001',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        updatedAt: DateTime.now(),
      ),
    ];

    final job = jobs.firstWhere((j) => j.id == widget.jobId, orElse: () => jobs[0]);
    final editState = ref.watch(jobEditProvider(job));
    final user = ref.watch(currentUserProvider);
    final isWorker = user?.role == UserRole.worker;
    final isAssigned = job.assignedTo == user?.uid;
    final canEdit = isWorker && isAssigned;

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
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                    _DetailRow(label: 'Fällig am', value: job.dueDate.toString().split(' ')[0]),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            Text(
              'Beschreibung',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(job.description),
            const SizedBox(height: 24),

            Text(
              'Checkliste',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...editState.checklist.map((item) {
                  final canToggle = canEdit && job.status != JobStatus.completed;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Checkbox(
                      value: item.completed,
                      onChanged: canToggle
                          ? (_) => ref.read(jobEditProvider(job).notifier).toggleChecklistItem(item.id)
                          : null,
                    ),
                    Expanded(
                      child: Text(
                        item.label,
                        style: TextStyle(
                          decoration: item.completed ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 24),

            Text(
              'Notizen (${editState.notes.length})',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (editState.notes.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'Keine Notizen',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                  ),
                ),
              )
            else
              ...editState.notes.map((note) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            note.authorName,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            _formatDateTime(note.createdAt),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(note.text),
                    ],
                  ),
                ),
              )),
            if (canEdit)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: _NoteInputField(
                  onSubmit: (text) {
                    ref.read(jobEditProvider(job).notifier).addNote(
                      user?.uid ?? 'unknown',
                      user?.displayName ?? 'Unknown',
                      text,
                    );
                  },
                ),
              ),
            const SizedBox(height: 24),

            // Attachments
            Text(
              'Anhänge (${job.attachments.length})',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _AttachmentGrid(jobId: job.id, attachments: job.attachments),
            if (canEdit) const SizedBox(height: 12),
            if (canEdit)
              _AttachmentUploadButton(jobId: job.id, canEdit: canEdit),
            const SizedBox(height: 24),

            if (canEdit && job.status != JobStatus.completed)
              _StatusUpdateSection(
                job: job,
                editState: editState,
                user: user!,
                onStatusChange: (newStatus) {
                  ref.read(jobEditProvider(job).notifier).updateStatus(newStatus);
                },
                onSave: () async {
                  await ref.read(jobEditProvider(job).notifier).saveChanges(user.uid, user.role);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Änderungen gespeichert')),
                    );
                  }
                },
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

  String _formatDateTime(DateTime dt) {
    return '${dt.day}.${dt.month}.${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
          Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _NoteInputField extends StatefulWidget {
  final Function(String) onSubmit;

  const _NoteInputField({required this.onSubmit});

  @override
  State<_NoteInputField> createState() => _NoteInputFieldState();
}

class _NoteInputFieldState extends State<_NoteInputField> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: 'Notiz hinzufügen...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            maxLines: 3,
            minLines: 1,
          ),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: () {
            if (_controller.text.isNotEmpty) {
              widget.onSubmit(_controller.text);
              _controller.clear();
            }
          },
          child: const Icon(Icons.send),
        ),
      ],
    );
  }
}

class _StatusUpdateSection extends StatefulWidget {
  final Job job;
  final JobEditState editState;
  final User user;
  final Function(JobStatus) onStatusChange;
  final VoidCallback onSave;

  const _StatusUpdateSection({
    required this.job,
    required this.editState,
    required this.user,
    required this.onStatusChange,
    required this.onSave,
  });

  @override
  State<_StatusUpdateSection> createState() => _StatusUpdateSectionState();
}

class _StatusUpdateSectionState extends State<_StatusUpdateSection> {
  late JobStatus? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _selectedStatus = null;
  }

  List<JobStatus> _getValidTransitions(JobStatus current) {
    switch (current) {
      case JobStatus.open:
        return [JobStatus.inProgress];
      case JobStatus.inProgress:
        return [JobStatus.pendingApproval, JobStatus.open];
      case JobStatus.pendingApproval:
        return [JobStatus.inProgress];
      case JobStatus.completed:
      case JobStatus.cancelled:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final validTransitions = _getValidTransitions(widget.job.status);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Status ändern',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if (validTransitions.isEmpty)
          Text(
            'Keine gültigen Status-Übergänge möglich',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: validTransitions.map((status) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(status.label),
                  selected: _selectedStatus == status,
                  onSelected: (selected) {
                    setState(() {
                      _selectedStatus = selected ? status : null;
                    });
                    if (selected) {
                      widget.onStatusChange(status);
                    }
                  },
                ),
              )).toList(),
            ),
          ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _selectedStatus != null ? widget.onSave : null,
          child: const SizedBox(
            width: double.infinity,
            child: Center(child: Text('Speichern')),
          ),
        ),
      ],
    );
  }
}

class _AttachmentGrid extends StatelessWidget {
  final String jobId;
  final List<JobAttachment> attachments;

  const _AttachmentGrid({
    required this.jobId,
    required this.attachments,
  });

  @override
  Widget build(BuildContext context) {
    if (attachments.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            'Keine Anhänge',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: attachments.length,
      itemBuilder: (context, index) {
        final attachment = attachments[index];
        return Card(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Center(
                  child: Icon(
                    Icons.image,
                    size: 32,
                    color: Colors.grey[400],
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Text(
                      '${(attachment.size / 1024 / 1024).toStringAsFixed(1)}MB',
                      style: const TextStyle(
                        fontSize: 8,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AttachmentUploadButton extends ConsumerWidget {
  final String jobId;
  final bool canEdit;

  const _AttachmentUploadButton({
    required this.jobId,
    required this.canEdit,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uploadState = ref.watch(attachmentUploadProvider(jobId));
    final isUploading = uploadState.isUploading;
    final progress = uploadState.uploadProgress;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (uploadState.error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red[100],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                uploadState.error!,
                style: TextStyle(color: Colors.red[900], fontSize: 12),
              ),
            ),
          ),
        FilledButton.icon(
          onPressed: !canEdit || isUploading
              ? null
              : () => ref.read(attachmentUploadProvider(jobId).notifier).pickAndUploadImage(),
          icon: isUploading ? const SizedBox.shrink() : const Icon(Icons.camera_alt),
          label: Text(isUploading ? 'Wird hochgeladen...' : 'Foto hinzufügen'),
        ),
        if (isUploading && progress != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 4,
              ),
            ),
          ),
      ],
    );
  }
}
