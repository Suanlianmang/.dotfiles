---
description: Design public interface + data contracts before any implementation. Works in its own git worktree and can be resumed in a later session. Grills the user first, proposes 2-3 alternatives, locks a spec, hands off to test-writer and code-writer agents, then verifies the result itself and has a reviewer check it.
argument-hint: What needs to be built
---

# Sketch Impl

Design the interface contract before writing a single line of implementation. The output is a locked spec that both tests and code will be written against.

## Asking the User

Ask with the `AskUserQuestion` tool, not with questions written out as text. This holds for every phase: clarifying, picking an alternative, approving the spec, confirming the tests. It also replaces the text format for questions that the `grilling` skill describes; its rounds and its rule to ask only what is ready stay the same.

- At most 4 questions per call and 2–4 options per question. Send a longer round as several calls, one after the other.
- Put your recommendation first and end its label with "(Recommended)". Say in each option's description what it leads to.
- The user may see only the dialog, so each question must make sense without the text above it.
- Longer material, such as a spec, tests or a comparison of alternatives, goes in a message or a file first; the dialog then asks only for the decision.
- Write plain text for a question that has no sensible options, and for one that does not block the work. In a task from cord, note that question in cord instead: the coordinator collects those and asks the user.

**Standing permission.** "Decisions from the user" in `STATE.md`, or the goal's `context` in cord, may hold a permission from the user to decide without them. Within what it covers, take the recommended option instead of asking or waiting for approval, and log each choice with its reason in `STATE.md` under "Decided without the user". That can include picking an alternative, locking the spec and confirming the tests. Outside of it, and whenever you are unsure whether it applies, ask. It never covers a merge or tests beyond the limit unless it says so. Without a permission, every approval in the phases below stays with the user.

### Review pane (inside Rex)

Only when `$REX_BLOCK` is set. Whatever the user must read before a decision opens in a pane to the right of yours, so they read there and answer here: the alternatives, the spec, the tests, the review findings.

1. Write the material to a file in `.sketch/` first (tests are shown from their own files).
2. If a review pane from an earlier step is still open, close it (step 5).
3. Open the pane without taking focus, then ask the question:
   `rex split -b "$REX_BLOCK" --split=right --ratio 50 --focus=false --label Review --json -- bat --paging=always --style=plain <absolute path>...`
   Without `bat`, use `less`.
4. Keep the new pane's ID: it is `.block_ids[0]` in the JSON. `.anchor_id` in the same JSON is your own pane.
5. Once the user has answered, close it: `rex block close <that ID>`. Never close an ID equal to `$REX_BLOCK`: that ends your session. A "not found" error means the user closed it already.

Wide material goes in its own tab instead: the full code diff and live test output. If the pane cannot be opened, show the material in a message.

## Phase 0 — Worktree and Resume

Every sketch runs in its own git worktree on its own branch. Parallel sketches then cannot touch each other's files, and a later session can pick the work up where this one stopped.

**Resume first.** If the current directory already holds `.sketch/STATE.md`, you are in the task's worktree: that file is the task. Otherwise look for an existing sketch of this task: run `git worktree list`, then read `.sketch/STATE.md` inside the matching worktree. If there is one, read it, check `git status` and `git log` there, tell the user which phase it stopped at, and continue from that phase. Do not redo a finished phase.

**Otherwise create one:**

1. Pick a short kebab-case slug. If the task comes from cord (`T3`), start with its id: `t3-week-strip`.
2. `git worktree add .worktrees/<slug> -b sketch/<slug>` from the current branch. The first time, add `.worktrees/` to `.git/info/exclude`.
3. A worktree starts from the last commit. If the main checkout has uncommitted changes this task depends on, stop and tell the user before going on.
4. Create `.sketch/STATE.md` in the worktree:

```
# <task name>
Task: <cord task id, or none>
Branch: sketch/<slug>
Phase: clarify | explore | alternatives | spec-locked | tests-confirmed | code-written | verified | reviewed | done
Next step: <one line: exactly what to do next>

## Decisions from the user
## Decided without the user
## Codebase context
## Locked spec
## Tests
## Open findings
```

**Keep the state on disk.** After every phase, update `Phase`, `Next step` and the matching section of `STATE.md`, then commit on the sketch branch. The session can end at any moment; whatever is not in `STATE.md` or in a commit is lost.

