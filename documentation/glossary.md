# Domain Terminology — DailyTasks

## Core Terms

### Task

A unit of work the user wants to complete. A task has:
- **Title** — the task name
- **Description** — a description (optional)
- **Weight** — the task's "cost" in arbitrary units
- **Status** — completed or not
- **Cycle** — daily or weekly

**Synonyms:** Item, Activity, Chore, Assignment

**Examples:**
- "Do morning exercises" (Daily Task, weight: 1)
- "Read 20 pages of a book" (Daily Task, weight: 2)
- "Finish project X" (Weekly Task, weight: 5)

---

### Weight

A numeric value indicating the "difficulty" or "effort" required to complete a task. Completed weight counts toward the goals of the rewards.

**Unit:** arbitrary units (points)

**Range:** a whole number from 1 to 5

**Purpose:** harder or more important tasks bring the user closer to a reward

**Weight examples:**
- Simple task: 1
- Medium task: 3
- Hard task: 5

---

### Daily Task

A task that repeats every day or can be completed within a single day.

**Cycle:** day (24 hours)

**Reset:** at 00:00 (midnight) — a completion of the day before no longer counts

**Examples:**
- Morning workout
- Write the daily report
- Drink 2 liters of water

---

### Weekly Task

A task that is done or can be done within a single week.

**Cycle:** week (7 days)

**Reset:** on Monday at 00:00 — a completion of the week before no longer counts

**Examples:**
- Finish the weekly report
- Go to the gym
- Clean the apartment

---

### Cycle / Period

The time interval in which a task is active.

**Types:**
- **Daily Cycle** — 24 hours (a day)
- **Weekly Cycle** — 7 days (a week)

**Cycle properties:**
- Cycle start (when tasks are reset)
- Duration (number of hours/days)
- Recurrence type (how often the cycle repeats)

---

### Total Weight

The total weight of all tasks in the current cycle, completed or not. A reward whose goal is above it is unreachable.

---

### Completed Weight / Done Weight

The total weight of all tasks completed in the current cycle.

**Calculation:**
```
CompletedWeight = Σ(weight of completed tasks in current cycle)
```

**Usage:** for tracking progress

---

### Reward

An incentive or result for completing tasks. In the current version, this is progress tracking.

**Reward types:**
- **Progress** — a visual representation of the completed weight
- **Achievement** — badges for achievements (planned)
- **Currency** — in-app currency (planned)

**Examples:**
- "45 of 50 points completed today"
- A progress bar filled to 90%

---

### Completion Status

A task's completion status — whether it is finished or not.

**Values:**
- **Completed / Done** — the task is completed
- **Incomplete / Pending** — the task is not completed

**Fields:**
- `completedOn` — stored for daily and weekly tasks: the day, or the Monday of the week, of the last completion
- `isCompleted` — whether the task is completed in the current cycle; follows from `completedOn`. Custom tasks have no cycle and store it directly

---

### Progress / Progression

A visual display of task completion progress for the current cycle.

**Metrics:**
- Completion percentage: `(CompletedWeight / TotalWeight) * 100`
- Absolute values: `CompletedWeight / TotalWeight`
- Examples: "45/50", "90%", a progress bar

---

### Reset

The return of all tasks of a cycle to the "not completed" status.

**Types:**
- **Daily Reset** — at midnight (automatic)
- **Weekly Reset** — at the start of the week (automatic)
- **Manual Reset** — "Reset all", initiated by the user

**Behavior:**
- The automatic reset changes no data: a completion counts only in its own cycle
- The manual reset removes the completion of every task of the cycle
- Only the last completion of a task is stored; there is no history
- The completed weight starts again at zero

---

### Settings / Preferences

User settings of the application.

**Categories:**
- **General** — language, theme
- **Notifications** — enable/disable notifications, reminder times
- **Appearance** — color scheme, font size

---

### Notification

An alert to the user about an event in the application.

**Types:**
- **Reminder** — a reminder about incomplete tasks of a cycle (daily at 20:00 and weekly on Sunday at 18:00 by default, the time is configurable); moves to the next cycle when all tasks are completed
- **Daily Start** — a notification at the start of the day
- **Weekly Start** — a notification at the start of the week
- **Milestone** — reaching a certain level of progress (planned)

---

### State / Application State

The current state of the application and its layers.

**State types:**
- **Idle** — the application is ready
- **Processing / Loading** — an asynchronous operation is in progress
- **Error** — an error has occurred

**Example:**
```dart
sealed class DailyTasksState {
  final List<DailyTaskModel> dailyTasks;
  final String message;
  final String? error;
  
  factory DailyTasksState.idle(...) = _Idle;
  factory DailyTasksState.processing(...) = _Processing;
}
```

---

## Abbreviations

| Abbreviation | Meaning |
|-----------|-----------|
| UI | User Interface |
| UX | User Experience |
| DB | Database |
| DAO | Data Access Object |
| DDD | Domain Driven Design |
| SOLID | Architectural design principles |
| KISS | Keep It Simple, Stupid (simplicity principle) |
| YAGNI | You Aren't Gonna Need It |
| API | Application Programming Interface |
| JSON | JavaScript Object Notation |
| ORM | Object-Relational Mapping |

---

## Usage Examples in Code

### Daily Task with a weight

```dart
DailyTaskModel(
  id: 1,
  title: 'Morning Jog',
  description: '30 minutes run',
  weight: 3,
  isCompleted: false,
  createdAt: DateTime.now(),
  updatedAt: DateTime.now(),
)
```

### Calculating the completed weight

```dart
int get weightOfCompletedTasks => dailyTasks.fold(0, (sum, task) => sum + (task.isCompleted ? task.weight : 0));
```

---

## FMCG (Fast-Moving Consumer Goods) Context — Adaptation

DailyTasks adapts concepts from FMCG:

- **SKU (Stock Keeping Unit)** → **Task** (a unit of work)
- **Turnover / Velocity** → **Completion Rate** (speed of completion)
- **Demand** → **Task Priority / Weight** (the need for completion)
- **Supply Chain** → **Workflow** (the task processing chain)

This helps apply logistics management principles to managing personal tasks.

---

## Extending the Terminology

When adding new features, update this file with new terms and examples.

**Template:**
```markdown
### New Term

A 2-3 line description.

**Related:** other terms
**Examples:** usage examples
```
