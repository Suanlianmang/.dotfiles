# Coding Principles
## Distilled from: NASA Power of 10, TigerStyle, TigerBeetle, SQLite, Lichess

---

## 1. Design & Architecture

1. Simplicity above everything — not simplicity as in easy to write, but: fewer dependencies, fewer instructions, simpler to evaluate, and it is clear exactly what the code is doing
2. Simplicity is not free — it requires hard work and discipline upfront
3. Design upfront — define boundaries, design the interface, verify it is simple and makes sense to call; only then implement; expensive mistakes happen in production not at the whiteboard
4. Solve genuine problems; don't accumulate capabilities that weren't asked for — do the task that was asked and nothing else; anything else worth doing is proposed, not done
5. Complete rethink from first principles > layering on an existing broken design
6. Minimal, excellent abstractions only — only where clearly domain-appropriate
7. No premature abstraction — let code duplicate 3–4 times before abstracting; you need to see the real pattern before collapsing it
8. No premature optimization — correctness first, then measure, then optimize
9. Zero technical debt — do it right the first time; solve problems immediately
10. Separate concerns at the service/module level, not just at the code level
11. Fully asynchronous where possible — no blocking
12. Don't react directly to external events — run at own pace; batch work
13. Design for long-term maintainability, not just current requirements
14. Scale is survivability, not just performance and distribution
15. Explicit over implicit — no hidden allocations, no hidden control flow, no hidden defaults
16. Define module and component boundaries explicitly before writing any code
17. Design the public interface first — how it will be called, what it takes, what it returns — until it is simple and clean; only then implement behind it
18. The interface is the contract; implementation is just fulfilling it

---

## 2. Control Flow

19. No recursion — ensures bounded, predictable execution
20. All loops must have a fixed, statically provable upper bound
21. Only simple, explicit control flow — no clever tricks
22. Push `if`s up and `for`s down — centralize branching in parent functions
23. Keep helper functions non-branchy; keep leaf functions pure
24. Compound conditions obscure completeness — split into nested `if/else` branches
25. A single `if` must have a matching `else` where logic demands it
26. State invariants positively: `if (index < length)` not `if (index >= length)`
27. Functions must run to completion without suspending

---

## 3. Functions

28. Functions should ideally fit on one screen — aim for 50–100 lines; beyond 100 is a signal to reconsider, not a hard ban
29. Avoid deep nesting within a function — max 2–3 levels of if/for indentation; extract or use early returns instead
30. Good function shape: few parameters, simple return type, substantial logic
31. Centralize state mutation in parent functions — helpers compute changes, don't apply them
32. Every caller must check the return value of non-void functions
33. Every function must validate all its inputs before operating on them
34. Prefer simpler return types: `void` > `bool` > value > optional > error union

---

## 4. Memory & Resources

35. No dynamic memory allocation after initialization — allocate everything at startup
36. Pass large arguments by const reference if not intended to be copied
37. Construct large structs in-place — eliminates intermediate copies
38. Group allocation and matching deallocation together visually — makes leaks obvious
39. Never leak resources, even after OOM or I/O errors

---

## 5. Assertions & Invariants

40. Minimum 2 assertions per function on average
41. Assert function args, return values, pre/postconditions, invariants
42. Assertions detect programmer errors — crashing is the correct response
43. Pair assertions: enforce the same property in at least two different code paths
44. Split compound assertions: `assert(a); assert(b)` — not `assert(a && b)`
45. Assert both what you expect (positive) AND what you don't (negative space)
46. Mark "impossible" branches explicitly — test suite must verify they stay impossible

---

## 6. Error Handling

47. All errors must be handled — no ignoring, no swallowing
48. "92% of catastrophic failures result from incorrect non-fatal error handling"
49. Respond gracefully to all system errors — report back to caller, never drop silently
50. Test the error paths that matter, not just the happy path — within the test budget (§9)
51. Resilient against corrupt or malicious inputs — return sensible errors, never crash

---

## 7. Variables & Scope

52. Declare all data at the smallest possible scope
53. Minimize simultaneous variables in scope
54. Calculate or check a variable close to where it's used — prevents place-of-check to place-of-use bugs
55. Don't introduce variables before needed; remove them when no longer needed
56. Don't duplicate variables or alias them — reduces out-of-sync state
57. Index (0-based), count (1-based), size (unit-multiplied) are distinct types — never conflate them
58. Use explicit division operations that show rounding intent

---

## 8. Naming

