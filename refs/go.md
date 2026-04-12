# Go Reference

## Debugging

### Built-in
| Tool | Use |
|---|---|
| `fmt.Println` / `fmt.Printf` | Basic print debug |
| `log` pkg | Structured output with timestamp. `log.Printf`, `log.Fatal` |
| `runtime/debug` | `debug.PrintStack()` — print goroutine stack at any point |
| `panic` + `recover` | Catch and inspect panics |

### Delve (primary debugger)
```bash
brew install delve

dlv debug ./cmd/main.go        # build + debug
dlv test ./pkg/...             # debug tests
dlv attach <pid>               # attach to running process
dlv core <binary> <corefile>   # post-mortem debug
```

**Key commands inside dlv:**
| Cmd | Action |
|---|---|
| `break main.go:42` | Set breakpoint |
| `break MyFunc` | Break on function |
| `continue` / `c` | Run to next breakpoint |
| `next` / `n` | Next line (no step in) |
| `step` / `s` | Step into function |
| `stepout` | Step out of current function |
| `print var` / `p var` | Print variable |
| `locals` | Print all local vars |
| `goroutines` | List all goroutines |
| `goroutine <id>` | Switch to goroutine |
| `stack` | Print stack trace |

### Profiling (pprof)
```go
import _ "net/http/pprof"  // add to main.go, exposes /debug/pprof
```

```bash
go tool pprof http://localhost:6060/debug/pprof/profile?seconds=30
go tool pprof http://localhost:6060/debug/pprof/heap
go tool pprof http://localhost:6060/debug/pprof/goroutine

# visualize
go tool pprof -http=:8080 profile.out
```

**Benchmark profiling:**
```bash
go test -bench=. -cpuprofile cpu.out ./...
go tool pprof cpu.out
```

### Race Detector
```bash
go run -race main.go
go test -race ./...
```
Detects concurrent read/write races. Always run on tests.

### Third-party
| Tool | Install | Use |
|---|---|---|
| `golangci-lint` | `brew install golangci-lint` | Runs 50+ linters. Catches bugs before runtime |
| `go-torch` | `go install` | Flamegraph from pprof output |
| `godebug` | `go install` | Step debugger alternative to dlv |

### Useful flags
```bash
GODEBUG=gctrace=1 ./app        # GC tracing
GODEBUG=schedtrace=1000 ./app  # scheduler tracing every 1000ms
GOMAXPROCS=1 ./app             # force single-threaded (expose race conditions)
go build -gcflags="-m" ./...   # show escape analysis (heap vs stack)
```
