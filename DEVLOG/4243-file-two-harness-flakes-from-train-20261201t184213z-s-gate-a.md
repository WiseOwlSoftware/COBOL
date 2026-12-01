## Entry 4243 — 2026-12-01 12:01 PST — File two harness flakes from train 20261201T184213Z's gate: a redirected file read while held, and a hung Release build

kb/Work PB6640 (OemConsoleCli.Run reads stdout.bin after the shell exits while a child still holds it) and PB6641
(AnalyzerBuildsOnceDriftTests' `dotnet build` waits 360 s on something and survives its kill; the second such non-observation
on 2026-12-01). Notes only; no code changes.

