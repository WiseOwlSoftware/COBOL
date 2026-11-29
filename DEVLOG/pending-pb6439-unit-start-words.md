## CompilationUnitStart reads text-words, not a literal prefix (PB6439)

Re-probe: `IDENTIFICATION  DIVISION.` (two spaces) before a `>>COBOL-WORDS` line drew no COBOL2652, because `CompilationUnitStart.IsAt` was a `StartsWith("IDENTIFICATION DIVISION")` test (single literal space, no word boundary; `PROGRAM-IDX` also counted).

Fix: `IsAt` now reads the first text-word (separator spaces skipped, word characters per `CobolCharacterRepertoire`) and accepts IDENTIFICATION/ID followed by the whole word DIVISION, or a whole-word unit paragraph name. The synonym overload rebuilds the line and reuses it, so it inherits the rule. Goldens: `pb6439-cobol-words-after-spaced-header` (refused, COBOL2652 at 2023) and `pb6439-cobol-words-before-spaced-header` (accepted from 2023). Targeted: Conformance pb6439 2/2 passed; Unit preprocessor filter 288/288 passed.
