class StepDataModel {
  final int steps;
  final int initialSteps;
  final String status;
  final bool isInitialized;
  final String? errorMessage;

  StepDataModel({
    this.steps = 0,
    this.initialSteps = 0,
    this.status = 'unknown',
    this.isInitialized = false,
    this.errorMessage,
  });

  // Create a new instance with updated values
  StepDataModel copyWith({
    int? steps,
    int? initialSteps,
    String? status,
    bool? isInitialized,
    String? errorMessage,
  }) {
    return StepDataModel(
      steps: steps ?? this.steps,
      initialSteps: initialSteps ?? this.initialSteps,
      status: status ?? this.status,
      isInitialized: isInitialized ?? this.isInitialized,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  // Reset to initial state
  StepDataModel reset() {
    return StepDataModel();
  }
}
