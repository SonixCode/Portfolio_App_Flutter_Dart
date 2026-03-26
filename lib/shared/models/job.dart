import '../../config/constants.dart';

class ChecklistItem {
  final String id;
  final String label;
  final bool completed;
  final DateTime? completedAt;
  final String? completedBy;

  ChecklistItem({
    required this.id,
    required this.label,
    this.completed = false,
    this.completedAt,
    this.completedBy,
  });

  ChecklistItem copyWith({
    String? id,
    String? label,
    bool? completed,
    DateTime? completedAt,
    String? completedBy,
  }) =>
      ChecklistItem(
        id: id ?? this.id,
        label: label ?? this.label,
        completed: completed ?? this.completed,
        completedAt: completedAt ?? this.completedAt,
        completedBy: completedBy ?? this.completedBy,
      );
}

class JobNote {
  final String id;
  final String author;
  final String authorName;
  final String text;
  final DateTime createdAt;
  final DateTime updatedAt;

  JobNote({
    required this.id,
    required this.author,
    required this.authorName,
    required this.text,
    required this.createdAt,
    required this.updatedAt,
  });
}

class JobAttachment {
  final String id;
  final String fileName;
  final String url;
  final String uploadedBy;
  final DateTime uploadedAt;
  final int size;

  JobAttachment({
    required this.id,
    required this.fileName,
    required this.url,
    required this.uploadedBy,
    required this.uploadedAt,
    required this.size,
  });
}

class ActivityLog {
  final String id;
  final String action;
  final String actor;
  final String actorName;
  final Map<String, dynamic>? details;
  final DateTime timestamp;

  ActivityLog({
    required this.id,
    required this.action,
    required this.actor,
    required this.actorName,
    this.details,
    required this.timestamp,
  });
}

class Job {
  final String id;
  final String title;
  final String description;
  final String customerId;
  final String customerName;
  final String location;
  final JobPriority priority;
  final DateTime dueDate;
  final String assignedTo;
  final String assignedToName;
  final JobStatus status;
  final List<ChecklistItem> checklist;
  final List<JobNote> notes;
  final List<JobAttachment> attachments;
  final List<ActivityLog> activityLog;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  Job({
    required this.id,
    required this.title,
    required this.description,
    required this.customerId,
    required this.customerName,
    required this.location,
    required this.priority,
    required this.dueDate,
    required this.assignedTo,
    required this.assignedToName,
    required this.status,
    this.checklist = const [],
    this.notes = const [],
    this.attachments = const [],
    this.activityLog = const [],
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  Job copyWith({
    String? id,
    String? title,
    String? description,
    String? customerId,
    String? customerName,
    String? location,
    JobPriority? priority,
    DateTime? dueDate,
    String? assignedTo,
    String? assignedToName,
    JobStatus? status,
    List<ChecklistItem>? checklist,
    List<JobNote>? notes,
    List<JobAttachment>? attachments,
    List<ActivityLog>? activityLog,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      Job(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        customerId: customerId ?? this.customerId,
        customerName: customerName ?? this.customerName,
        location: location ?? this.location,
        priority: priority ?? this.priority,
        dueDate: dueDate ?? this.dueDate,
        assignedTo: assignedTo ?? this.assignedTo,
        assignedToName: assignedToName ?? this.assignedToName,
        status: status ?? this.status,
        checklist: checklist ?? this.checklist,
        notes: notes ?? this.notes,
        attachments: attachments ?? this.attachments,
        activityLog: activityLog ?? this.activityLog,
        createdBy: createdBy ?? this.createdBy,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
