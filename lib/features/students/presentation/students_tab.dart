import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uva_admin_app/core/constants/app_colors.dart';
import 'package:uva_admin_app/core/constants/app_dimens.dart';
import 'package:uva_admin_app/core/widgets/app_card.dart';
import 'package:uva_admin_app/core/widgets/cached_image_view.dart';
import 'package:uva_admin_app/core/widgets/confirmation_dialog.dart';
import 'package:uva_admin_app/core/widgets/empty_state_view.dart';
import 'package:uva_admin_app/core/widgets/error_state_view.dart';
import 'package:uva_admin_app/core/widgets/shimmer_box.dart';
import 'package:uva_admin_app/core/widgets/status_badge.dart';
import '../models/student_model.dart';
import '../providers/student_provider.dart';
import 'widgets/student_form_sheet.dart';

enum StudentFilter { all, active, inactive }

class StudentsTab extends ConsumerStatefulWidget {
  final VoidCallback? onOpenDrawer;
  final VoidCallback? onLogout;

  const StudentsTab({
    super.key,
    this.onOpenDrawer,
    this.onLogout,
  });

  @override
  ConsumerState<StudentsTab> createState() => _StudentsTabState();
}

class _StudentsTabState extends ConsumerState<StudentsTab> {
  StudentFilter _currentFilter = StudentFilter.all;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openAddSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StudentFormSheet(
        onSave: ({
          int? id,
          required String studentName,
          required String description,
          required int displayOrder,
          bool isActive = true,
          String? photoPath,
        }) {
          return ref.read(studentNotifierProvider.notifier).createStudent(
                studentName: studentName,
                description: description,
                displayOrder: displayOrder,
                photoPath: photoPath,
              );
        },
      ),
    );
  }

  void _openEditSheet(StudentItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StudentFormSheet(
        initialItem: item,
        onSave: ({
          int? id,
          required String studentName,
          required String description,
          required int displayOrder,
          bool isActive = true,
          String? photoPath,
        }) {
          return ref.read(studentNotifierProvider.notifier).updateStudent(
                id: item.studentId,
                studentName: studentName,
                description: description,
                isActive: isActive,
                displayOrder: displayOrder,
                photoUrl: item.photoUrl,
                photoFileName: item.photoFileName,
              );
        },
      ),
    );
  }

  Future<void> _handleDelete(StudentItem item) async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Delete Student Profile',
      message: 'Are you sure you want to permanently delete "${item.studentName}"? This action cannot be undone.',
      confirmText: 'Delete',
      isDestructive: true,
    );

    if (confirmed) {
      final result = await ref.read(studentNotifierProvider.notifier).deleteStudent(item.studentId);
      if (mounted) {
        if (result.isSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Student removed successfully'),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else {
          final errorMsg = result.errorOrNull?.message ?? 'Failed to delete student';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMsg),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(studentNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        leading: widget.onOpenDrawer != null
            ? IconButton(
                icon: const Icon(Icons.menu),
                tooltip: 'Open Menu',
                onPressed: widget.onOpenDrawer,
              )
            : null,
        title: const Text('Students & Reviews'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_rounded, color: AppColors.primary),
            tooltip: 'Add Student',
            onPressed: _openAddSheet,
          ),
          if (widget.onLogout != null)
            IconButton(
              icon: const Icon(Icons.power_settings_new_rounded, color: AppColors.primary),
              tooltip: 'Sign Out',
              onPressed: widget.onLogout,
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddSheet,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_rounded),
        label: const Text('Add Student'),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(studentNotifierProvider.notifier).fetchStudents(),
        child: studentsAsync.when(
          loading: () => _buildLoadingSkeleton(),
          error: (err, _) => ErrorStateView(
            message: err.toString(),
            onRetry: () => ref.read(studentNotifierProvider.notifier).fetchStudents(),
          ),
          data: (items) => _buildContent(items),
        ),
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return ListView.builder(
      padding: AppDimens.screenPadding,
      itemCount: 4,
      itemBuilder: (context, index) => const Padding(
        padding: EdgeInsets.only(bottom: 16),
        child: ShimmerBox(width: double.infinity, height: 110, borderRadius: 16),
      ),
    );
  }

  Widget _buildContent(List<StudentItem> allItems) {
    final filteredItems = allItems.where((item) {
      // Filter status
      if (_currentFilter == StudentFilter.active && !item.isActive) return false;
      if (_currentFilter == StudentFilter.inactive && item.isActive) return false;

      // Filter query
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchName = item.studentName.toLowerCase().contains(query);
        final matchDesc = item.description?.toLowerCase().contains(query) ?? false;
        if (!matchName && !matchDesc) return false;
      }
      return true;
    }).toList();

    return Column(
      children: [
        // Search Input
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            controller: _searchController,
            onChanged: (val) => setState(() => _searchQuery = val.trim()),
            decoration: InputDecoration(
              hintText: 'Search by student name or review...',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
          ),
        ),

        // Filter Chips Row
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              FilterChip(
                label: Text('All (${allItems.length})'),
                selected: _currentFilter == StudentFilter.all,
                onSelected: (_) => setState(() => _currentFilter = StudentFilter.all),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: Text('Active (${allItems.where((i) => i.isActive).length})'),
                selected: _currentFilter == StudentFilter.active,
                onSelected: (_) => setState(() => _currentFilter = StudentFilter.active),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: Text('Inactive (${allItems.where((i) => !i.isActive).length})'),
                selected: _currentFilter == StudentFilter.inactive,
                onSelected: (_) => setState(() => _currentFilter = StudentFilter.inactive),
              ),
            ],
          ),
        ),

        // List of Students
        Expanded(
          child: filteredItems.isEmpty
              ? EmptyStateView(
                  title: 'No Students Found',
                  message: allItems.isEmpty
                      ? 'No student profiles have been added yet.'
                      : 'No records match your filter/search criteria.',
                  icon: Icons.school_outlined,
                  actionText: allItems.isEmpty ? 'Add Student' : null,
                  onAction: allItems.isEmpty ? _openAddSheet : null,
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  itemCount: filteredItems.length,
                  itemBuilder: (context, index) {
                    final item = filteredItems[index];
                    return _buildStudentCard(item);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildStudentCard(StudentItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Circular Photo Avatar
            CachedImageView(
              imageUrl: item.photoUrl,
              width: 70,
              height: 70,
              borderRadius: 35,
              placeholderIcon: Icons.person_rounded,
            ),
            const SizedBox(width: 14),

            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.studentName,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      StatusBadge(
                        isActive: item.isActive,
                        onToggle: () async {
                          final res = await ref
                              .read(studentNotifierProvider.notifier)
                              .toggleActiveStatus(item);
                          if (res.isFailure && mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(res.errorOrNull?.message ?? 'Failed to update status'),
                                backgroundColor: AppColors.error,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (item.description != null && item.description!.isNotEmpty)
                    Text(
                      '"${item.description}"',
                      style: const TextStyle(
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Order: ${item.displayOrder}',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () => _openEditSheet(item),
                          ),
                          const SizedBox(width: 12),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.error),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () => _handleDelete(item),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
