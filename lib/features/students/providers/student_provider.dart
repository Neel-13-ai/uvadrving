import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uva_admin_app/features/auth/providers/auth_provider.dart';
import '../data/student_repository.dart';
import '../models/student_model.dart';

final studentRepositoryProvider = Provider<StudentRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return StudentRepository(apiClient);
});

class StudentNotifier extends Notifier<AsyncValue<List<StudentItem>>> {
  @override
  AsyncValue<List<StudentItem>> build() {
    Future.microtask(() => fetchStudents());
    return const AsyncValue.loading();
  }

  StudentRepository get _repository => ref.read(studentRepositoryProvider);

  Future<void> fetchStudents() async {
    state = const AsyncValue.loading();
    try {
      final items = await _repository.getAdminStudents();
      items.sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
      state = AsyncValue.data(items);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<bool> createStudent({
    required String studentName,
    required String description,
    required int displayOrder,
    required String photoPath,
  }) async {
    try {
      await _repository.createStudent(
        studentName: studentName,
        description: description,
        displayOrder: displayOrder,
        photoPath: photoPath,
      );
      await fetchStudents();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateStudent({
    required int id,
    required String studentName,
    required String description,
    required bool isActive,
    required int displayOrder,
    String? photoPath,
  }) async {
    try {
      await _repository.updateStudent(
        id: id,
        studentName: studentName,
        description: description,
        isActive: isActive,
        displayOrder: displayOrder,
        photoPath: photoPath,
      );
      await fetchStudents();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> toggleActiveStatus(StudentItem item) async {
    try {
      await _repository.updateStudent(
        id: item.studentId,
        studentName: item.studentName,
        description: item.description ?? '',
        isActive: !item.isActive,
        displayOrder: item.displayOrder,
      );

      state.whenData((items) {
        final updatedList = items.map((i) {
          if (i.studentId == item.studentId) {
            return i.copyWith(isActive: !item.isActive);
          }
          return i;
        }).toList();
        state = AsyncValue.data(updatedList);
      });
      return true;
    } catch (e) {
      await fetchStudents();
      return false;
    }
  }

  Future<bool> deleteStudent(int id) async {
    try {
      await _repository.deleteStudent(id);
      state.whenData((items) {
        state = AsyncValue.data(items.where((i) => i.studentId != id).toList());
      });
      return true;
    } catch (e) {
      return false;
    }
  }
}

final studentNotifierProvider =
    NotifierProvider<StudentNotifier, AsyncValue<List<StudentItem>>>(StudentNotifier.new);
