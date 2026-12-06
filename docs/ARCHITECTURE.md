# StudyFlow — Shared foundation v1

Status: starter code prepared, local validation pending. Do not treat placeholder screens as finished features.

Figma V2: https://www.figma.com/design/DJUJI6mULuRCryH1On9MDz
Repository: https://github.com/Nadou27/studyflow

Student 1: Home, Planner, Task Details, Add/Edit Task, native sharing (`feature/planner`).
Student 2: Focus, Grades, Add/Edit Grade, Add Subject, Insights (`feature/productivity`).
Both: `models`, `state`, `services`, `theme`, `navigation`, common widgets, dependencies. Agree before editing shared files. Read root `AGENTS.md` first.

## Data contract
- `Subject(id, name, colorValue)`; `colorValue` ARGB int, defaults to violet.
- `Task(id, subjectId, title, dueDate, description, priority, type, isCompleted)`; `TaskPriority` low/medium/high; `TaskType` assignment/exam/revision/project/other. Optional fields have defaults. Use `copyWith` for editing; preserve ID and completion.
- `Grade(id, subjectId, score, coefficient, title)`; title optional, scores 0–20; finite positive coefficient. Multiple grades per subject allowed.
- `StudySession(id, subjectId, completedAt, durationMinutes)`; completed focus sessions only, positive whole minutes; stable ID per session, deduplicated.
- Use UUID v4 for new records (`const Uuid().v4()` after importing uuid). No demo records in production. Dates use local calendar days, timestamps ISO 8601 in JSON. No subject deletion in v1.

## State and storage
Use `context.watch<AppState>()` in build and `context.read<AppState>()` in callbacks. State owns read-only lists `subjects`, `tasks`, `grades`, `studySessions`. Mutations are async: `addSubject`, `saveTask`, `deleteTask`, `setTaskCompleted`, `saveGrade`, `deleteGrade`, `addStudySession`. Await writes and catch exceptions; show a SnackBar or form error and do not dismiss a failed save. Writes run in sequence and publish after storage returns; SharedPreferencesAsync is a simple local preference store, not a guaranteed durable database. `load()` runs at startup; do not call it while writes are pending. No device-to-device user data synchronization.

Derived values: `tasksForDate(date)`, `todayTasks`, `upcomingTasks()`, `dailyCompletionPercentage`, `completedTaskCount`, `pendingTaskCount`, `completionPercentage`, `todayStudyMinutes`, `studyMinutesForDate(date)`, `weeklyStudyMinutes()`, `weeklyMinutesBySubject()`, `weightedAverage`, `subjectAverage(id)`. Upcoming = incomplete due strictly after today; overdue remains pending. Week = Monday to next Monday, local time. All task completion statistics use due dates, not completion timestamps. Weighted average is per recorded grade, not a mean of subject means. Null average when no grades. Percentages 0–100, not 0–1. Insights task and grade summaries are all time; the week selector may filter study time (all-time totals from studySessions). Avoid duplicate calculation logic.

## Navigation
`MainNavigation` has one Scaffold and IndexedStack (keeps focus tab alive), common bottom bar. Main screen files expose HomeScreen, PlannerScreen, FocusScreen, GradesScreen, InsightsScreen. Replace placeholders in assigned files; build bodies, not nested bottom bars. Coordinate changes to shared app bar or quick actions: module-owned FAB can be positioned in its body using Stack or nested Scaffold without bottom navigation. Use Navigator.push with MaterialPageRoute and typed objects for secondary screens, Navigator.pop for form results. `TaskDetailsScreen(Task task)` reads latest by ID; `TaskFormScreen({Task? task})` returns Task; `SubjectFormScreen` returns Subject; `GradeFormScreen` takes Subject and optional Grade, returns Grade. Caller awaits state save. Use an optional callback on Home for tab shortcuts if agreed and coordinated in MainNavigation. Focus keeps transient timer state in its screen, using target end time to avoid drift. Break mode, if implemented, must not record study minutes. Pause/resume/reset and deduplication are individual-module tasks.

## Visual contract
Soft Productivity: AppColors, AppSpacing, AppTheme; Inter via google_fonts (runtime fetching may need network; bundle licensed Inter font later for offline release). Reuse PrimaryButton, TaskCard, PriorityBadge, EmptyState and BottomNavBar. Figma frames 390×844 are visual references, not fixed app size. Build responsive scrolling, accessibility and clear form validation. Local media assets (Image.asset) still need to be added and declared in pubspec.yaml. Do not copy a different design system.

## Validation
Run `flutter pub get`, `dart format lib test`, `flutter analyze`, `flutter test`, `flutter run` on the chosen Android device. Existing Flutter SDK may report informational material import deprecations; inspect with both students before any migration. Keep `pubspec.lock` in Git. No generated test results are claimed. Verify actual local persistence on device and all Figma flows when modules are implemented. Unit tests use in-memory storage, not the real platform plugin.
