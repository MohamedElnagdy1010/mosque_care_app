sealed class MosqueNeedsState {
  const MosqueNeedsState();
}

class MosqueNeedsInitial extends MosqueNeedsState {
  const MosqueNeedsInitial();
}

class MosqueNeedsLoading extends MosqueNeedsState {
  const MosqueNeedsLoading();
}

class MosqueNeedsLoaded extends MosqueNeedsState {
  const MosqueNeedsLoaded({
    required this.items,
    required this.total,
    required this.page,
    required this.totalPages,
    this.isLoadingMore = false,
    this.loadMoreError = false,
  });

  final List<Map<String, dynamic>> items;
  final int total;
  final int page;
  final int totalPages;

  final bool isLoadingMore;
  final bool loadMoreError;

  bool get isEmpty => items.isEmpty;
  bool get hasMore => page < totalPages;

  MosqueNeedsLoaded copyWith({
    List<Map<String, dynamic>>? items,
    int? total,
    int? page,
    int? totalPages,
    bool? isLoadingMore,
    bool? loadMoreError,
  }) {
    return MosqueNeedsLoaded(
      items: items ?? this.items,
      total: total ?? this.total,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: loadMoreError ?? this.loadMoreError,
    );
  }
}

class MosqueNeedsError extends MosqueNeedsState {
  const MosqueNeedsError(this.message);

  final String message;
}
