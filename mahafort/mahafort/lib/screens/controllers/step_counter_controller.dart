import 'package:flutter/material.dart';
import 'dart:async';
import 'package:mahafort/screens/models/stepdata_model.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';


class StepCounterController extends ChangeNotifier {
  StepDataModel _model = StepDataModel();

  Stream<StepCount>? _stepCountStream;
  Stream<PedestrianStatus>? _pedestrianStatusStream;
  StreamSubscription<StepCount>? _stepSubscription;
  StreamSubscription<PedestrianStatus>? _statusSubscription;

  StepDataModel get model => _model;

  Future<void> initialize() async {
    final permissionStatus = await _requestPermission();
    if (permissionStatus) {
      _initPedometer();
    } else {
      _updateModel(errorMessage: 'Permission denied');
    }
  }

  Future<bool> _requestPermission() async {
    final status = await Permission.activityRecognition.request();
    return status.isGranted;
  }

  void _initPedometer() {
    _pedestrianStatusStream = Pedometer.pedestrianStatusStream;
    _stepCountStream = Pedometer.stepCountStream;

    _stepSubscription = _stepCountStream?.listen(
      _onStepCount,
      onError: _onStepCountError,
    );

    _statusSubscription = _pedestrianStatusStream?.listen(
      _onPedestrianStatusChanged,
      onError: _onPedestrianStatusError,
    );
  }

  void _onStepCount(StepCount event) {
    if (!_model.isInitialized) {
      _updateModel(
        initialSteps: event.steps,
        steps: event.steps,
        isInitialized: true,
      );
    } else {
      _updateModel(steps: event.steps);
    }
  }

  void _onPedestrianStatusChanged(PedestrianStatus event) {
    _updateModel(status: event.status);
  }

  void _onStepCountError(dynamic error) {
    _updateModel(
      steps: 0,
      errorMessage: 'Step count error: $error',
    );
  }

  void _onPedestrianStatusError(dynamic error) {
    _updateModel(status: 'unavailable');
  }

  void resetSteps() {
    _model = _model.reset();
    notifyListeners();
  }

  void _updateModel({
    int? steps,
    int? initialSteps,
    String? status,
    bool? isInitialized,
    String? errorMessage,
  }) {
    _model = _model.copyWith(
      steps: steps,
      initialSteps: initialSteps,
      status: status,
      isInitialized: isInitialized,
      errorMessage: errorMessage,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _stepSubscription?.cancel();
    _statusSubscription?.cancel();
    super.dispose();
  }
}
