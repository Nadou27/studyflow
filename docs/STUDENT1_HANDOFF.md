# Student 1 — implementation handoff

Status: source code prepared; local build, tests and acceptance checks pending. Student 1 must record actual results before claiming success.

- Home: live today tasks, due-date completion rate, study minutes, upcoming tasks, shortcut to Planner and Focus, add task.
- Planner: actual dates, week arrows and swipe, month/date picker, search, subject/status filters, all/day switch, add and complete tasks, details, long press and confirmed swipe delete.
- Task form: title, subject, date, type, priority, description; add/edit with UUID, preserve completion and await AppState save before popping. Caller does NOT save again. Quick subject creation uses existing AppState.addSubject and default color, so testing can start before Student 2's Grades UI is ready. Full subject management remains Student 2's responsibility.
- Details: latest task by ID, edit, completion, confirmation on delete, sharing through SharePlus.instance.share(ShareParams(...)).
- The main navigation file changes only to wire Home's callbacks; same tabs, same class names, same IndexedStack, no changes to Student 2 screens.
- No shared model, state, storage, theme, dependency or Student 2 screen was changed. The existing TaskCard remains available for other modules; PlannerTaskTile is local to Student 1 and reused by Home/Planner.
- The navigation widget test was updated because Home and Planner are no longer placeholders. The existing AppState tests remain untouched.
- Existing dependencies: provider, intl, uuid, share_plus. No new package required.
- The existing temporary default font remains. Logo uses a Material icon; local media asset and Android share verification are still required before final submission. Figma layout adapted to real content/empty states, not pixel-identical.

## Manual acceptance checks
1. Open Planner. Add a task. Create a subject with the quick Add subject dialog if no subjects exist yet. Set title, date (today), priority and type. Save.
2. Check task shows in Planner and Home; toggle completion and confirm Home progress updates.
3. Search/filter, navigate weeks, switch All tasks, open details, edit, cancel delete and confirm delete; test long press and swipe.
4. Test share on Android, and restart the app on the same device to check persistence. Browser share support depends on platform.
5. After Student 2 integration, create a subject in Grades and verify Planner and Focus can use it; finish a focus session and check Home study time; verify Insights sees task changes.

AI log: keep the original prompt and ZIP as raw AI output. Record actual team edits, tests, and results in AI_INTEGRATION_LOG.md; do not report unexecuted tests.
