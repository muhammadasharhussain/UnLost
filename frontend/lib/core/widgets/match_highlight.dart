// lib/core/widgets/match_highlight.dart
import 'package:flutter/material.dart';
import '../matching/match_scorer.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

enum _WordState { plain, matched, missing }

bool _fuzzyIn(String token, Iterable<String> pool) {
  final isNum = MatchScorer.isNumeric(token);
  for (final m in pool) {
    if (m == token) return true;
    if (isNum || MatchScorer.isNumeric(m)) continue;
    final maxDist = m.length >= 8 ? 2 : 1;
    if (MatchScorer.levenshtein(m, token) <= maxDist) return true;
    if (m.length >= 5 &&
        token.length >= 5 &&
        (m.contains(token) || token.contains(m))) {
      return true;
    }
  }
  return false;
}

class HighlightedAnswer extends StatelessWidget {
  final String text;
  final List<String> matchedTokens;
  final List<String> missingTokens;
  final bool isFinderSide;
  final double fontSize;

  const HighlightedAnswer({
    super.key,
    required this.text,
    required this.matchedTokens,
    required this.missingTokens,
    required this.isFinderSide,
    this.fontSize = 13.0,
  });

  _WordState _stateFor(String chunk) {
    final tokens = MatchScorer.tokenizeAndNormalize(chunk);
    if (tokens.isEmpty) return _WordState.plain;

    if (isFinderSide) {
      if (tokens.any(matchedTokens.contains)) return _WordState.matched;
      if (tokens.any(missingTokens.contains)) return _WordState.missing;
      return _WordState.plain;
    }
    if (tokens.any((t) => _fuzzyIn(t, matchedTokens))) return _WordState.matched;
    return _WordState.plain;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final matchedColor = p.isDark ? AppColors.hotPink : AppColors.pinkInk;
    final missingColor = p.isDark ? AppColors.cream : AppColors.navy;

    if (text.trim().isEmpty) {
      return Text(
        'No answer',
        style: t.smallMuted,
      );
    }

    final base = t.small;
    final spans = <InlineSpan>[];
    final re = RegExp(r'[A-Za-z0-9]+|[^A-Za-z0-9]+');

    for (final m in re.allMatches(text)) {
      final chunk = m.group(0)!;
      if (!RegExp(r'[A-Za-z0-9]').hasMatch(chunk)) {
        spans.add(TextSpan(text: chunk, style: base));
        continue;
      }
      switch (_stateFor(chunk)) {
        case _WordState.matched:
          spans.add(TextSpan(
            text: chunk,
            style: t.smallStrong.copyWith(
              color: matchedColor,
              decoration: TextDecoration.underline,
              decorationColor: matchedColor,
            ),
          ));
          break;
        case _WordState.missing:
          spans.add(TextSpan(
            text: chunk,
            style: t.smallStrong.copyWith(
              color: missingColor,
              decoration: TextDecoration.underline,
              decorationStyle: TextDecorationStyle.dashed,
              decorationColor: missingColor,
            ),
          ));
          break;
        case _WordState.plain:
          spans.add(TextSpan(text: chunk, style: base));
          break;
      }
    }

    return Text.rich(TextSpan(children: spans));
  }
}

class MatchLegend extends StatelessWidget {
  const MatchLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final matchedColor = p.isDark ? AppColors.hotPink : AppColors.pinkInk;
    final missingColor = p.isDark ? AppColors.cream : AppColors.navy;

    Widget chip(String label, Color color) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 14, height: 3, color: color),
            const SizedBox(width: 8),
            Text(
              label,
              style: t.eyebrow.copyWith(color: color),
            ),
          ],
        );

    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [
        chip('MATCHED', matchedColor),
        chip('MISSING', missingColor),
      ],
    );
  }
}

class MatchComparisonBlock extends StatelessWidget {
  final List<String> finderAnswers;
  final List<String> claimantAnswers;
  final String category;
  final String finderLabel;
  final String claimantLabel;

  const MatchComparisonBlock({
    super.key,
    required this.finderAnswers,
    required this.claimantAnswers,
    required this.category,
    this.finderLabel = 'Stored finder answer',
    this.claimantLabel = 'Claimant answer',
  });

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    final count = claimantAnswers.length > finderAnswers.length
        ? claimantAnswers.length
        : finderAnswers.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const MatchLegend(),
        const SizedBox(height: 16),
        for (var i = 0; i < count; i++) ...[
          Builder(builder: (context) {
            final fAns = i < finderAnswers.length ? finderAnswers[i] : '';
            final cAns = i < claimantAnswers.length ? claimantAnswers[i] : '';
            final q = MatchScorer.scoreQuestion(
              finderAnswer: fAns,
              claimantAnswer: cAns,
              category: category,
            );
            return Padding(
              padding: EdgeInsets.only(bottom: i == count - 1 ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('QUESTION ${i + 1}', style: t.eyebrow),
                  const SizedBox(height: 8),
                  Text(finderLabel, style: t.smallMuted),
                  const SizedBox(height: 8),
                  HighlightedAnswer(
                    text: fAns,
                    matchedTokens: q.matchedTokens,
                    missingTokens: q.missingTokens,
                    isFinderSide: true,
                  ),
                  const SizedBox(height: 8),
                  Text(claimantLabel, style: t.smallMuted),
                  const SizedBox(height: 8),
                  HighlightedAnswer(
                    text: cAns,
                    matchedTokens: q.matchedTokens,
                    missingTokens: q.missingTokens,
                    isFinderSide: false,
                  ),
                ],
              ),
            );
          }),
        ],
      ],
    );
  }
}
