import 'package:flutter/foundation.dart';

class PageResult<T> {
  const PageResult(this.items, {required this.hasMore});
  final List<T> items;
  final bool hasMore;
}

typedef PageLoader<T> = Future<PageResult<T>> Function(int page);

/// Sequential one-based pagination. A failed page is never advanced.
class PaginationController<T> extends ChangeNotifier {
  PaginationController(this._loader);

  final PageLoader<T> _loader;
  final List<T> _items = [];
  int _nextPage = 1;
  bool _loading = false;
  bool _hasMore = true;
  bool _disposed = false;
  Object? _error;

  List<T> get items => List.unmodifiable(_items);
  bool get isLoading => _loading;
  bool get hasMore => _hasMore;
  Object? get error => _error;
  int get nextPage => _nextPage;

  Future<void> loadNext() async {
    if (_disposed || _loading || !_hasMore) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _loader(_nextPage);
      if (_disposed) return;
      _items.addAll(result.items);
      _nextPage++;
      _hasMore = result.hasMore;
    } catch (error) {
      if (!_disposed) _error = error;
    } finally {
      _loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
