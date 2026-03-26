import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../shared/models/job.dart';

class AttachmentUploadState {
  final List<JobAttachment> attachments;
  final bool isUploading;
  final String? error;
  final double? uploadProgress;

  AttachmentUploadState({
    this.attachments = const [],
    this.isUploading = false,
    this.error,
    this.uploadProgress,
  });

  AttachmentUploadState copyWith({
    List<JobAttachment>? attachments,
    bool? isUploading,
    String? error,
    double? uploadProgress,
  }) =>
      AttachmentUploadState(
        attachments: attachments ?? this.attachments,
        isUploading: isUploading ?? this.isUploading,
        error: error ?? this.error,
        uploadProgress: uploadProgress ?? this.uploadProgress,
      );
}

class AttachmentUploadNotifier extends StateNotifier<AttachmentUploadState> {
  AttachmentUploadNotifier(this._jobId) : super(AttachmentUploadState());

  final String _jobId;
  final _imagePicker = ImagePicker();

  Future<void> pickAndUploadImage() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (pickedFile == null) return;

      state = state.copyWith(isUploading: true, error: null);

      // Simuliere Upload mit Progress
      for (int i = 0; i <= 100; i += 20) {
        await Future.delayed(const Duration(milliseconds: 200));
        state = state.copyWith(uploadProgress: i / 100);
      }

      final fileName = 'IMG_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final mockUrl = 'gs://bucket/jobs/$_jobId/$fileName';

      final attachment = JobAttachment(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        fileName: fileName,
        url: mockUrl,
        uploadedBy: 'current-user',
        uploadedAt: DateTime.now(),
        size: File(pickedFile.path).lengthSync(),
      );

      state = state.copyWith(
        attachments: [...state.attachments, attachment],
        isUploading: false,
        uploadProgress: null,
      );
    } catch (e) {
      state = state.copyWith(
        error: 'Fehler beim Upload: $e',
        isUploading: false,
        uploadProgress: null,
      );
    }
  }

  void removeAttachment(String attachmentId) {
    state = state.copyWith(
      attachments: state.attachments.where((a) => a.id != attachmentId).toList(),
    );
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final attachmentUploadProvider =
    StateNotifierProvider.family<AttachmentUploadNotifier, AttachmentUploadState, String>(
  (ref, jobId) => AttachmentUploadNotifier(jobId),
);
