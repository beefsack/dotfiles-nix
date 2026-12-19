---
name: cli-delegate
description: Delegate bounded read, edit, or verification tasks to external AI coding CLIs (such as OpenCode, Oh My Pi, or Antigravity) with structured output capture, log naming, and session handling.
---

# CLI Delegate

Use external AI coding CLIs to offload bounded, straightforward read, search, edit, or verification tasks. Do not shell out to the same CLI you are already running inside when native subagents are available.

## Output Capture and Log Naming

- Always request JSON/NDJSON output and redirect stdout to a log file rather than printing raw events to caller stdout. Raw event streams embed full file reads, diffs, and shell outputs that flood caller context.
- Store logs under `/tmp/cli-delegate/` with sortable, descriptive names:
  ```sh
  log_dir="/tmp/cli-delegate"
  mkdir -p "$log_dir"
  ts=$(date -u +%Y%m%dT%H%M%SZ)
  log="$log_dir/${ts}-<tool>-<task-slug>.jsonl"
  ```
- Separate stderr when helpful (for example `2>"${log%.jsonl}.stderr.log"`) so non-JSON warnings do not corrupt `jq` parsing of `.jsonl`.
- Extract only a compact summary (status, session ID, error, final text) into caller context using `jq`; read the full `.jsonl` log only when debugging a failure or auditing tool calls.

## Execution and Concurrency

- **Async harnesses**: Run delegated commands in the foreground. Do not manually detach with `&`, which hides exit codes and breaks harness completion notifications.
- **Parallel fan-out**: When launching multiple independent jobs from one shell command, assign each job its own `<ts>-<tool>-<slug>.jsonl` file, background with `&`, save PIDs, and `wait` on each PID to collect exit codes.
- **Edit isolation**: Keep parallel edit scopes disjoint, or use worktree isolation (such as OpenCode `--worktree`) so concurrent delegates do not clash in the working tree.

## Briefing and Verification

- Provide a self-contained brief: exact files or directories in scope, whether edits are permitted, any verification command to run, and the exact output format expected.
- Always check the exit code and error fields before trusting delegated output.
- Independently verify non-trivial edits (for example with `git diff` or tests) before reporting completion.

## Tool Example: OpenCode (`npx -y @opencode/cli@latest run`)

- Always invoke `npx -y @opencode/cli@latest` rather than a globally installed `opencode` binary, which may be outdated.
- Always pass `--agent build` (host default is `orchestrator`, which triggers the `processed-beef` multi-agent chain).
- Always pass `--archived` for scripted/one-off runs so they stay out of interactive session lists.
- Omit `--session` on fresh tasks (reusing an existing ID inherits all prior context). Pass `--session <id>` only to continue a session created earlier for the same task.
- Useful optional flags: `--model <provider/model#variant>` (for example `opencode-go/muse-ember-1.1#max`), `--worktree[=<name>]`, `--auto`, `--title <string>`.

```sh
log_dir="/tmp/cli-delegate"
mkdir -p "$log_dir"
log="$log_dir/$(date -u +%Y%m%dT%H%M%SZ)-opencode-<slug>.jsonl"

npx -y @opencode/cli@latest run \
  --archived \
  --format json \
  --agent build \
  --model "opencode-go/muse-ember-1.1#max" \
  "<prompt>" > "$log" 2>"${log%.jsonl}.stderr.log"
rc=$?

jq -s '{
  sessionID: (.[0].sessionID // null),
  error: ([.[] | select(.type == "error") | .error] | last // null),
  text: ([.[] | select(.type == "text") | .part.text] | last // null)
}' "$log"
```

- Multi-step OpenCode runs emit intermediate narration `text` events; selecting the last `text` event (as above) avoids capturing progress chatter.
- For post-mortem inspection, read `$log` or run `npx -y @opencode/cli@latest session export <sessionID>` (sessions persist on the OpenCode background service unless `--standalone` is used).

## Tool Example: Oh My Pi (`omp`)

- Use `--mode json` for structured NDJSON events (`message_end`, `turn_end`, `agent_end`).
- Use `--no-session` for ephemeral one-off tasks, or `--session-dir <dir>` with `-r <session-file>` for isolated multi-turn resumption without cluttering interactive session history.
- Specify model and effort with `--model <provider/model>:<effort>` (for example `opencode-go/muse-ember-1.1:max`), or `--thinking <level>`.
- Useful optional flags: `--no-extensions`, `--no-skills`, `--no-lsp`, `--tools <list>` to tighten scope and startup overhead on simple tasks.

```sh
log_dir="/tmp/cli-delegate"
mkdir -p "$log_dir"
log="$log_dir/$(date -u +%Y%m%dT%H%M%SZ)-omp-<slug>.jsonl"

omp --no-session \
  --mode json \
  --model "opencode-go/muse-ember-1.1:max" \
  "<prompt>" > "$log" 2>"${log%.jsonl}.stderr.log"
rc=$?

jq -s '
  [.[] | select(.type == "message_end" and .message.role == "assistant") | .message] |
  {
    api: (last.api // null),
    stopReason: (last.stopReason // null),
    error: (last.errorMessage // null),
    text: (last.content // [] | map(select(.type == "text") | .text) | join("\n"))
  }
' "$log"
```

## Tool Example: Antigravity (`agy`)

- Use `-p "<prompt>"` for a single non-interactive turn. It runs in the current directory as its workspace (`--add-dir` adds more) and can use that workspace's skills when the prompt names them.
- Pass `--dangerously-skip-permissions` (auto-approves tool permission requests) for unattended runs that use tools; `--sandbox` adds terminal restrictions.
- Choose the model with `--model <id>` and `--effort <none|low|medium|high|xhigh|max>`. `agy models` lists ids.
- Check quota with `agy usage` before sending substantial work; limits are per model family, weekly and five-hourly, and show the reset time.
- Default `--output-format text` prints only the final response, so the log is the result and needs no `jq` extraction. `json` and `stream-json` exist for structured capture.
- Repository-wide audits with tool use take several minutes; give the shell a generous timeout (for example 3600 s) or use `--print-timeout`.

```sh
log_dir="/tmp/cli-delegate"
mkdir -p "$log_dir"
log="$log_dir/$(date -u +%Y%m%dT%H%M%SZ)-agy-<slug>.log"

agy --dangerously-skip-permissions \
  --model "<model>" --effort high \
  -p "<prompt>" > "$log" 2>"${log%.log}.stderr.log"
rc=$?
```
