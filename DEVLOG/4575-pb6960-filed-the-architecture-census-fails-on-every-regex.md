## Entry 4575 — 2026-12-09 07:49 PST — PB6960 filed: the architecture census fails on every regex-generator type

The population check compares a source side that keeps the regex generator's file-local types with a compiled side
that drops every name starting with `<`, so every project with a `[GeneratedRegex]` fails the census (found by the
finisher of worktree-wf_05bb8d55-c0a-2, decision PB6959). Filed as kb/Work PB6960; PB2406 and PB2407 wait on it.

