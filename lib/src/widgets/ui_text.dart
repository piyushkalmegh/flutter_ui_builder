import 'package:flutter/material.dart';
import 'package:flutter_ui_builder/flutter_ui_builder.dart';

/// Semantic text roles supported by [UIText].
enum UITextVariant { display, title, body, caption }

/// Highlighted or tappable substring configuration for [UIText].
@immutable
class UITextHighlight {
  const UITextHighlight({this.style, this.onTap});

  final TextStyle? style;
  final VoidCallback? onTap;
}

/// Semantic text component reading typography and accent tokens from [UIScope].
class UIText extends StatefulWidget {
  const UIText(this.data, {
    super.key,
    this.variant = UITextVariant.body,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
    this.softWrap,
    this.selectable = false,
    this.highlights = const <String, UITextHighlight>{},
    this.expandable = false,
    this.showMoreText = 'Show more',
    this.showLessText = 'Show less',
    this.toggleStyle,
    this.toggleAlignment = AlignmentDirectional.centerEnd,
  });

  final String data;
  final UITextVariant variant;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;
  final bool? softWrap;
  final bool selectable;
  final Map<String, UITextHighlight> highlights;
  final bool expandable;
  final String showMoreText;
  final String showLessText;
  final TextStyle? toggleStyle;
  final AlignmentGeometry toggleAlignment;

  @override
  State<UIText> createState() => _UITextState();
}

class _UITextState extends State<UIText> {
  bool _expanded = false;

  TextStyle _resolveVariantStyle(BuildContext context, UIKitTheme uiTheme) {
    final baseInput = uiTheme.resolveInputTextStyle(context);
    final baseLabel = uiTheme.resolveLabelStyle(context);

    final TextStyle variantBase;
    switch (widget.variant) {
      case UITextVariant.display:
        variantBase = baseInput.copyWith(
          fontSize: (baseInput.fontSize ?? 14) + 10,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        );
      case UITextVariant.title:
        variantBase = baseLabel.copyWith(
          fontSize: (baseLabel.fontSize ?? 13) + 4,
          fontWeight: FontWeight.w700,
        );
      case UITextVariant.body:
        variantBase = baseInput;
      case UITextVariant.caption:
        variantBase = baseLabel.copyWith(
          fontSize: (baseLabel.fontSize ?? 12.5) - 0.5,
          fontWeight: FontWeight.w500,
        );
    }

    return widget.style == null ? variantBase : variantBase.merge(widget.style);
  }

  TextSpan _buildTextSpan(TextStyle effectiveStyle) {
    if (widget.highlights.isEmpty) {
      return TextSpan(text: widget.data, style: effectiveStyle);
    }

    final spans = <InlineSpan>[];
    var cursor = 0;

    while (cursor < widget.data.length) {
      int? earliestIndex;
      String? matchedKey;
      UITextHighlight? matchedHighlight;

      for (final entry in widget.highlights.entries) {
        final key = entry.key;
        if (key.isEmpty) continue;
        final idx = widget.data.indexOf(key, cursor);
        if (idx != -1 && (earliestIndex == null || idx < earliestIndex)) {
          earliestIndex = idx;
          matchedKey = key;
          matchedHighlight = entry.value;
        }
      }

      if (earliestIndex == null ||
          matchedKey == null ||
          matchedHighlight == null) {
        spans.add(
          TextSpan(text: widget.data.substring(cursor), style: effectiveStyle),
        );
        break;
      }

      if (earliestIndex > cursor) {
        spans.add(
          TextSpan(
            text: widget.data.substring(cursor, earliestIndex),
            style: effectiveStyle,
          ),
        );
      }

      spans.add(
        TextSpan(
          text: matchedKey,
          style: effectiveStyle.merge(matchedHighlight.style),
        ),
      );
      cursor = earliestIndex + matchedKey.length;
    }

    return TextSpan(children: spans, style: effectiveStyle);
  }

  Widget _renderTextBlock({
    required TextStyle effectiveStyle,
    required int? maxLines,
    required TextOverflow? overflow,
  }) {
    final hasTapHighlights = widget.highlights.values.any(
          (h) => h.onTap != null,
    );

    if (widget.highlights.isNotEmpty && !hasTapHighlights) {
      return RichText(
        text: _buildTextSpan(effectiveStyle),
        maxLines: maxLines,
        overflow: overflow ?? TextOverflow.clip,
        textAlign: widget.textAlign ?? TextAlign.start,
        softWrap: widget.softWrap ?? true,
      );
    }

    return Text(
      widget.data,
      style: effectiveStyle,
      maxLines: maxLines,
      overflow: overflow,
      textAlign: widget.textAlign,
      softWrap: widget.softWrap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final uiTheme = UIScope.of(context);
    final effectiveStyle = _resolveVariantStyle(context, uiTheme);
    final defaultOverflow =
        widget.overflow ??
            (widget.maxLines != null ? TextOverflow.ellipsis : null);

    if (!widget.expandable || widget.maxLines == null) {
      return _renderTextBlock(
        effectiveStyle: effectiveStyle,
        maxLines: widget.maxLines,
        overflow: defaultOverflow,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : 600.0;
        final painter = TextPainter(
          text: _buildTextSpan(effectiveStyle),
          maxLines: widget.maxLines,
          textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
          textScaler:
          MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling,
        )
          ..layout(maxWidth: maxWidth);

        final didExceed = painter.didExceedMaxLines;
        if (!didExceed && !_expanded) {
          return _renderTextBlock(
            effectiveStyle: effectiveStyle,
            maxLines: widget.maxLines,
            overflow: defaultOverflow,
          );
        }

        final toggleLabel = _expanded
            ? widget.showLessText
            : widget.showMoreText;
        final resolvedToggleStyle = TextStyle(
          fontFamily: uiTheme.fontFamily,
          fontSize: (effectiveStyle.fontSize ?? 13) * 0.95,
          fontWeight: FontWeight.w600,
          color: uiTheme.resolvePrimary(context),
        ).merge(widget.toggleStyle);

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _renderTextBlock(
              effectiveStyle: effectiveStyle,
              maxLines: _expanded ? null : widget.maxLines,
              overflow: _expanded ? TextOverflow.clip : TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Align(
              alignment: widget.toggleAlignment,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _expanded = !_expanded),
                child: Text(
                  toggleLabel,
                  style: resolvedToggleStyle,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
