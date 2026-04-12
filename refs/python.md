# Python Reference

## Debugging

### Built-in
| Tool | Use |
|---|---|
| `breakpoint()` | Drop into debugger at that line (calls pdb by default) |
| `pdb` | CLI step debugger. `n` next, `s` step into, `c` continue, `p var` print, `bt` backtrace |
| `traceback.print_exc()` | Pretty-print current exception with full stack |
| `logging` | Structured output. Levels: DEBUG / INFO / WARNING / ERROR / CRITICAL |

### Third-party
| Tool | Install | Use |
|---|---|---|
| `ipdb` | `pip install ipdb` | pdb + IPython shell. Better autocomplete + syntax highlight. Set as default: `PYTHONBREAKPOINT=ipdb.set_trace` |
| `pudb` | `pip install pudb` | Full TUI debugger. Visual code + vars + stack. `pudb script.py` |
| `py-spy` | `brew install py-spy` | Sampling profiler. Attach to live process, no code changes. `py-spy top --pid <pid>` |
| `icecream` | `pip install icecream` | Better debug prints. `ic(var)` prints name + value + line |

### Django
| Tool | Use |
|---|---|
| `django-debug-toolbar` | Browser panel: SQL queries, cache hits, request data, templates |
| `django-extensions` | `runserver_plus` (better error pages), `shell_plus` (auto-imports all models) |
| `django-silk` | Request/response profiling, SQL query inspection |

### Profiling
| Tool | Use |
|---|---|
| `cProfile` | Built-in. `python -m cProfile -s cumtime script.py` |
| `snakeviz` | Visualize cProfile output in browser. `snakeviz output.prof` |
| `line_profiler` | Line-by-line timing. Decorator `@profile`, run with `kernprof` |
| `memory_profiler` | Line-by-line memory. `@profile` decorator, `mprof run script.py` |

### Workflow
```
breakpoint()               # drop in anywhere
PYTHONBREAKPOINT=ipdb.set_trace python script.py  # use ipdb globally
python -m pdb script.py    # start in debugger from line 1
python -m cProfile -o out.prof script.py && snakeviz out.prof
py-spy record -o profile.svg --pid <pid>  # flamegraph of live process
```
