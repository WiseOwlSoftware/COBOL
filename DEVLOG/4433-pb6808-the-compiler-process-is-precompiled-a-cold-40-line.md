## Entry 4433 — 2026-12-05 16:51 PST — PB6808: the compiler process is precompiled (a cold 40-line compile 4.1 s CPU to 1.8 s)

A cold `cobol.exe` compile of `g85_f34_03.cob` cost 4.1 s CPU; the second compile in one process cost 0.45 s, so ~3.7 s was per-process JIT and first-time work.
dotnet-trace thread-time sampling put ~2.2 s in IL Roslyn, ~0.6 to 0.8 s in the ANTLR parse and ~0.9 s in binding. Release versus Debug IL made no difference.

Fixes: the CLI project now produces its closure ReadyToRun (a nested SDK publish into `obj/r2r/`, copied over the IL beside `cobol.exe`, incremental per
assembly, `CobolCliReadyToRun=false` to opt out): 4.1 to 2.2 s. `TieredPGO` off in the command's runtime config: 1.8 s. The generated C# now says
`#nullable enable annotations`, so Roslyn no longer runs its nullable flow pass over every program (assemblies byte-identical on three programs; the 14
characterization snapshots updated). Pinned by `ReadyToRunCompilerDriftTests` (counts IL-only assemblies beside cobol.exe: zero; TieredPGO false).
Targeted tests: RepoDrift ReadyToRun/Analyzer/CompiledProgramCache filter 14 passed; Characterization 38 passed. Not done: the warm compile worker for the harnesses,
the remaining cold cost, Debug `Optimize`; named in kb/Work/PB6808.md.


Merge group 47590423133 bounced it: on a clean checkout `dotnet build WiseOwl.Cobol.sln` (Windows) and a test project's build (Linux) failed with CS0006,
`WiseOwl.Cobol.Runtime/obj/Debug/net11.0/<rid>/ref/WiseOwl.Cobol.Runtime.dll` not found. The runtime names `RuntimeIdentifiers` (for its own per-platform
images), so the SDK held it RID-specific and handed it the CLI publish's RuntimeIdentifier; that publish builds no references, and no build makes that
path (the local gate passed on a worktree carrying one from an earlier experiment). The runtime now sets `IsRidAgnostic=true`, and
`ReadyToRunCompilerDriftTests` requires it of every src library naming `RuntimeIdentifiers`. With it, the CLI's images go to `obj/r2r/<configuration>/`
(a shared directory gave a Release build the Debug images) and are built for `NETCoreSdkPortableRuntimeIdentifier` only when restore knows that platform.
