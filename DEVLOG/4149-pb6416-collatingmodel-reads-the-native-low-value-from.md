## Entry 4149 — 2026-11-29 15:14 PST — PB6416: CollatingModel reads the native LOW-VALUE from NativeCollatingSequence

Re-probe: grep `(char)0` in Binding/ found three spellings in CollatingModel.cs, not two: AlphabetDef.LowValue, NationalAlphabetDef.LowValue and the lower bound of the `Extremes` HIGH-VALUE scan. All three now read `NativeCollatingSequence.LowValue` (the value is '\0', so behavior is unchanged). No golden: process-only, no observable change. Sibling sweep: no other `(char)0` remains in Binding/. Build 0/0; `dotnet test --filter CodedCharacterSet|Collat` Passed 301, Failed 0.

