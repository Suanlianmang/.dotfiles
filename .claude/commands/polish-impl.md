---
description: Reorganize module internals after Phase 1 implementation. Extracts common logic, isolates side effects, cleans private structure. Public interface must not change. Tests should still pass.
argument-hint: Module file to polish (or describe what was just implemented)
---

# Polish Impl

Phase 2 of the sketch-impl workflow. Implementation exists and tests pass. Now reorganize internals without changing the public contract.

## Before Starting

1. Locate the module being polished (`$ARGUMENTS` or ask the user)
2. Read the module in full
3. Run the tests — confirm they pass before touching anything

If tests are already failing, stop and tell the user. Do not polish broken code.

## What to Look For

Read the module and identify:

**Extract candidates**
- Logic duplicated across 2+ functions — extract to a shared private helper
- Blocks of code that do one coherent thing inside a larger function — extract to a named private fn
- Side effects buried inside logic-heavy functions — extract to dedicated `_<verb>_<noun>` private fn

**Side effect isolation**
- Every external call (DB, SQS, HTTP) should live in its own private fn
- Public fns should call `_write_x`, `_send_x`, `_fetch_x` — not inline boto3/requests calls
- This makes the boundary between logic and I/O explicit and testable
- In a complex module, go one step further: core logic takes data in and gives data or decisions back, and every external thing (disk, network, clock, randomness, UI framework) sits behind an interface with an in-memory fake, so the module runs as a simulation

**Access pattern improvements**
- Module-level state that should be injected instead
- Dependencies fetched inside loops that could be fetched once
- Repeated attribute chains that could be named locally

**Private helper organization**
- Group private helpers near the public fn that uses them
- Name private helpers with the calling public fn as prefix if they are tightly coupled: `public_fn` → `_public_fn_build_payload`

## What NOT to Touch

- Do not add tests. If a refactor seems to need a new one, propose it to the user with the bug it would catch
- Public function names, signatures, return types — frozen
- Raised exceptions and their conditions — frozen
- Data shapes — frozen
- Module location — frozen

If you find the public interface is wrong (wrong abstraction, leaking impl details), do not silently fix it. Flag it to the user as a spec issue. Refactoring internals should never require changing the public contract — if it does, that is a signal the spec was wrong.

## Implementation

Make the changes. Keep each extraction small and focused. Do not combine multiple refactors into one large change — do them one at a time so the diff is readable.

After each meaningful extraction, verify tests still pass.

## Final Check

Run tests once more after all changes. Report:
- What was extracted or reorganized
- Whether tests still pass
- If any test broke: whether it was testing implementation detail (flag it) or catching a real regression (stop and investigate)
