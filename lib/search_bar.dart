import 'package:flutter/material.dart';
import 'l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SearchBarWidget extends StatefulWidget {
  final Function(String) onSearch;
  final Function(String)? onSubmit;
  final VoidCallback onClose;

  const SearchBarWidget({
    Key? key, 
    required this.onSearch,
    this.onSubmit,
    required this.onClose,
  }) : super(key: key);

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  List<String> _searchHistory = [];
  bool _showHistory = false;
  static const int _maxHistoryItems = 10;

  @override
  void initState() {
    super.initState();
    _loadSearchHistory();
    
    _focusNode.addListener(() {
      setState(() {
        _showHistory = _focusNode.hasFocus && _controller.text.isEmpty && _searchHistory.isNotEmpty;
      });
    });
  }

  Future<void> _loadSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _searchHistory = prefs.getStringList('search_history') ?? [];
    });
  }

  Future<void> _saveToHistory(String query) async {
    if (query.trim().isEmpty) return;
    
    final prefs = await SharedPreferences.getInstance();
    
    // Eliminar duplicados y agregar al inicio
    _searchHistory.remove(query);
    _searchHistory.insert(0, query);
    
    // Limitar a las últimas N búsquedas
    if (_searchHistory.length > _maxHistoryItems) {
      _searchHistory = _searchHistory.sublist(0, _maxHistoryItems);
    }
    
    await prefs.setStringList('search_history', _searchHistory);
    setState(() {});
  }

  Future<void> _clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('search_history');
    setState(() {
      _searchHistory = [];
      _showHistory = false;
    });
  }

  void _selectHistoryItem(String query) {
    _controller.text = query;
    setState(() {
      _showHistory = false;
    });
    widget.onSearch(query);
    widget.onSubmit?.call(query);
    _saveToHistory(query);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            autofocus: true,
            onChanged: (value) {
              setState(() {
                _showHistory = value.isEmpty && _searchHistory.isNotEmpty;
              });
              widget.onSearch(value);
            },
            onSubmitted: (value) {
              if (value.isNotEmpty) {
                _saveToHistory(value);
                setState(() {
                  _showHistory = false;
                });
                widget.onSubmit?.call(value);
              }
            },
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context)!.searchHint,
              prefixIcon: const Icon(Icons.search, color: Colors.green),
              suffixIcon: _controller.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _controller.clear();
                        setState(() {
                          _showHistory = _searchHistory.isNotEmpty;
                        });
                        widget.onSearch('');
                      },
                    )
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: widget.onClose,
                    ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        
        // Historial de búsqueda
        if (_showHistory && _searchHistory.isNotEmpty)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Cerques recents',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[700],
                        ),
                      ),
                      TextButton(
                        onPressed: _clearHistory,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 0),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Esborrar',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.red[400],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _searchHistory.length,
                  itemBuilder: (context, index) {
                    final query = _searchHistory[index];
                    return ListTile(
                      dense: true,
                      leading: const Icon(
                        Icons.history,
                        color: Colors.grey,
                        size: 20,
                      ),
                      title: Text(
                        query,
                        style: const TextStyle(fontSize: 14),
                      ),
                      onTap: () => _selectHistoryItem(query),
                    );
                  },
                ),
              ],
            ),
          ),
      ],
    );
  }
}