59. Names must capture domain understanding precisely — perfect nouns and verbs
60. Don't abbreviate variable names (except well-known primitives like `i`, `n`)
61. Add units or qualifiers to variable names: `latency_ms_max` not `max_latency_ms`
62. Most significant qualifier goes first
63. Related names should have similar character counts — enables visual alignment
64. Prefix helper function names with their calling function name
65. Avoid overloading names with multiple context-dependent meanings
66. Noun names compose better than adjectives or participles
67. Callbacks go last in parameter lists — mirrors execution order

---

## 9. Testing

Tests are budgeted. A few tests that catch likely real bugs are worth more than many that restate the code.

68. Write code with testability in mind from the start — not as an afterthought
69. Isolate all external dependencies (I/O, network, database, time, randomness) behind interfaces so tests can substitute them without touching production code (see §15)
70. Every reported bug becomes a regression test, forever
71. Test suite runs before every commit, continuously in CI
72. Test budget: at most 3–4 tests per task — one happy path plus the riskiest error or boundary cases. More needs the user's approval, one test at a time, each with the bug it would catch
73. Test behaviour at the public interface — not private helpers, not implementation details
74. Do not write a test that restates the code, repeats another test with different values, or checks what the compiler, the type system or the framework already guarantees
75. Prefer one test that runs the real flow through the simulation (§15) over many small tests built on mocks

Heavy techniques. Only for critical code, and only when the user asks: propose them, never start them on your own.

76. Coverage targets: branch coverage, MC/DC on critical paths
77. Fault injection: allocation and I/O failing at every point, crashes that must complete fully or roll back, several failures at once
78. Fuzzing: mutate input and internal state together; look for wrong answers, not just crashes
79. A seed corpus of historically interesting or tricky cases
80. Running the suite with optimizations on and off and comparing the output
81. Composing several verification techniques

---

## 10. Performance

82. Performance thinking starts at design phase — design wins are 1000x; implementation tuning is 10x
83. Back-of-envelope estimates before writing code — know the order of magnitude
84. Four resources: network, disk, memory, CPU — each has bandwidth and latency
85. Optimize for the slowest resource first, weighted by access frequency
86. Batch network, disk, memory, and CPU accesses
87. Treat CPU like a sprinter: large, predictable, sustained chunks of work
88. Extract hot loops into standalone functions
89. Distinguish control plane (rare, management) from data plane (frequent, throughput)
90. Performance is a code review concern — reject code that regresses it without justification

---

## 11. Dependencies

91. Minimize external dependencies — each one is a supply chain risk, safety risk, and maintenance burden
92. Costs of dependencies amplify through the entire stack
93. Prefer standard library and language toolchain over third-party libraries

---

## 12. Tooling & Compiler

94. All warnings enabled at strictest settings from day one — zero warnings, always
95. Static analysis on every build — zero warnings
96. Compile with undefined behavior sanitizers and integer overflow traps
97. Test across platforms: 32-bit, 64-bit, big-endian, little-endian where relevant
98. Static analysis sometimes introduces more bugs than it finds — apply judgment, don't blindly fix

---

## 13. Comments & Documentation

99. Comments explain why — the what is in the code
100. Show your workings: non-obvious decisions must have rationale in comments
101. Comments are full sentences — write them like prose, not margin scribbles
102. Commit messages are permanent — write them as if they'll be read in 5 years (they will)
103. Tests should describe their goal and methodology, not just assert outputs

---

## 14. Code Organization

104. Most important code first — files read top-to-bottom, so put the entry point at the top
105. Structure order within a type/module: fields, types, methods
106. Group allocation and matching deallocation with whitespace — resource lifecycle must be visible
107. Explicitly pass all options at call sites — never rely on defaults
108. Use explicitly-sized types — avoid architecture-dependent sizes in critical code

---

## 15. Core and Edges

For any task complex enough to have real logic: a new module, a screen with state, a change across several files. Skip it for small fixes.

109. Keep the core logic free of the outside world — disk, network, database, clock, randomness, OS and UI framework calls live at the edges, behind small interfaces
110. The core takes data in and gives data or decisions back; edge code carries them out. The core never imports an edge
111. Every edge has a fake that runs in memory, so the whole feature runs as a simulation: fast, repeatable, with a chosen clock and seed, and with failures injected on demand
112. UI work: a screen's state and behaviour live in plain logic that knows no view framework; the view only draws that state and sends events back. Every state of the screen can then be reached from sample data, with no device, server or real data
113. Check a change in the simulation first, then against the real thing
