import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/progress_model.dart';
import '../../data/repositories/progress_repository.dart';

/// State class for progress
class ProgressState {
  final List<ProgressModel> progressItems;
  final bool isLoading;
  final String? error;
  final String selectedCategory;

  ProgressState({
    this.progressItems = const [],
    this.isLoading = false,
    this.error,
    this.selectedCategory = 'All',
  });

  ProgressState copyWith({
    List<ProgressModel>? progressItems,
    bool? isLoading,
    String? error,
    String? selectedCategory,
  }) {
    return ProgressState(
      progressItems: progressItems ?? this.progressItems,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      selectedCategory: selectedCategory ?? this.selectedCategory,
    );
  }

  // Computed properties
  List<ProgressModel> get completedItems =>
      progressItems.where((item) => item.isCompleted).toList();

  List<ProgressModel> get activeItems =>
      progressItems.where((item) => !item.isCompleted).toList();

  int get totalProgress {
    if (progressItems.isEmpty) return 0;
    final total = progressItems.fold<int>(
      0,
          (sum, item) => sum + item.progressPercentage,
    );
    return total ~/ progressItems.length;
  }

  Map<String, int> get progressByCategory {
    final Map<String, int> categoryProgress = {};
    for (var item in progressItems) {
      categoryProgress[item.category] =
          (categoryProgress[item.category] ?? 0) + 1;
    }
    return categoryProgress;
  }
}

/// Progress provider using StateNotifier
class ProgressNotifier extends StateNotifier<ProgressState> {
  final ProgressRepository _repository;

  ProgressNotifier(this._repository) : super(ProgressState()) {
    _loadProgress();
  }

  /// Load all progress items
  Future<void> _loadProgress() async {
    state = state.copyWith(isLoading: true);
    try {
      final items = await _repository.getAllProgress();
      state = state.copyWith(
        progressItems: items,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        error: e.toString(),
        isLoading: false,
      );
    }
  }

  /// Add new progress item
  Future<void> addProgress({
    required String title,
    required String description,
    required String category,
    List<String>? milestones,
  }) async {
    final newProgress = ProgressModel(
      id: const Uuid().v4(),
      title: title,
      description: description,
      category: category,
      createdAt: DateTime.now(),
      milestones: milestones,
    );

    try {
      await _repository.saveProgress(newProgress);
      state = state.copyWith(
        progressItems: [...state.progressItems, newProgress],
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  /// Update progress percentage
  Future<void> updateProgressPercentage(String id, int percentage) async {
    final item = state.progressItems.firstWhere((p) => p.id == id);
    final updated = item.copyWith(
      progressPercentage: percentage.clamp(0, 100),
      isCompleted: percentage >= 100,
      completedAt: percentage >= 100 ? DateTime.now() : null,
    );

    try {
      await _repository.updateProgress(updated);
      state = state.copyWith(
        progressItems: state.progressItems.map((p) => p.id == id ? updated : p).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  /// Mark as completed
  Future<void> markAsCompleted(String id) async {
    await updateProgressPercentage(id, 100);
  }

  /// Update progress notes
  Future<void> updateNotes(String id, String notes) async {
    final item = state.progressItems.firstWhere((p) => p.id == id);
    final updated = item.copyWith(notes: notes);

    try {
      await _repository.updateProgress(updated);
      state = state.copyWith(
        progressItems: state.progressItems.map((p) => p.id == id ? updated : p).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  /// Delete progress item
  Future<void> deleteProgress(String id) async {
    try {
      await _repository.deleteProgress(id);
      state = state.copyWith(
        progressItems: state.progressItems.where((p) => p.id != id).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  /// Filter by category
  void filterByCategory(String category) {
    state = state.copyWith(selectedCategory: category);
  }

  /// Get filtered progress items
  List<ProgressModel> getFilteredItems() {
    if (state.selectedCategory == 'All') {
      return state.progressItems;
    }
    return state.progressItems
        .where((item) => item.category == state.selectedCategory)
        .toList();
  }

  /// Get progress statistics
  Map<String, dynamic> getStatistics() {
    return {
      'total': state.progressItems.length,
      'completed': state.completedItems.length,
      'active': state.activeItems.length,
      'averageProgress': state.totalProgress,
      'byCategory': state.progressByCategory,
    };
  }
}

/// Provider for progress repository
final progressRepositoryProvider = Provider<ProgressRepository>((ref) {
  return ProgressRepository();
});

/// Main progress provider
final progressProvider = StateNotifierProvider<ProgressNotifier, ProgressState>((ref) {
  final repository = ref.watch(progressRepositoryProvider);
  return ProgressNotifier(repository);
});