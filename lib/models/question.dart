class Question {
  final String id;
  final String category; // 'NEET PG', 'INICET', 'FMGE', 'UPSC CMS'
  final String subject; // e.g., 'Pathology', 'OBG', 'Pediatrics', 'PSM'
  final String vignette;
  final List<String> options;
  final int correctOptionIndex;
  final String explanation;
  final List<String> highYieldFacts;
  bool isBookmarked;
  bool isMarkedForReview;

  Question({
    required this.id,
    required this.category,
    required this.subject,
    required this.vignette,
    required this.options,
    required this.correctOptionIndex,
    required this.explanation,
    required this.highYieldFacts,
    this.isBookmarked = false,
    this.isMarkedForReview = false,
  });

  Question copyWith({
    String? id,
    String? category,
    String? subject,
    String? vignette,
    List<String>? options,
    int? correctOptionIndex,
    String? explanation,
    List<String>? highYieldFacts,
    bool? isBookmarked,
    bool? isMarkedForReview,
  }) {
    return Question(
      id: id ?? this.id,
      category: category ?? this.category,
      subject: subject ?? this.subject,
      vignette: vignette ?? this.vignette,
      options: options ?? this.options,
      correctOptionIndex: correctOptionIndex ?? this.correctOptionIndex,
      explanation: explanation ?? this.explanation,
      highYieldFacts: highYieldFacts ?? this.highYieldFacts,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isMarkedForReview:isMarkedForReview ?? this.isMarkedForReview,
      
    );
  }
}
