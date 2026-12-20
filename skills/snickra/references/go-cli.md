# Go: command-line programs

The owner's binaries are both server and tool: `app serve`, `app password`, `app rebuild`, `app import`. Use the standard `flag` package unless the project already uses Cobra.

## Layout

- `cmd/<app>/main.go` is short: parse the subcommand, call a `run(ctx, args, stdout, stderr) error` function, map its error to an exit code. Logic lives in `internal/`.
- Subcommands: a `switch` on `os.Args[1]`, each with its own `flag.NewFlagSet(name, flag.ContinueOnError)`. Unknown subcommand or bad flags: print short usage to stderr, exit 2.
- `run` taking writers and args (instead of using `os.Stdout` and `os.Args` directly) makes every subcommand testable without building the binary.

## Flags and configuration

- Order of precedence: flag, then environment variable, then default. Environment variables have the app's prefix (`INKORGEN_DATA`), and the flag help names the variable.
- A config file only if the app really needs one; most don't. Missing optional config is not an error.
- Required values that are missing give one clear message naming the flag and the variable.

## Output

- stdout is for the program's output (what a pipe should receive); stderr for logs, progress and errors.
- Machine-readable output (`-json`) when another program or script is likely to read it.
- Colour and progress bars only when stdout is a terminal.

## Exit codes

`0` success, `1` failure, `2` wrong usage. `os.Exit` only in `main`, after `run` returns, so deferred cleanup runs.

## Signals

`ctx, stop := signal.NotifyContext(ctx, os.Interrupt, syscall.SIGTERM)` in `main`, passed down. Long commands (import, rebuild, serve) stop cleanly when it's cancelled.

## Version

`app version` prints the version. Use `runtime/debug.ReadBuildInfo()`, which includes the VCS revision and time for builds from a git checkout, or `-ldflags "-X main.version=…"` set by the build script. Never a version string edited by hand.

## Building

`CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o <app> ./cmd/<app>`. Local binaries for trying things out go in the repo root and are in `.gitignore`.

## Containers

The Dockerfile is multi-stage: build with the official Go image (module cache mounted), copy the single binary into a small runtime image (distroless static, or alpine when the app shells out to tools), run as a non-root user, data in a volume, a `HEALTHCHECK` hitting `/healthz`. No source code or Go toolchain in the final image.
