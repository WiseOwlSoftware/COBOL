## The guard refuses a .NET file call with a relative path after a PowerShell `cd` (PB7070)

A worktree finisher edited `ArchReviewFleetDriftTests.cs` with `cd <worktree>; [IO.File]::ReadAllText($p)` and
`[IO.File]::WriteAllText($p, …)`. PowerShell's `cd` moves `$PWD`, not the process directory that .NET resolves a relative
path against, so the read and the write went to the main checkout. The stray edit blocked the planner of both accounts
for an hour and no session could say whose it was.

`forbidden_commands.py` rule 9 refuses, in a PowerShell call after a location change, a .NET call that takes a path when
any of its path arguments is neither an absolute literal nor built from the location (`$PWD`, `"$PWD/x"`, `Resolve-Path`,
`Join-Path`, an item's `.FullName`). It reads every path of a two-path method (`[IO.File]::Copy`, `Move`, `Replace`), the
`[IO.*]` file types called statically or built by `New-Object`, `[IO.Path]::GetFullPath`, `XDocument::Load`, an `[xml]`
document's `.Save`/`.Load`, `ZipFile` and `Assembly::LoadFrom`. A line that sets `[Environment]::CurrentDirectory` clears
the calls after it until the next location change. A call written inside a string literal is text. The hook self-test reads
489/489, with the finisher's own command refused, each spelling the branch review found refused or passing as it should.
