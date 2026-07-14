enum QuestionType { multipleChoice, checkboxes, shortText, paragraph }

QuestionType questionTypeFrom(String? raw) {
  switch (raw) {
    case 'MULTIPLE_CHOICE':
      return QuestionType.multipleChoice;
    case 'CHECKBOXES':
      return QuestionType.checkboxes;
    case 'SHORT_TEXT':
      return QuestionType.shortText;
    case 'PARAGRAPH':
      return QuestionType.paragraph;
    default:
      return QuestionType.shortText;
  }
}

/// Resumo de um formulário atribuído ao paciente (`GET /forms/user/my`).
class FormSummary {
  const FormSummary({
    required this.id,
    required this.title,
    this.description,
    this.responseId,
    this.estimatedMinutes,
  });

  final String id;
  final String title;
  final String? description;
  final String? responseId; // se já respondido
  final int? estimatedMinutes;

  bool get answered => responseId != null;

  factory FormSummary.fromJson(Map<String, dynamic> json) {
    final form = (json['form'] as Map?)?.cast<String, dynamic>() ?? json;
    return FormSummary(
      id: (form['id'] ?? form['idForm'] ?? json['formId'] ?? '').toString(),
      title: (form['title'] ?? form['name'] ?? 'Formulário').toString(),
      description: form['description'] as String?,
      responseId: (json['responseId'] ?? json['response']?['id'])?.toString(),
      estimatedMinutes: (form['estimatedMinutes'] as num?)?.toInt(),
    );
  }
}

/// Uma pergunta do formulário.
class FormQuestion {
  const FormQuestion({
    required this.id,
    required this.label,
    required this.type,
    this.section,
    this.required = false,
    this.options = const [],
    this.min = 0,
    this.max = 10,
  });

  final String id;
  final String label;
  final QuestionType type;
  final String? section; // rótulo em caixa alta (ex.: "LOCALIZAÇÃO")
  final bool required;
  final List<String> options;
  final int min;
  final int max;

  bool get isScale =>
      type == QuestionType.multipleChoice &&
      options.length >= 5 &&
      options.every((o) => int.tryParse(o) != null);

  factory FormQuestion.fromJson(Map<String, dynamic> json) {
    final rawOptions = (json['options'] as List?) ?? const [];
    return FormQuestion(
      id: (json['id'] ?? json['idQuestion'] ?? '').toString(),
      label:
          (json['text'] ?? json['label'] ?? json['title'] ?? json['question'] ?? '')
              .toString(),
      type: questionTypeFrom(json['type'] as String?),
      section: (json['section'] ?? json['category'] ?? json['group']) as String?,
      required: json['required'] == true || json['isRequired'] == true,
      options: rawOptions
          .map((o) => o is Map
              ? (o['text'] ?? o['label'] ?? o['value'] ?? '').toString()
              : o.toString())
          .where((s) => s.isNotEmpty)
          .toList(),
      min: (json['min'] as num?)?.toInt() ?? 0,
      max: (json['max'] as num?)?.toInt() ?? 10,
    );
  }
}

/// Estrutura completa (`GET /forms/:id`).
class PainForm {
  const PainForm({
    required this.id,
    required this.title,
    this.description,
    this.questions = const [],
  });

  final String id;
  final String title;
  final String? description;
  final List<FormQuestion> questions;

  factory PainForm.fromJson(Map<String, dynamic> json) {
    final rawQuestions =
        (json['questions'] as List?) ?? (json['fields'] as List?) ?? const [];
    return PainForm(
      id: (json['id'] ?? json['idForm'] ?? '').toString(),
      title: (json['title'] ?? json['name'] ?? 'Formulário').toString(),
      description: json['description'] as String?,
      questions: rawQuestions
          .map((q) => FormQuestion.fromJson((q as Map).cast<String, dynamic>()))
          .toList(),
    );
  }
}
