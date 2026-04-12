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

If a task spans multiple agents (e.g. plan then implement), chain them in order: strategist → planner → code-writer → reviewer → test-writer.

The override: if the user says "do it inline", "do it yourself", or "just do it", skip the agent and handle it directly.
