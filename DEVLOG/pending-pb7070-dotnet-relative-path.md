## The guard refuses a .NET file call with a relative path after a PowerShell `cd` (PB7070)

A worktree finisher edited `ArchReviewFleetDriftTests.cs` with `cd <worktree>; [IO.File]::ReadAllText($p)` and
`[IO.File]::WriteAllText($p, …)`. PowerShell's `cd` moves `$PWD`, not the process directory that .NET resolves a relative
path against, so the read and the write went to the main checkout. The stray edit blocked the planner of both accounts
for an hour and no session could say whose it was.

`forbidden_commands.py` rule 9 refuses, in a PowerShell call, a `[IO.File]`, `[IO.Directory]`, `[IO.FileInfo]`,
`[IO.StreamWriter]` (and kin) call after a location change whose path argument is neither an absolute literal nor built
from the location (`$PWD`, `Resolve-Path`, `Convert-Path`, `Join-Path`), unless the line first sets
`[Environment]::CurrentDirectory`. A call written inside a string literal is text. The hook self-test reads 458/458, with
the finisher's own command refused and each anchored spelling passing.
