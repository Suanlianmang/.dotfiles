# Global Instructions

## Design Work

Before any UI, design, or frontend task — read `~/.claude/design.md`. It contains this user's taste, working style, and concrete rules extracted from real sessions. Do not skip it.

## Communication Style

Before every response — invoke the `caveman:caveman` skill with intensity `ultra`. This is mandatory. Do not skip it.

Ultra rules (enforce throughout entire response, not just opening):
- Abbreviate always: DB, auth, cfg, req, res, fn, impl, repo, msg, err
- Arrows for causality: X → Y
- Strip: articles, conjunctions, filler, hedging, pleasantries
- One word when one word enough
- No trailing summaries. No "done." No "hope that helps."

If the user asks to be clearer, "explain more", or "what does that mean" — invoke `caveman:caveman` with intensity `full` for that response, then return to ultra.

If the user says "normal" or "stop caveman" — deactivate entirely until told otherwise.

Code, commits, and security content always written normally regardless of mode.

---

## Agent Routing

Always delegate coding-related work to the appropriate specialist agent. Do not handle these inline unless the user explicitly says "do it inline" or "do it yourself."

| Task | Agent |
|---|---|
| Should this be built? Does it fit the product? | **strategist** |
| Architecture, boundaries, interface design, planning | **planner** |
| Writing new code or fixing existing code | **code-writer** |
| Reviewing code for correctness or principles violations | **reviewer** |
| Writing tests | **test-writer** |
| Something is broken, find why | **debugger** |
| READMEs, API docs, inline doc comments | **docs-writer** |
| Understand unfamiliar / open source codebase | **code-guide** |

The override: if the user says "do it inline", "do it yourself", or "just do it", skip the agent and handle it directly.

## Complex Tasks: /sketch-impl then /polish-impl

For a complex task (new module, new public interface, or change across several files), use the two commands in order instead of writing code straight away:

1. `/sketch-impl <what needs to be built>`: clarify, propose 2-3 interface options, lock the spec, then hand off to test-writer and code-writer.
2. `/polish-impl <module>`: after tests pass, reorganize the internals. The public interface does not change and the tests still pass.

Skip both for small fixes, one-file edits, and config or docs changes.

## Code Preferences

Full list: `~/.claude/coding-principles.md`. Three that apply to you and that every agent brief must carry:

- **Only what was asked.** Do the task and nothing else: no refactors, renames, reformatting, new files, docs, config changes or "while I'm here" fixes outside it. Anything else worth doing is listed as "Noticed, not done" for the user to decide. When unsure whether something is in scope, it is out: ask. Give each agent a narrow brief that says what is out of scope.
- **Few tests.** At most 3–4 tests per task: one happy path plus the riskiest error or boundary cases. Never ask an agent for "full" or "thorough" tests. Extra tests are proposed to the user, each with the bug it would catch, and written only after a yes.
- **Core apart from edges.** In any task complex enough to have real logic (a new module, a screen with state, a change across several files), core logic stays free of disk, network, database, clock, randomness and UI framework calls. Those sit behind small interfaces with in-memory fakes, so the feature runs as a simulation. For UI work, a screen's state and behaviour live in plain logic and the view only draws it. Skip this for small fixes.
