import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/tag_providers.dart';

/// A reusable tag input field with autocomplete support.
/// 
/// Features:
/// - Type to search for existing tags (partial matching - contains)
/// - Shows dropdown with matching tags directly below the field
/// - Selected tags displayed as chips below
/// - Can be configured to allow or disallow creating new tags
class TagInputField extends ConsumerStatefulWidget {
  /// Currently selected tags
  final List<String> selectedTags;
  
  /// Callback when tags change
  final ValueChanged<List<String>> onTagsChanged;
  
  /// If true, user can add tags that don't exist in the repository
  final bool allowNewTags;
  
  /// Placeholder text for the input field
  final String? hintText;
  
  /// Whether the field is enabled
  final bool enabled;

  const TagInputField({
    super.key,
    required this.selectedTags,
    required this.onTagsChanged,
    this.allowNewTags = false,
    this.hintText,
    this.enabled = true,
  });

  @override
  ConsumerState<TagInputField> createState() => _TagInputFieldState();
}

class _TagInputFieldState extends ConsumerState<TagInputField> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _showDropdown = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (mounted && _focusNode.hasFocus && _controller.text.trim().isNotEmpty) {
      setState(() {
        _showDropdown = true;
      });
    }
  }

  void _hideDropdown() {
    if (mounted && _showDropdown) {
      setState(() {
        _showDropdown = false;
      });
    }
  }

  void _addTag(String tag) {
    final trimmed = tag.trim();
    if (trimmed.isEmpty) return;
    if (widget.selectedTags.contains(trimmed)) return;

    final newTags = [...widget.selectedTags, trimmed];
    widget.onTagsChanged(newTags);
    _controller.clear();
    _hideDropdown();
    _focusNode.requestFocus();
  }

  void _removeTag(String tag) {
    final newTags = widget.selectedTags.where((t) => t != tag).toList();
    widget.onTagsChanged(newTags);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final trimmedQuery = _controller.text.trim().toLowerCase();
    
    // Get all tags from repository
    final allTags = ref.watch(allTagsProvider);
    
    // Filter tags that CONTAIN the search query (partial matching)
    final matchingTags = allTags.when(
      data: (tags) => tags
          .where((tag) => tag.toLowerCase().contains(trimmedQuery))
          .where((tag) => !widget.selectedTags.contains(tag))
          .toList()
        ..sort(),
      loading: () => <String>[],
      error: (_, __) => <String>[],
    );

    // Check if current text is a new tag (not in repository at all)
    final allTagNames = allTags.when(
      data: (tags) => tags,
      loading: () => <String>{},
      error: (_, __) => <String>{},
    );
    final isNewTag = widget.allowNewTags && 
                     trimmedQuery.isNotEmpty && 
                     !allTagNames.any((tag) => tag.toLowerCase() == trimmedQuery);

    final hasDropdownContent = matchingTags.isNotEmpty || isNewTag;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Input field
        TextField(
          controller: _controller,
          focusNode: _focusNode,
          enabled: widget.enabled,
          decoration: InputDecoration(
            hintText: widget.hintText ?? 'Search tags...',
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor: theme.colorScheme.surfaceContainerHighest,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            suffixIcon: widget.allowNewTags && isNewTag
                ? IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () => _addTag(trimmedQuery),
                  )
                : null,
          ),
          onChanged: (text) {
            setState(() {
              _showDropdown = text.trim().isNotEmpty;
            });
          },
          onSubmitted: (value) {
            if (widget.allowNewTags) {
              _addTag(value);
            } else if (matchingTags.isNotEmpty) {
              _addTag(matchingTags.first);
            }
          },
        ),

        // Dropdown directly below the text field (takes up space in layout)
        if (_showDropdown && hasDropdownContent)
          Container(
            margin: const EdgeInsets.only(top: 4),
            constraints: const BoxConstraints(maxHeight: 200),
            decoration: BoxDecoration(
              border: Border.all(color: theme.colorScheme.outline),
              borderRadius: BorderRadius.circular(8),
              color: theme.colorScheme.surface,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: matchingTags.length + (isNewTag ? 1 : 0),
                itemBuilder: (context, index) {
                  if (isNewTag && index == 0) {
                    return ListTile(
                      dense: true,
                      leading: const Icon(Icons.add, size: 20),
                      title: Text('Add "${_controller.text.trim()}"'),
                      subtitle: const Text('New tag'),
                      onTap: () => _addTag(_controller.text.trim()),
                    );
                  }
                  
                  final tagIndex = isNewTag ? index - 1 : index;
                  final tag = matchingTags[tagIndex];
                  return ListTile(
                    dense: true,
                    title: Text(tag),
                    onTap: () => _addTag(tag),
                  );
                },
              ),
            ),
          ),

        // Selected tags chips
        if (widget.selectedTags.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.selectedTags.map((tag) {
                return Chip(
                  label: Text(tag),
                  deleteIcon: const Icon(Icons.close, size: 18),
                  onDeleted: widget.enabled ? () => _removeTag(tag) : null,
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}
