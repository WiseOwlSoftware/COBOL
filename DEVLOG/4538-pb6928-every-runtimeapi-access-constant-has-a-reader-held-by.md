## Entry 4538 — 2026-12-08 14:34 PST — PB6928: every RuntimeApi.Access constant has a reader, held by a drift test

PB6912 step 4b's review found 14 `RuntimeApi.Access.HostLanding*` constants with no reader once the host entry's body
became nodes; that branch deleted them. Nothing would have caught them, and 11 more had accumulated on main
(`DebugCause*`, `DispatchResultNotNormal`, four `ExceptionState*`, `ICobolProgramActivate`, `ICobolProgramIsCobol85`,
`ProgramRegistryReset`). This change deletes the 11 and adds `RuntimeAccessReaderDriftTests`, which reads the `Access`
declarations and every `Access.Name` reference in `src/` from Roslyn syntax and fails naming each unread constant. Run
before the deletion it named exactly the 11; after, it passes. Preflight runs it on any branch touching `RuntimeApi.cs`
(PB6922), so the implementer whose conversion orphans a name deletes it in the same change.

