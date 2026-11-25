import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uva_admin_app/core/network/app_exceptions.dart';
import 'package:uva_admin_app/core/network/result.dart';
import 'package:uva_admin_app/features/auth/providers/auth_provider.dart';
import '../data/student_repository.dart';
import '../models/student_model.dart';

final studentRepositoryProvider = Provider<StudentRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return StudentRepository(apiClient);
});

class StudentNotifier extends AsyncNotifier<List<StudentItem>> {
  StudentRepository get _repository => ref.read(studentRepositoryProvider);

  Future<List<StudentItem>> _fetchStudents() async {
    final items = await _repository.getAdminStudents();
    items.sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    return items;
  }

  @override
  FutureOr<List<StudentItem>> build() async {
    return _fetchStudents();
  }

  Future<void> fetchStudents() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchStudents());
  }

  Future<Result<void, AppException>> createStudent({
    required String studentName,
    required String description,
    required int displayOrder,
    String? photoPath,
  }) async {
    try {
      await _repository.createStudent(
        studentName: studentName,
        description: description,
        displayOrder: displayOrder,
        photoPath: photoPath,
      );
      await fetchStudents();
      return const Success(null);
    } catch (e) {
      final appEx = e is AppException ? e : AppException(e.toString());
      return Failure(appEx);
    }
  }

  Future<Result<void, AppException>> updateStudent({
    required int id,
    required String studentName,
    required String description,
    required bool isActive,
    required int displayOrder,
    String? photoUrl,
    String? photoFileName,
    String? photoPath,
  }) async {
    try {
      await _repository.updateStudent(
        id: id,
        studentName: studentName,
        description: description,
        isActive: isActive,
        displayOrder: displayOrder,
        photoUrl: photoUrl,
        photoFileName: photoFileName,
        photoPath: photoPath,
      );
      await fetchStudents();
      return const Success(null);
    } catch (e) {
      final appEx = e is AppException ? e : AppException(e.toString());
      return Failure(appEx);
    }
  }

  Future<Result<void, AppException>> toggleActiveStatus(StudentItem item) async {
    try {
      await _repository.updateStudent(
        id: item.studentId,
        studentName: item.studentName,
        description: item.description ?? '',
        isActive: !item.isActive,
        displayOrder: item.displayOrder,
        photoUrl: item.photoUrl,
        photoFileName: item.photoFileName,
      );

      final current = state.asData?.value;
      if (current != null) {
        state = AsyncValue.data(current.map((i) {
          if (i.studentId == item.studentId) {
            return i.copyWith(isActive: !item.isActive);
          }
          return i;
        }).toList());
      }
      return const Success(null);
    } catch (e) {
      await fetchStudents();
      final appEx = e is AppException ? e : AppException(e.toString());
      return Failure(appEx);
    }
  }

  Future<Result<void, AppException>> deleteStudent(int id) async {
    try {
      await _repository.deleteStudent(id);
      final current = state.asData?.value;
      if (current != null) {
        state = AsyncValue.data(current.where((i) => i.studentId != id).toList());
      }
      return const Success(null);
    } catch (e) {
      final appEx = e is AppException ? e : AppException(e.toString());
      return Failure(appEx);
    }
  }
}

final studentNotifierProvider =
    AsyncNotifierProvider<StudentNotifier, List<StudentItem>>(StudentNotifier.new);