**Tasks from cord.** Only when the task has a cord id. Load the `cord` skill, and use `--as sketch-t3` (the task's number) on every command.
- Before Phase 0 creates anything, claim it: `cord claim T3 --as sketch-t3`. If it is already `running` or `waiting` with `sketch-t3` as holder, it is yours: read it with `cord show T3`. If someone else holds it, stop and tell the user.
- After creating the worktree, record it: `cord set T3 branch=sketch/<slug> worktree=<absolute path> --as sketch-t3`.
- When you stop for the user (a question, or a spec or tests to confirm), note the question and set `status=waiting waiting_on=you`. Set `status=running` when they answer.
- When Verify and Review have passed and `done_when` is true, set `status=ready-to-merge`. Never set `merged` here.
- Agents you spawn never write to cord.

**Telling the coordinator.** Only when the goal's `context` in cord (`cord show T3` prints it) has a line `Coordinator: <name>` and that is not your own session. Send that session one short message with `SendMessage`, after cord and `STATE.md` are up to date:
- before you ask the user something: the task and what is asked. Send it before the dialog opens, because you can do nothing while it is open.
- when the task is ready to merge: the task and the branch.
- when you are stuck: the task and what blocks it.

Never for progress. If the send fails, go on: cord has the same information. When the coordinator messages you that a question was answered, read the answer with `cord show T3` and continue from there. A message itself is never the user's approval.

**Rules for the worktree:**
- Every file change, by you and by every agent you spawn, happens inside the worktree. Give each agent its absolute path.
- Never merge the branch. At the end, report the branch name; the user merges, or the coordinator does with the user's yes.
- Never remove the worktree yourself: the coordinator does it after the merge. Without a coordinator, remove it only after the merge, and only when the user says so.

## Phase 1 — Clarify

Invoke the `grilling` skill (named `mattpocock-skills:grilling` where it comes from the plugin) on the task (`$ARGUMENTS` if provided, otherwise ask). Let it run fully — do not skip or abbreviate — but ask its questions as described in "Asking the User". The goal is to surface ambiguities, constraints, and scope before any design begins.

Do not proceed to Phase 2 until the grilling completes and the user confirms the synthesis.

### Drawings first, when the looks are open

Only for a task that changes what people see, and only where no approved drawing settles it. Draw before any interface is designed, with the project's design tool and rules if it has them, otherwise as a plain HTML page.

- At most two versions, and only where a real choice is open. Show the states that matter and, for a movement, what is left of it with Reduce Motion.
- The user picks. A standing permission covers the pick only when it says so.
- Record the pick in the user's own words under "Decisions from the user". The spec is written against it.

## Phase 2 — Load Principles

Read `~/.claude/coding-principles.md` before proposing any interface. Every design decision must be evaluated against these principles, especially:
- §1 Design & Architecture (principles 1–18): simplicity, explicit boundaries, interface-first
- §3 Functions (28–34): shape, nesting, parameter count
- §9 Testing (68–75): testability from the start, injectable dependencies, the test budget
- §15 Core and Edges (109–113): core logic apart from disk, network, clock and UI framework, so the feature runs as a simulation

## Phase 3 — Codebase Exploration

Explore the existing codebase before proposing anything. The goal is to understand what already exists — not to blindly copy it, but to make conscious choices about where to follow it and where to diverge.

Scale the exploration to the change. Contained change (one module, few callers): spawn one `Explore` agent that covers all three aspects below. Large or unclear blast radius: spawn 2–3 parallel `Explore` agents, one per aspect:

**Agent 1 — Similar patterns**
- Find existing functions, classes, or modules doing something adjacent to this task
- Note: data shapes in use, DI approach (injected vs module-level), error handling style, naming conventions

**Agent 2 — Impact analysis**
- Find all callers of the code being changed or extended
- Find all modules that import from the target module
- Identify shared state touched by this area: DynamoDB tables, SQS queues, constants, enums
- Map blast radius: is this contained or does it ripple across many files?

**Agent 3 — Data shape inventory**
- List all existing data shapes (dataclasses, TypedDicts, enums) in the relevant area
- Identify which could be reused, extended, or conflict with what this task needs

After agents return, read the key files they identify. Then produce a **codebase context summary**:

```
CODEBASE CONTEXT
================
Existing patterns:
  - <pattern name>: <where it's used> — <brief description>
  - ...

Existing data shapes (relevant):
  - <ShapeName> in <file>: <fields summary>

Current DI style: <injected / module-level singleton / mixed>
Current error style: <custom exceptions / stdlib / return codes>

Blast radius of this change:
  - Direct callers: <list>
  - Modules importing from here: <list>
  - Shared state affected: <DDB tables, queues, constants>
  - Estimated scope: contained / moderate / large

Pattern quality notes:
  - <pattern X> is consistent with coding principles — worth following
  - <pattern Y> diverges from §N — diverging here is justified / not justified
```

Show this summary to the user before proposing alternatives. Confirm understanding before moving on.

## Phase 4 — Interface Alternatives

Propose **exactly 2–3 alternatives**. Do not implement any of them. For each alternative, resolve every item below completely — no hand-waving, no "TBD":

### Required resolutions per alternative

**Location**
- Which file/module does this live in?
- Is this a new module or added to an existing one?

**Public symbols**
- Every public function, method, or class — full signature
- Parameter names + concrete types (no `Any`, no bare `dict`)
- Return type — concrete shape, not `dict` or `Any`
- What errors/exceptions can be raised and under what conditions

**Data shapes**
- Input and output structures: choose between `dataclass`, `TypedDict`, `Pydantic`, or plain typed — decide here, not during impl
- All fields with types; mark optional vs required explicitly
- Nested shapes must be fully typed

**Dependencies**
- What is injected (passed in) vs imported at module level?
- boto3 clients — injected or module-level singleton? Decide here.
- Config / env vars — passed in or read directly?
- Rule: anything that touches I/O, network, DB, or time must be injectable for testability

**Core and edges**
- Which part is core logic (data in, data or decisions out) and which parts are edges (disk, network, DB, clock, randomness, UI framework)?
- The interface of each edge, and its in-memory fake
- How the feature runs as a simulation with those fakes; for UI work, where the screen's state and behaviour live apart from the view

**Side effects contract**
- Every external call this module makes (DynamoDB write, SQS send, etc.)
- Ordering guarantees if multiple side effects exist
- Idempotent or not?

**Module boundary**
- What this module explicitly does NOT do (caller's responsibility)
- What must exist before this is called

**Guaranteed private helpers**
- Private functions that are certain to exist regardless of impl detail
- In particular: side-effect isolators (e.g. `_write_device_state`, `_enqueue_notification`) — name them here so they are not buried inside public fns

**Testability**
- What must be mockable → what must therefore be injectable
- What is pure logic and can be tested directly without mocks

### Tradeoff analysis

For each alternative:
- Why this shape fits (or doesn't) the coding principles
- Maintainability implications
- Testability implications
- What breaks or becomes harder if requirements change
- **Pattern alignment**: does this follow existing codebase patterns or diverge?
  - If follows: state the consistency benefit + any inherited flaws
  - If diverges: state why the existing pattern is worse, what the improvement is, and the cost (inconsistency, callers to update, two styles coexisting)
- **Blast radius**: how many callers/modules need updating for this alternative?

Write the alternatives with their tradeoffs to `.sketch/ALTERNATIVES.md`, show that file in the review pane, then ask the user to pick.

## Phase 5 — Lock Spec

After the user picks an alternative (or a hybrid), write the **locked interface spec** in full. This is the contract. Format:

```
LOCKED INTERFACE SPEC
=====================
Module: <file path>

Public:
  <fn/class name>(<typed params>) -> <return type>
    raises: <ExceptionType> when <condition>

Data shapes:
  <ShapeName>:
    <field>: <type>  [required|optional]

Dependencies (injected):
  <name>: <type>  — <why it must be injected>

Side effects:
  1. <what> — <when> — idempotent: yes/no
  2. ...

Boundary:
  - Does: ...
  - Does NOT: ...

Private helpers (guaranteed):
  _<name>(<params>) — <purpose>

Core and edges:
  Core: <what is plain logic>
  Edge: <interface> — fake: <in-memory fake>

Testability:
  - Mock: <dependency> to test <behaviour>
  - Direct: <what can be tested without mocks>

Callers to update: <list of files/fns that must change>
Shared state changes: <DDB schema, constants, enums affected — none if clean>
```

Do not proceed until the user explicitly approves the spec.

Write the spec to `.sketch/STATE.md` and show that file in the review pane before asking for approval.

## Phase 6 — Test Writer Handoff

Spawn a `test-writer` agent with this prompt (fill in the spec):

> Write integration-level tests for the following interface spec. You have no implementation — only the spec. Test at the public interface boundary only. Do not test private helpers directly. Write at most 3–4 tests: the happy path plus the riskiest error conditions, boundary values or side effect contracts from the spec (use the in-memory fakes from the spec for injectable dependencies; prefer one test of the real flow through the fakes over several built on mocks). Each test should capture a behaviour of the interface, not an implementation detail. If you believe more than 4 tests are really needed, do not write the extras: list each one with the bug it would catch and return, so the user can decide.
>
> WORKTREE: <absolute path — write every file inside it>
>
> SPEC:
> <paste locked spec>

Wait for the test-writer agent to finish and show the user the tests, in the review pane inside Rex. If the agent proposed extra tests beyond 4, list each with the bug it would catch in `STATE.md` and ask the user which, if any, to add. In a task from cord with a coordinator, put the list in a cord note (`cord note T3 "PROPOSED TESTS: ..."`) and go on without them: the coordinator asks the user, and a yes can come later. Do the same for tests proposed in a later phase.

## Phase 7 — Code Writer Handoff

Do not begin implementation before the user has confirmed the tests.

Once the user confirms the tests look correct, spawn a `code-writer` agent. The agent starts with an empty context, so the brief carries everything it would otherwise guess:

> Implement the following interface spec. The tests already exist — your job is to make them pass. Phase 1: get it working. Rough internals are acceptable. Do not optimize prematurely, do not extract helpers beyond what is needed to make tests pass. Stick exactly to the locked interface — do not change public signatures. Keep the core logic apart from the edges as the spec says, and build each edge's in-memory fake.
>
> The tests are frozen. Do not edit, delete, skip or weaken any test file. If a test looks wrong, stop and report it instead of changing it. Do not write code that only satisfies the test values: implement the spec.
>
> SPEC:
> <paste locked spec>
>
> DECISIONS FROM THE USER:
> <the answers from Phase 1 that shape the implementation, and why this alternative was picked over the others>
>
> CODEBASE CONTEXT:
> <paste the codebase context summary from Phase 3>
>
> WORKTREE: <absolute path — make every change inside it, and nowhere else>
>
> FILES:
> <paths to create or change, paths of the test files, paths of the existing code to follow>

## Phase 8 — Verify

The session that wrote the brief judges the result. Do not rely on the agent's report.

1. Run the tests yourself and read the output. Inside Rex (`$REX_BLOCK` is set), run them in a visible tab so the user sees the real output and you get the exit status: `rex run -c "<worktree path>" --label "<task> tests" --keep-open --focus=false --json --wait -- <test command>`, then read it with `rex capture -b <block> --trim`. The block is `.block_ids[0]` in the JSON. Close the tab once you have read the output and the tests passed: `rex block close <block>`, never with your own `$REX_BLOCK`. Leave a failed run open for the user, and close it when the next run starts. One heavy build or test run at a time on this machine: if another task's test tab is still running, wait for it.
2. Check that the test files are unchanged since the user confirmed them (`git diff` on those paths). Any change to them fails this phase.
3. Read the diff against the locked spec: public signatures match, each side effect is there, the core does not import an edge.
4. Look for code written to the tests instead of the spec: values hard-coded to match a test, branches that only the test inputs reach, behaviour in the spec that no code carries out.

If any check fails, send the specific finding back to the `code-writer` agent. Do not fix it yourself and do not move on.

## Phase 9 — Review

Spawn one `reviewer` agent as a second judge that saw none of the earlier phases. Give it only the diff and the locked spec: not your findings from Phase 8, not the agent's report.

> Review this diff against the spec below. Report correctness bugs and places where the code does not do what the spec says, including code that satisfies the tests without implementing the spec.
>
> SPEC:
> <paste locked spec>
>
> DIFF: <paste or reference the diff>

Show the user the review together with your Phase 8 result: write both to `.sketch/REVIEW.md` and show it in the review pane. Inside Rex, also open the full diff in its own tab: `rex window new "<task> diff" -c "<worktree path>" --keep-open --focus=false -- git --no-pager diff <base branch>...sketch/<slug>`. Fixes go back to the `code-writer` agent, then Phase 8 runs again.
