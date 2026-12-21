import 'package:flutter/foundation.dart';

typedef PageLoader<T> = Future<List<T>> Function(int page);

/// Page 1 is a replacement; subsequent pages are append-only.
/// Refresh invalidates older pagination requests without cancelling transport.
class RefreshController<T> extends ChangeNotifier {
  RefreshController({
    required PageLoader<T> loader,
    required this.pageSize,
    Iterable<T> initialItems = const [],
  }) : assert(pageSize > 0),
       _loader = loader,
       _items = List<T>.of(initialItems),
       _nextPage = initialItems.isEmpty ? 1 : 2,
       _hasMore = initialItems.isEmpty || initialItems.length >= pageSize;

  final PageLoader<T> _loader;
  final int pageSize;
  List<T> _items;
  int _nextPage;
  bool _hasMore;
  int _generation = 0;
  bool _refreshing = false;
  bool _loadingMore = false;
  bool _disposed = false;
  Object? _error;

  List<T> get items => List<T>.unmodifiable(_items);
  int get nextPage => _nextPage;
  bool get hasMore => _hasMore;
  bool get refreshing => _refreshing;
  bool get loadingMore => _loadingMore;
  Object? get error => _error;

  Future<void> refresh() async {
    if (_disposed || _refreshing) return;
    final generation = ++_generation;
    _refreshing = true;
    _loadingMore = false;
    _error = null;
    notifyListeners();

    try {
      final firstPage = await _loader(1);
      if (_disposed || generation != _generation) return;
      _items = List<T>.of(firstPage);
      _nextPage = 2;
      _hasMore = firstPage.length >= pageSize;
    } catch (error) {
      if (!_disposed && generation == _generation) _error = error;
    } finally {
      if (!_disposed && generation == _generation) {
        _refreshing = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadMore() async {
    if (_disposed || _refreshing || _loadingMore || !_hasMore) return;
    final generation = _generation;
    final page = _nextPage;
    _loadingMore = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _loader(page);
      if (_disposed || generation != _generation) return;
      _items.addAll(result);
      _nextPage = page + 1;
      _hasMore = result.length >= pageSize;
    } catch (error) {
      if (!_disposed && generation == _generation) _error = error;
    } finally {
      if (!_disposed && generation == _generation) {
        _loadingMore = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
