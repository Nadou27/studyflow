# StudyFlow — Shared AI Development Instructions

## Project Overview

StudyFlow is a Flutter/Dart mobile application designed to help students organize academic tasks, manage study sessions, track grades and analyze academic progress.

- GitHub: https://github.com/Nadou27/studyflow
- Figma V2: https://www.figma.com/design/DJUJI6mULuRCryH1On9MDz
- Application language: English
- Data storage: Local
- Backend: None
- Authentication: None

## Team Responsibilities

### Student 1 — Nadia (Nadou27)

- Home Dashboard
- Planner
- Add / Edit Task
- Task Details
- Native task sharing

Development branch: feature/planner

### Student 2 — Saif (saif-boulila)

- Focus / Pomodoro
- Grades
- Add / Edit Grade
- Add Subject
- Insights

Development branch: feature/productivity

## Shared Technical Architecture

Both students must use the same:

- Subject, Task, Grade and StudySession data models.
- AppState using ChangeNotifier.
- Local storage service.
- Navigation system.
- Dependencies.
- Shared theme and reusable widgets.

The exact technical contracts will be documented before individual development begins.

## Design System

Follow the approved StudyFlow Figma V2.

- Style: Soft Productivity
- Font: Inter
- Primary: #6554BD
- Secondary: #A99BE8
- Accent: #EAE5FF
- Background: #F7F7FC
- Surface: #FFFFFF
- Main text: #202033
- Card radius: 16
- Button radius: 12
- Page padding: 20
- Button height: 52
- Input minimum height: 56

Main navigation order: Home, Planner, Focus, Grades, Insights.

## AI Assistant Rules

1. Read AGENTS.md and the existing project files before generating code.
2. Respect the assigned student responsibilities.
3. Do not create a separate application or architecture.
4. Do not modify shared models, dependencies, navigation or state management without team approval.
5. Reuse existing widgets and services.
6. Avoid hardcoded application data.
7. Explain generated code and architectural decisions.
8. Preserve compatibility with the other student's modules.
9. Validate code with flutter analyze and flutter test.
10. Never invent test results or claim unverified functionality.

## GitHub Workflow

- main contains the shared stable version.
- Individual development takes place in feature branches.
- Pull requests must be reviewed before merging.
- Each student commits using their own Git identity.
- Do not commit credentials, API keys or personal information.
- Review changes before committing generated files.

## AI Integration Report

Document concrete AI usage, including:

- Original prompt.
- Raw AI-generated output.
- Team modifications.
- Technical justification.
- Actual validation and test results.

## Current Project Status

- Application concept validated.
- Functional scope validated.
- Figma V2 available.
- Public GitHub repository created.
- Both students have access to the repository.
- Initial Flutter project pushed and cloned.
- Shared technical foundation not yet implemented.
- Individual development not yet started.

Do not begin individual module development until the shared foundation is implemented and validated.