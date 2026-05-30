import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';

// Model cho mỗi file upload
class UploadItem {
  final String fileName;
  final String fileSize;
  final String fileType; // ae, ps, ai, other
  final File file;
  double progress; // 0.0 -> 1.0
  UploadStatus status;
  UploadTask? uploadTask;

  UploadItem({
    required this.fileName,
    required this.fileSize,
    required this.fileType,
    required this.file,
    this.progress = 0.0,
    this.status = UploadStatus.uploading,
    this.uploadTask,
  });
}

enum UploadStatus { uploading, paused, done, cancelled }

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final List<UploadItem> _uploads = [];

  // Chọn file và bắt đầu upload
  Future<void> _pickAndUpload() async {
    final result = await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result == null) return;

    for (final pFile in result.files) {
      if (pFile.path == null) continue;
      final file = File(pFile.path!);
      final fileName = pFile.name;
      final fileSize = _formatSize(pFile.size);
      final fileType = _getFileType(fileName);

      final ref = FirebaseStorage.instance
          .ref()
          .child('uploads/$fileName');

      final uploadTask = ref.putFile(file);

      final item = UploadItem(
        fileName: fileName,
        fileSize: fileSize,
        fileType: fileType,
        file: file,
        uploadTask: uploadTask,
      );

      setState(() => _uploads.add(item));

      // Lắng nghe tiến trình
      uploadTask.snapshotEvents.listen((snapshot) {
        final progress =
            snapshot.bytesTransferred / snapshot.totalBytes;
        setState(() {
          item.progress = progress;
          if (snapshot.state == TaskState.paused) {
            item.status = UploadStatus.paused;
          } else if (snapshot.state == TaskState.running) {
            item.status = UploadStatus.uploading;
          }
        });
      }, onDone: () {
        setState(() => item.status = UploadStatus.done);
      }, onError: (_) {
        setState(() => item.status = UploadStatus.cancelled);
      });

      // Đợi upload xong
      uploadTask.whenComplete(() {
        setState(() => item.status = UploadStatus.done);
      }).catchError((_) {
        setState(() => item.status = UploadStatus.cancelled);
      });
    }
  }

  String _formatSize(int bytes) {
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)}KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)}MB';
  }

  String _getFileType(String name) {
    final ext = name.split('.').last.toLowerCase();
    if (['aep', 'ae'].contains(ext)) return 'ae';
    if (['psd', 'ps'].contains(ext)) return 'ps';
    if (['ai'].contains(ext)) return 'ai';
    return 'other';
  }

  void _pause(UploadItem item) {
    item.uploadTask?.pause();
  }

  void _resume(UploadItem item) {
    item.uploadTask?.resume();
  }

  void _cancel(UploadItem item) {
    item.uploadTask?.cancel();
    setState(() {
      item.status = UploadStatus.cancelled;
    });
  }

  void _removeItem(UploadItem item) {
    _cancel(item);
    setState(() => _uploads.remove(item));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEF4FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEEF4FF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.grey),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Upload',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w500),
        ),
        centerTitle: true,
        actions: _uploads.isNotEmpty
            ? [
          TextButton(
            onPressed: () => setState(() => _uploads.clear()),
            child: const Text('Edit',
                style: TextStyle(color: Colors.blue)),
          )
        ]
            : null,
      ),
      body: Column(
        children: [
          Expanded(
            child: _uploads.isEmpty
                ? _buildEmptyState()
                : _buildFileList(),
          ),
          _buildChooseFileButton(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              // Background cards
              Positioned(
                top: 10,
                left: 20,
                child: Transform.rotate(
                  angle: -0.3,
                  child: _miniCard(Colors.purple.shade100),
                ),
              ),
              Positioned(
                top: 5,
                right: 20,
                child: Transform.rotate(
                  angle: 0.3,
                  child: _miniCard(Colors.pink.shade100),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 30,
                child: Transform.rotate(
                  angle: -0.15,
                  child: _miniCard(Colors.blue.shade100),
                ),
              ),
              // Cloud icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF64B5F6), Color(0xFF1976D2)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: const Icon(Icons.cloud_upload,
                    color: Colors.white, size: 40),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Choose files to upload',
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _miniCard(Color color) {
    return Container(
      width: 60,
      height: 70,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  Widget _buildFileList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: _uploads.length,
      itemBuilder: (_, i) => _buildFileItem(_uploads[i]),
    );
  }

  Widget _buildFileItem(UploadItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          // File type icon
          _fileTypeIcon(item.fileType),
          const SizedBox(width: 12),

          // File info + progress
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.fileName,
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w500),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      item.fileSize,
                      style: const TextStyle(
                          fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Progress bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: item.progress,
                    minHeight: 5,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _progressColor(item.fileType),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Action button
          _actionButton(item),
        ],
      ),
    );
  }

  Widget _actionButton(UploadItem item) {
    if (item.status == UploadStatus.done) {
      return const Icon(Icons.check, color: Colors.green, size: 20);
    }
    if (item.status == UploadStatus.cancelled) {
      return IconButton(
        icon: const Icon(Icons.close, color: Colors.red, size: 20),
        onPressed: () => _removeItem(item),
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
      );
    }
    if (item.status == UploadStatus.paused) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => _resume(item),
            child: const Icon(Icons.play_arrow,
                color: Colors.blue, size: 22),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () => _cancel(item),
            child: const Icon(Icons.stop, color: Colors.red, size: 20),
          ),
        ],
      );
    }
    // Uploading
    return GestureDetector(
      onTap: () => _pause(item),
      child: const Icon(Icons.pause, color: Colors.orange, size: 22),
    );
  }

  Widget _fileTypeIcon(String type) {
    Color bg;
    String label;
    switch (type) {
      case 'ae':
        bg = const Color(0xFF9C6ADE);
        label = 'AE';
        break;
      case 'ps':
        bg = const Color(0xFF31A8FF);
        label = 'PS';
        break;
      case 'ai':
        bg = const Color(0xFFFF7C00);
        label = 'Ai';
        break;
      default:
        bg = Colors.grey;
        label = '?';
    }
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Text(label,
          style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13)),
    );
  }

  Color _progressColor(String type) {
    switch (type) {
      case 'ae': return Colors.green;
      case 'ps': return Colors.blue;
      case 'ai': return Colors.orange;
      default: return Colors.blue;
    }
  }

  Widget _buildChooseFileButton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _pickAndUpload,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4B8EFF),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          child: const Text(
            'Choose File',
            style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }
}