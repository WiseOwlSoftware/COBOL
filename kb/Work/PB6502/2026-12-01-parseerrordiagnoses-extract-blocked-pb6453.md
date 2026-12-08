# PB6502 addendum 2026-12-01 - another extraction blocked by stored 1985 code reads (PB6453)

Source: `E:/COBOL-coord/scratch/reports/w20262246f-PB6453-report.md` (NEW DEFECTS 1).

PB6453's extract step (move `ParseErrorDiagnoses`, with `UnownedScopeTerminator`, to its own file) is blocked by eight stored
1985 code reads: 1985-FMT-VI.5.4.2, 1985-SR-VI.5.5.3-1, 1985-FMT-VI.6.19.2, 1985-GR-VIII.4.5.4-17, 1985-GR-IX.4.3.4-9,
1985-GR-IX.4.5.4-19, 1985-GR-IX.4.9.4-10 and 1985-GR-X.5.2.4-16, which name `GuessCobolIntent`, `ClosedFormatResidue`,
`FigurativeSpellingMessage` and `UnownedScopeTerminator` at `CobolErrorStrategy.cs`. It needs the re-read lane (plan, reader
and refuter, `import --replace`). Same root as this note and PB6510 (a plain implementer cannot do the re-read); the tooling
fix that would remove the cost for a pure move is PB6620. PB6520's split is blocked the same way (the PB6520 note carries its
own addendum).
