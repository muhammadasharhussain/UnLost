// lib/core/widgets/match_highlight.dart
import 'package:flutter/cupertino.dart';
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
    final matchedColor = p.pinkText;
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
    final matchedColor = p.pinkText;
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

/// Comprehensive Verification Answers Comparison widget.
/// Respects strict role visibility:
/// - Admin and Finder see: Question, Finder's secret answer, Claimant's answer, matched/missing word chips, per-question score, overall match band (Strong 75+, Partial 40-74, Weak <40) with score and "Low confidence" warning.
/// - Claimant sees: ONLY their submitted answers, verification questions, status & progress steps. (NEVER finder answers, score, or matched/missing chips).
class ClaimVerificationComparison extends StatelessWidget {
  final List<String> questions;
  final List<String> finderAnswers;
  final List<String> claimantAnswers;
  final String category;
  final bool isClaimant; // If true, strictly hide finder secret answers and match scoring

  const ClaimVerificationComparison({
    super.key,
    required this.questions,
    required this.finderAnswers,
    required this.claimantAnswers,
    required this.category,
    this.isClaimant = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    final isDark = context.isDarkMode;
    final p = context.palette;

    // ── CLAIMANT VIEW: ONLY sees own submitted answers ──────────────────
    if (isClaimant) {
      final total = claimantAnswers.length > questions.length
          ? claimantAnswers.length
          : questions.length;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < total; i++) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.navyRaised : AppColors.creamRow,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: p.hairline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    i < questions.length ? 'QUESTION ${i + 1}: ${questions[i]}' : 'QUESTION ${i + 1}',
                    style: t.eyebrow,
                  ),
                  const SizedBox(height: 8),
                  Text('Your Submitted Answer:', style: t.smallMuted),
                  const SizedBox(height: 4),
                  Text(
                    i < claimantAnswers.length && claimantAnswers[i].trim().isNotEmpty
                        ? claimantAnswers[i]
                        : 'No answer provided',
                    style: t.bodyStrong,
                  ),
                ],
              ),
            ),
          ],
        ],
      );
    }

    // ── ADMIN & FINDER VIEW: Full comparison with MatchScorer ───────────
    final matchResult = MatchScorer.score(
      finderAnswers: finderAnswers,
      claimantAnswers: claimantAnswers,
      category: category,
    );

    final scoreColor = matchResult.band == MatchBand.strong
        ? p.successInk
        : (matchResult.band == MatchBand.partial ? p.warningInk : p.errorInk);
    final scoreChipBg = matchResult.band == MatchBand.strong
        ? p.successChipBg
        : (matchResult.band == MatchBand.partial ? p.warningChipBg : p.errorChipBg);
    final scoreBadgeBg = matchResult.band == MatchBand.strong
        ? AppColors.success
        : (matchResult.band == MatchBand.partial ? AppColors.warning : AppColors.error);

    final totalQuestions = questions.isNotEmpty
        ? questions.length
        : (finderAnswers.length > claimantAnswers.length ? finderAnswers.length : claimantAnswers.length);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Overall match band summary
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: scoreChipBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: scoreColor, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(
                          matchResult.band == MatchBand.strong
                              ? CupertinoIcons.checkmark_seal_fill
                              : (matchResult.band == MatchBand.partial
                                  ? CupertinoIcons.exclamationmark_triangle_fill
                                  : CupertinoIcons.xmark_shield_fill),
                          size: 20,
                          color: scoreColor,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${matchResult.band.label.toUpperCase()} MATCH',
                            style: t.h3.copyWith(color: scoreColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: scoreBadgeBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${matchResult.score}%',
                      style: const TextStyle(
                        fontFamily: AppText.monoFamily,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: AppColors.creamSurface,
                      ),
                    ),
                  ),
                ],
              ),
              if (matchResult.isLowConfidence) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(CupertinoIcons.info_circle_fill, size: 14, color: p.warningInk),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Low confidence: Answers are brief or generic. Request more details if unsure.',
                        style: t.captionDim.copyWith(color: p.warningInk),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        const MatchLegend(),
        const SizedBox(height: 14),

        // Stacked questions
        for (int i = 0; i < totalQuestions; i++) ...[
          Builder(builder: (context) {
            final fAns = i < finderAnswers.length ? finderAnswers[i] : '';
            final cAns = i < claimantAnswers.length ? claimantAnswers[i] : '';
            final qResult = i < matchResult.perQuestion.length
                ? matchResult.perQuestion[i]
                : MatchScorer.scoreQuestion(finderAnswer: fAns, claimantAnswer: cAns, category: category);

            final qTitle = i < questions.length ? questions[i] : 'Verification Question ${i + 1}';

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.navyRaised : AppColors.creamRow,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: p.hairline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Q${i + 1}: $qTitle',
                          style: t.smallStrong,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: qResult.score >= 70
                              ? p.successChipBg
                              : (qResult.score >= 40
                                  ? p.warningChipBg
                                  : p.errorChipBg),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${qResult.score}%',
                          style: TextStyle(
                            fontFamily: AppText.monoFamily,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: qResult.score >= 70
                                ? p.successInk
                                : (qResult.score >= 40 ? p.warningInk : p.errorInk),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Stacked full-width block 1: Finder's secret answer
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.navyDeep : AppColors.creamSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: p.hairline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Finder's secret answer:", style: t.captionDim),
                        const SizedBox(height: 4),
                        HighlightedAnswer(
                          text: fAns,
                          matchedTokens: qResult.matchedTokens,
                          missingTokens: qResult.missingTokens,
                          isFinderSide: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Stacked full-width block 2: Claimant's answer
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.navyDeep : AppColors.creamSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: p.hairline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Claimant's answer:", style: t.captionDim),
                        const SizedBox(height: 4),
                        HighlightedAnswer(
                          text: cAns,
                          matchedTokens: qResult.matchedTokens,
                          missingTokens: qResult.missingTokens,
                          isFinderSide: false,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Matched & missing token chips Wrap
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final tok in qResult.matchedTokens)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: p.successChipBg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: p.successInk),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(CupertinoIcons.checkmark, size: 10, color: p.successInk),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  tok,
                                  style: t.captionDim.copyWith(color: p.successInk, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ),
                      for (final tok in qResult.missingTokens)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: p.pinkChipBg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: p.pinkText),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(CupertinoIcons.xmark, size: 10, color: p.pinkText),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  tok,
                                  style: t.captionDim.copyWith(color: p.pinkText, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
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
