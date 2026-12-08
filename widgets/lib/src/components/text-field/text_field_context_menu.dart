import 'package:flutter/material.dart';

/// Default context menu for [MechanixTextField] and [MechanixTextFormField].
///
/// Always shows Paste for editable fields, without relying on
/// `Clipboard.hasStrings`.
///
/// Items shown:
/// * **Cut**: when text is selected, the field is editable and not obscured.
/// * **Copy**: when text is selected and the field is not obscured.
/// * **Paste**: whenever the field is editable.
/// * **Select all**: when the field has text that isn't already all selected.
abstract final class MechanixTextFieldContextMenu {
  /// Builds the menu as a single horizontal row.
  static Widget builder(
    BuildContext context,
    EditableTextState editableTextState,
  ) {
    final items = buttonItems(editableTextState);
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }
    final anchors = editableTextState.contextMenuAnchors;

    return TextSelectionToolbar(
      anchorAbove: anchors.primaryAnchor,
      anchorBelow: anchors.secondaryAnchor ?? anchors.primaryAnchor,
      toolbarBuilder: (context, child) => Material(
        borderRadius: BorderRadius.zero,
        clipBehavior: Clip.antiAlias,
        elevation: 1,
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        child: child,
      ),
      children: [
        for (final item in items)
          TextSelectionToolbarTextButton(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            onPressed: item.onPressed,
            child: Text(
              AdaptiveTextSelectionToolbar.getButtonLabel(context, item),
              style: const TextStyle(fontSize: 16),
            ),
          ),
      ],
    );
  }

  /// The Cut, Copy, Paste and Select all items for the current state.
  static List<ContextMenuButtonItem> buttonItems(
    EditableTextState editableTextState,
  ) {
    final widget = editableTextState.widget;
    final value = editableTextState.textEditingValue;
    final selection = value.selection;

    final editable = !widget.readOnly;
    final obscured = widget.obscureText;
    final hasSelection = selection.isValid && !selection.isCollapsed;
    final allSelected =
        selection.isValid &&
        selection.start == 0 &&
        selection.end == value.text.length;

    return <ContextMenuButtonItem>[
      if (hasSelection && editable && !obscured)
        ContextMenuButtonItem(
          type: ContextMenuButtonType.cut,
          onPressed: () =>
              editableTextState.cutSelection(SelectionChangedCause.toolbar),
        ),
      if (hasSelection && !obscured)
        ContextMenuButtonItem(
          type: ContextMenuButtonType.copy,
          onPressed: () =>
              editableTextState.copySelection(SelectionChangedCause.toolbar),
        ),
      if (editable)
        ContextMenuButtonItem(
          type: ContextMenuButtonType.paste,
          onPressed: () => _paste(editableTextState),
        ),
      if (value.text.isNotEmpty && !allSelected)
        ContextMenuButtonItem(
          type: ContextMenuButtonType.selectAll,
          onPressed: () =>
              editableTextState.selectAll(SelectionChangedCause.toolbar),
        ),
    ];
  }

  static Future<void> _paste(EditableTextState editableTextState) async {
    // pasteText needs a valid selection; place the caret at the end if none.
    final value = editableTextState.textEditingValue;
    if (!value.selection.isValid) {
      editableTextState.userUpdateTextEditingValue(
        value.copyWith(
          selection: TextSelection.collapsed(offset: value.text.length),
        ),
        SelectionChangedCause.toolbar,
      );
    }
    try {
      await editableTextState.pasteText(SelectionChangedCause.toolbar);
    } finally {
      // pasteText leaves the menu open when the clipboard is empty or fails.
      if (editableTextState.mounted) editableTextState.hideToolbar();
    }
  }
}
