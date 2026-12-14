// Copyright 2025 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

<<<<<<< pt
||||||| base_en
import '../../../analytics.dart';
=======
import '../../../analytics.dart';
import '../../../material_symbols.dart';
>>>>>>> new_en
import '../button.dart';

/// Provides the user options to provide feedback on the specified page.
@client
final class FeedbackComponent extends StatefulComponent {
  const FeedbackComponent({required this.issueUrl});

  final String issueUrl;

  @override
  State<FeedbackComponent> createState() => _FeedbackComponentState();
}

final class _FeedbackComponentState extends State<FeedbackComponent> {
  _FeedbackState feedback = _FeedbackState.none;

  void _provideFeedback({required bool helpful}) {
    if (!kIsWeb) return;

    setState(
      () => feedback = helpful
          ? _FeedbackState.helpful
          : _FeedbackState.unhelpful,
    );
  }

  @override
  Component build(BuildContext context) {
    return div(id: 'page-feedback', [
      div(classes: 'feedback', [
        div([.text(feedback.introduction)]),
        ...switch (feedback) {
          _FeedbackState.none => [
            div(classes: 'feedback-buttons', [
              Button(
<<<<<<< pt
                icon: 'thumb_up',
                title: 'Sim, esta página foi útil.',
||||||| base_en
                icon: 'thumb_up',
                title: 'Yes, this page was helpful.',
=======
                icon: MaterialSymbols.thumb_up,
                title: 'Yes, this page was helpful.',
>>>>>>> new_en
                onClick: () => _provideFeedback(helpful: true),
              ),
              Button(
<<<<<<< pt
                icon: 'thumb_down',
                title: 'Não, esta página não foi útil ou teve um problema',
||||||| base_en
                icon: 'thumb_down',
                title: 'No, this page was not helpful or had an issue',
=======
                icon: MaterialSymbols.thumb_down,
                title: 'No, this page was not helpful or had an issue',
>>>>>>> new_en
                onClick: () => _provideFeedback(helpful: false),
              ),
            ]),
          ],
          _FeedbackState.helpful => [
            Button(
<<<<<<< pt
              content: 'Forneça detalhes',
              icon: 'feedback',
              title: 'Forneça feedback detalhado.',
||||||| base_en
              content: 'Provide details',
              icon: 'feedback',
              title: 'Provide detailed feedback.',
=======
              content: 'Provide details',
              icon: MaterialSymbols.feedback,
              title: 'Provide detailed feedback.',
>>>>>>> new_en
              href: component.issueUrl,
              attributes: const {'target': '_blank', 'rel': 'noopener'},
            ),
          ],
          _FeedbackState.unhelpful => [
            Button(
<<<<<<< pt
              content: 'Forneça detalhes',
              icon: 'bug_report',
              title: 'Forneça feedback ou reporte um problema.',
||||||| base_en
              content: 'Provide details',
              icon: 'bug_report',
              title: 'Provide feedback or report an issue.',
=======
              content: 'Provide details',
              icon: MaterialSymbols.bug_report,
              title: 'Provide feedback or report an issue.',
>>>>>>> new_en
              href: component.issueUrl,
              attributes: const {'target': '_blank', 'rel': 'noopener'},
            ),
          ],
        },
      ]),
    ]);
  }
}

enum _FeedbackState {
  none('O conteúdo desta página foi útil?'),
  helpful('Obrigado pelo seu feedback!'),
  unhelpful(
    'Obrigado pelo seu feedback! '
    'Por favor, nos informe o que podemos fazer para melhorar.',
  );

  const _FeedbackState(this.introduction);

  final String introduction;
}
