import 'package:berseri/core/components/app_colors.dart';
import 'package:berseri/core/components/brand.dart';
import 'package:berseri/features/analysis/analysis_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/questionnaire_data.dart';
import 'summary_page.dart';
import 'widgets/option_tile.dart';
import 'widgets/progress_bar.dart';

class QuestionnairePage extends ConsumerStatefulWidget {
  const QuestionnairePage({super.key});

  @override
  ConsumerState<QuestionnairePage> createState() => _QuestionnairePageState();
}

class _QuestionnairePageState extends ConsumerState<QuestionnairePage> {
  int _index = 0;
  final List<int?> _answers = List.filled(questions.length, null);

  void _back() {
    if (_index == 0) {
      Navigator.of(context).maybePop();
    } else {
      setState(() => _index--);
    }
  }

  void _skip() {
    final draft = ref.read(analysisDraftProvider);
    if (draft == null || draft.skinType == null) return;
    context.go('/analysis-loading');
  }

  Future<void> _next() async {
    if (_index < questions.length - 1) {
      setState(() => _index++);
      return;
    }

    final retake = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => SummaryPage(answers: _answers),
      ),
    );

    if (!mounted) return;

    if (retake == true) {
      setState(() {
        _index = 0;
        _answers.fillRange(0, _answers.length, null);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final question = questions[_index];
    final canSkip = ref.watch(analysisDraftProvider)?.skinType != null;

    return Scaffold(
      backgroundColor: AppColors.sheetBackdrop,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                color: scheme.surface,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isSmallScreen = constraints.maxWidth < 420;
                    final horizontalPadding = isSmallScreen ? 24.0 : 44.0;
                    final titleSize = isSmallScreen ? 32.0 : 42.0;

                    return SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        isSmallScreen ? 32 : 64,
                        horizontalPadding,
                        24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Material(
                                color: scheme.surfaceContainerLowest,
                                shape: CircleBorder(
                                  side: BorderSide(
                                    color: scheme.outlineVariant,
                                  ),
                                ),
                                child: InkWell(
                                  onTap: _back,
                                  customBorder: const CircleBorder(),
                                  child: SizedBox(
                                    width: 50,
                                    height: 50,
                                    child: Icon(
                                      Icons.arrow_back,
                                      size: 22,
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: QuestionProgressBar(
                                  current: _index,
                                  total: questions.length,
                                ),
                              ),
                              if (canSkip) ...[
                                const SizedBox(width: 8),
                                TextButton(
                                  onPressed: _skip,
                                  style: TextButton.styleFrom(
                                    foregroundColor: BrandText.accent(context),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text('Skip'),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 30),
                          Text(
                            'Question ${_index + 1} of ${questions.length}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: BrandText.accent(context),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            question.title,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: titleSize,
                              fontWeight: FontWeight.w600,
                              height: 1.08,
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 26),
                          ...List.generate(question.options.length, (i) {
                            return OptionTile(
                              label: question.options[i].label,
                              selected: _answers[_index] == i,
                              onTap: () {
                                setState(() => _answers[_index] = i);
                              },
                            );
                          }),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed:
                                  _answers[_index] == null ? null : _next,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: scheme.surfaceContainerLowest,
                                foregroundColor: scheme.onSurface,
                                disabledBackgroundColor:
                                    scheme.surfaceContainerHighest,
                                disabledForegroundColor:
                                    scheme.onSurfaceVariant,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Text(
                                'Next',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
