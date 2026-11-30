## COBOL7282 names a function a function (PB5557)

Re-probe: a FUNCTION-ID describing external record EXR, with a program holding EXR under OTHER-EXT, printed "described in program 'FEXT'". `ExternalRecordNameRules.Check` now writes "function" when the owning unit `IsFunction`, "program" otherwise (a prototype has no data). Sibling sweep: grep for `described in program` in src finds this one site. Tests: `ExternalRecordNameKindWordTests` (2 passed, filtered dotnet test); no code or conformance change, wording only.
