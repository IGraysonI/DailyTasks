# Workflow — DailyTasks

## Feature Development Phases

### 1. Planning and Discussion

Before implementation, clarify the requirements:
- Identify the feature's bounded context
- Identify dependencies on other contexts
- Discuss changes to the domain model
- Propose one concrete solution with explicit boundaries of responsibility

**Outcome:** the solution is agreed upon or needs further work.

### 2. Architectural Design

If the feature requires significant architectural changes:
- Record the decision in `documentation/adr/{date}-{name}.md`
- Describe the problem, the solution options, the chosen option, and the consequences

If refactoring is planned as part of the implementation:
- Record it in `documentation/refactoring/{name}.md`
- Do not start implementation without approval

### 3. Implementation

**Layered separation of responsibilities:**

Create layers in this order:

1. **Model** — the feature's domain models (if needed)
2. **Data** — Repository, DataSource, DAO
3. **Control** — state management, business logic
4. **Widget** — UI components and pages

**Strict adherence to the layered chain:**
```
Widget → Control → Repository → DataSource → DAO → Drift
```

Layers are never skipped. Direct calls across layers are forbidden.

### 4. Testing

Cover with tests in order of priority:
1. **Control** — business logic (unit tests)
2. **Data** — Repository, DataSource (unit tests)
3. **Widget** — critical UI scenarios (widget tests)

A feature is complete only when its Control and DataSource are covered by tests. A bug fix starts with a test that reproduces the bug. A change in behaviour updates the affected tests in the same commit; a refactoring leaves existing tests passing without changes to their expectations. Repositories that only delegate to the DataSource are not tested.

Test doubles and layout follow `documentation/adr/2026-12-09-testing-strategy.md`.

### 5. Code Review

Review criteria:
- Compliance with the architecture (layering, DDD principles)
- Compliance with `conventions.md` (naming, structure, imports)
- Tests for critical logic
- New or changed behaviour is covered by tests
- Error handling (try-catch, null checks)
- Performance and memory leaks
- Documentation of non-trivial logic

### 6. Merging

After approval:
- Make sure CI passes (tests, analysis)
- Update `CHANGELOG.md` in the repository root
- Merge into the main branch

## Updating Documentation

### When the architecture changes

1. Update `documentation/vision.md` if the tech stack or strategy has changed
2. Add an ADR to `documentation/adr/`
3. Update `documentation/architecture/domain_structure.md` if the domain structure has changed

### When the workflow changes

Update `documentation/workflow.md` and `documentation/conventions.md`

### When adding new terms

Add them to `documentation/fmcg_terms.md`

## Branching

**Branch naming:**
- `feature/{feature-name}` — new features
- `fix/{issue-name}` — bugs
- `refactor/{refactor-name}` — refactoring
- `docs/{doc-name}` — documentation

**Examples:**
- `feature/daily-tasks-reset`
- `fix/notification-timing`
- `refactor/database-layer`
- `docs/api-documentation`

## Commits

**Commit message format:**

```
<type>: <subject>

<body>
```

**Types:**
- `feat` — new feature
- `fix` — bug fix
- `refactor` — refactoring without changing functionality
- `docs` — documentation changes
- `test` — adding/changing tests
- `style` — formatting changes (no logic changes)
- `chore` — build, dependency, or configuration changes

**Subject:**
- Written in English (for consistency with the code)
- Start with a verb in the imperative mood
- 50 characters maximum
- No trailing period

**Examples:**
```
feat: add daily task completion toggle
fix: resolve null pointer in task weight calculation
refactor: extract task filtering logic into separate method
docs: update workflow documentation
```

## Releases

**Semantic versioning:** `MAJOR.MINOR.PATCH`

- `MAJOR` — incompatible changes
- `MINOR` — new features (backward compatible)
- `PATCH` — bug fixes

**Release process:**
1. Update the version in `app/pubspec.yaml`: `MAJOR.MINOR.PATCH+BUILD`. The build number grows by one with every release, because Android refuses to install a lower one over a higher one. The internal packages keep their version.
2. In `CHANGELOG.md` move the entries of `[Unreleased]` into a section with the version and the date
3. Write the release notes for users, in Russian and English, in `documentation/releases/{version}.md`. They are written by hand: the changelog is for developers
4. Merge into main through a pull request, so CI checks the release
5. Create the git tag on main: `v1.2.3`
6. Build the files from the tag (`HOWTO.md`, "Prepare the release files")

## Localization

UI strings live in the ARB files of `packages/localization/lib/src/l10n` (ADR `2026-12-22-localization-gen-l10n`). When adding or changing a UI string:
1. Add the key with a `@key` description to `app_ru.arb`, the template; keys start with the feature (`dailyTasksTitle`, `rewardDialogGoalHint`)
2. Add the translation to every other ARB file in the same change
3. Run `flutter gen-l10n` in `packages/localization`; `untranslated.json` must stay `{}`
4. Commit the ARB files and the generated files; CI fails when they are out of date

The developer screen is not localized.

## Code Analysis

Before committing, run:
```bash
dart analyze
```

All errors and warnings must be fixed.

## Formatting

Use the built-in Dart formatter:
```bash
dart format .
```

It runs automatically before each commit (if a pre-commit hook is configured).
