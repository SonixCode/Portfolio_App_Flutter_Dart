import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/constants.dart';
import '../../../../shared/models/job.dart';

// Job Edit State
class JobEditState {
  final Job? job;
  final List<ChecklistItem> checklist;
  final List<JobNote> notes;
  final JobStatus? newStatus;
  final bool isLoading;
  final String? error;

  JobEditState({
    this.job,
    this.checklist = const [],
    this.notes = const [],
    this.newStatus,
    this.isLoading = false,
    this.error,
  });

  JobEditState copyWith({
    Job? job,
    List<ChecklistItem>? checklist,
    List<JobNote>? notes,
    JobStatus? newStatus,
    bool? isLoading,
    String? error,
  }) =>
      JobEditState(
        job: job ?? this.job,
        checklist: checklist ?? this.checklist,
        notes: notes ?? this.notes,
        newStatus: newStatus ?? this.newStatus,
        isLoading: isLoading ?? this.isLoading,
        error: error ?? this.error,
      );
}

class JobEditNotifier extends StateNotifier<JobEditState> {
  JobEditNotifier(this._initialJob) : super(JobEditState(job: _initialJob)) {
    _initialize();
  }

  final Job? _initialJob;

  void _initialize() {
    if (_initialJob != null) {
      state = state.copyWith(
        checklist: _initialJob.checklist,
        notes: _initialJob.notes,
      );
    }
  }

  // Toggle Checklist Item
  void toggleChecklistItem(String itemId) {
    final updated = state.checklist.map((item) {
      if (item.id == itemId) {
        return item.copyWith(
          completed: !item.completed,
          completedAt: !item.completed ? DateTime.now() : null,
          completedBy: !item.completed ? 'current-user' : null,
        );
      }
      return item;
    }).toList();

    state = state.copyWith(checklist: updated);
  }

  // Add Note
  void addNote(String authorId, String authorName, String text) {
    final note = JobNote(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      author: authorId,
      authorName: authorName,
      text: text,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    state = state.copyWith(notes: [...state.notes, note]);
  }

  // Update Status
  void updateStatus(JobStatus newStatus) {
    // Validiere Status-Übergänge
    final currentStatus = state.job?.status;

    final validTransitions = {
      JobStatus.open: [JobStatus.inProgress, JobStatus.cancelled],
      JobStatus.inProgress: [JobStatus.pendingApproval, JobStatus.open, JobStatus.cancelled],
      JobStatus.pendingApproval: [JobStatus.completed, JobStatus.inProgress, JobStatus.cancelled],
      JobStatus.completed: [],
      JobStatus.cancelled: [JobStatus.open],
    };

    if (currentStatus != null && validTransitions[currentStatus]?.contains(newStatus) == true) {
      state = state.copyWith(newStatus: newStatus);
    } else {
      state = state.copyWith(error: 'Dieser Status-Übergang ist nicht erlaubt');
    }
  }

  // Save Changes (später: mit Firebase)
  Future<void> saveChanges(String userId, UserRole userRole) async {
    if (state.job == null) {
      state = state.copyWith(error: 'Kein Job geladen');
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      // TODO: Firebase Update
      // var updatedJob = state.job!.copyWith(
      //   checklist: state.checklist,
      //   notes: state.notes,
      //   status: state.newStatus ?? state.job!.status,
      //   updatedAt: DateTime.now(),
      // );

      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final jobEditProvider = StateNotifierProvider.family<JobEditNotifier, JobEditState, Job?>(
  (ref, job) => JobEditNotifier(job),
);
