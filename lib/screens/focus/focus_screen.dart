import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../models/study_session.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';

enum FocusMode { focus, breakTime }

class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  Timer? _timer;

  int _focusMinutes = 25;
  int _breakMinutes = 5;
  int _remainingSeconds = 25 * 60;

  String? _selectedSubjectId;

  FocusMode _mode = FocusMode.focus;

  bool _isRunning = false;
  bool _completionHandled = false;

  DateTime? _targetTime;

  int get _totalSeconds {
    return (_mode == FocusMode.focus ? _focusMinutes : _breakMinutes) * 60;
  }

  String get _formattedTime {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');

    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');

    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // START TIMER
  void _startTimer() {
    if (_mode == FocusMode.focus && _selectedSubjectId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a subject first.')),
      );
      return;
    }

    setState(() {
      _isRunning = true;
      _completionHandled = false;

      _targetTime = DateTime.now().add(Duration(seconds: _remainingSeconds));
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTimer());
  }

  // UPDATE TIMER
  void _updateTimer() {
    if (_targetTime == null) return;

    final seconds = _targetTime!.difference(DateTime.now()).inSeconds;

    if (seconds <= 0) {
      _finishTimer();
      return;
    }

    setState(() {
      _remainingSeconds = seconds;
    });
  }

  // PAUSE TIMER
  void _pauseTimer() {
    _timer?.cancel();
    _timer = null;

    setState(() {
      _isRunning = false;

      _remainingSeconds = _targetTime!
          .difference(DateTime.now())
          .inSeconds
          .clamp(0, _totalSeconds)
          .toInt();

      _targetTime = null;
    });
  }

  // RESET TIMER
  void _resetTimer() {
    _timer?.cancel();
    _timer = null;

    setState(() {
      _isRunning = false;
      _completionHandled = false;
      _targetTime = null;
      _remainingSeconds = _totalSeconds;
    });
  }

  // COMPLETE TIMER AND SAVE SESSION
  Future<void> _finishTimer() async {
    if (_completionHandled) return;

    _completionHandled = true;

    _timer?.cancel();
    _timer = null;

    setState(() {
      _isRunning = false;
      _remainingSeconds = 0;
      _targetTime = null;
    });

    if (_mode == FocusMode.focus && _selectedSubjectId != null) {
      try {
        await context.read<AppState>().addStudySession(
          StudySession(
            id: const Uuid().v4(),
            subjectId: _selectedSubjectId!,
            completedAt: DateTime.now(),
            durationMinutes: _focusMinutes,
          ),
        );

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Focus session completed and saved!')),
        );
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not save session: $e')));
      }
    } else {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Break completed!')));
    }
  }

  // CHANGE FOCUS / BREAK MODE
  void _changeMode(FocusMode mode) {
    if (_isRunning) return;

    setState(() {
      _mode = mode;
      _remainingSeconds = _totalSeconds;
      _completionHandled = false;
    });
  }

  // CHANGE TIMER DURATION
  void _changeDuration(double value) {
    if (_isRunning) return;

    setState(() {
      if (_mode == FocusMode.focus) {
        _focusMinutes = value.round();
      } else {
        _breakMinutes = value.round();
      }

      _remainingSeconds = _totalSeconds;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final subjects = appState.subjects;

    // Check whether the selected subject still exists.
    if (_selectedSubjectId != null &&
        !subjects.any((s) => s.id == _selectedSubjectId)) {
      _selectedSubjectId = null;
    }

    final progress = _totalSeconds == 0
        ? 0.0
        : 1 - (_remainingSeconds / _totalSeconds);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Stay focused, achieve more.',
            style: TextStyle(color: AppColors.muted, fontSize: 15),
          ),

          const SizedBox(height: 24),

          // TIMER CARD
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                // FOCUS / BREAK BUTTONS
                SegmentedButton<FocusMode>(
                  segments: const [
                    ButtonSegment(
                      value: FocusMode.focus,
                      label: Text('Focus'),
                      icon: Icon(Icons.psychology),
                    ),
                    ButtonSegment(
                      value: FocusMode.breakTime,
                      label: Text('Break'),
                      icon: Icon(Icons.coffee),
                    ),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (selection) {
                    _changeMode(selection.first);
                  },
                ),

                const SizedBox(height: 32),

                // CIRCULAR TIMER
                SizedBox(
                  width: 220,
                  height: 220,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.expand(
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 12,
                          backgroundColor: AppColors.accent,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                        ),
                      ),

                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _formattedTime,
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: AppColors.text,
                            ),
                          ),
                          Text(
                            _mode == FocusMode.focus
                                ? 'Focus time'
                                : 'Break time',
                            style: const TextStyle(color: AppColors.muted),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // START / PAUSE / RESUME / RESET
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isRunning
                            ? _pauseTimer
                            : _remainingSeconds == 0
                            ? null
                            : _startTimer,
                        icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow),
                        label: Text(
                          _isRunning
                              ? 'Pause'
                              : _remainingSeconds < _totalSeconds
                              ? 'Resume'
                              : 'Start',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    IconButton.filledTonal(
                      onPressed: _resetTimer,
                      icon: const Icon(Icons.refresh),
                      tooltip: 'Reset',
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // SUBJECT SELECTION
          const Text(
            'Study subject',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          if (subjects.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No subjects available. Add a subject '
                  'before starting a focus session.',
                ),
              ),
            )
          else
            DropdownButtonFormField<String>(
              initialValue: _selectedSubjectId,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Select a subject',
                prefixIcon: Icon(Icons.book_outlined),
              ),
              items: subjects.map((subject) {
                return DropdownMenuItem<String>(
                  value: subject.id,
                  child: Text(subject.name),
                );
              }).toList(),
              onChanged: _isRunning
                  ? null
                  : (value) {
                      setState(() {
                        _selectedSubjectId = value;
                      });
                    },
            ),

          const SizedBox(height: 24),

          // DURATION CUSTOMIZATION
          Text(
            '${_mode == FocusMode.focus ? "Focus" : "Break"} duration',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          Slider(
            value: (_mode == FocusMode.focus ? _focusMinutes : _breakMinutes)
                .toDouble(),
            min: 5,
            max: 60,
            divisions: 11,
            activeColor: AppColors.primary,
            label:
                '${_mode == FocusMode.focus ? _focusMinutes : _breakMinutes} min',
            onChanged: _isRunning ? null : _changeDuration,
          ),

          Center(
            child: Text(
              '${_mode == FocusMode.focus ? _focusMinutes : _breakMinutes} minutes',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
