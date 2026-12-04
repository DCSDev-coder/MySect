import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'modern_form_dialog.dart';

/// Type-to-search input that surfaces closest matching suggestions as the
/// secretary types, replacing static dropdowns.
class SearchableAutocompleteField extends StatefulWidget {
  final String labelText;
  final String? hintText;
  final String initialValue;
  final List<String> options;
  final ValueChanged<String> onSelected;
  final ValueChanged<String>? onChanged;

  const SearchableAutocompleteField({
    super.key,
    required this.labelText,
    this.hintText,
    required this.initialValue,
    required this.options,
    required this.onSelected,
    this.onChanged,
  });

  @override
  State<SearchableAutocompleteField> createState() =>
      _SearchableAutocompleteFieldState();
}

class _SearchableAutocompleteFieldState
    extends State<SearchableAutocompleteField> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    _focusNode = FocusNode();
  }

  @override
  void didUpdateWidget(covariant SearchableAutocompleteField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue &&
        !_focusNode.hasFocus &&
        _controller.text != widget.initialValue) {
      _controller.text = widget.initialValue;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  List<String> _rankMatches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    final startsWith = <String>[];
    final contains = <String>[];
    for (final opt in widget.options) {
      final lower = opt.toLowerCase();
      if (lower.startsWith(q)) {
        startsWith.add(opt);
      } else if (lower.contains(q)) {
        contains.add(opt);
      }
    }
    return [...startsWith, ...contains];
  }

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<String>(
      textEditingController: _controller,
      focusNode: _focusNode,
      optionsBuilder: (textEditingValue) => _rankMatches(textEditingValue.text),
      onSelected: (selection) {
        widget.onSelected(selection);
      },
      fieldViewBuilder: (ctx, textCtrl, focusNode, onFieldSubmitted) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ModernFieldLabel(widget.labelText),
            TextFormField(
              controller: textCtrl,
              focusNode: focusNode,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                color: const Color(0xFF0F172A),
              ),
              onChanged: (val) {
                setState(() {});
                widget.onChanged?.call(val);
              },
              onFieldSubmitted: (_) => onFieldSubmitted(),
              decoration: modernInputDecoration(
                hintText: widget.hintText ?? 'Type to search...',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 17,
                  color: Color(0xFF64748B),
                ),
                suffixIcon: textCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: Color(0xFF94A3B8),
                        ),
                        onPressed: () {
                          textCtrl.clear();
                          setState(() {});
                          widget.onChanged?.call('');
                        },
                      )
                    : null,
              ),
            ),
          ],
        );
      },
      optionsViewBuilder: (ctx, onSelected, options) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 8,
            shadowColor: Colors.black.withValues(alpha: 0.12),
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 200, maxWidth: 420),
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 4),
                shrinkWrap: true,
                itemCount: options.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                itemBuilder: (context, index) {
                  final option = options.elementAt(index);
                  return ListTile(
                    dense: true,
                    title: Text(
                      option,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    onTap: () => onSelected(option),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
