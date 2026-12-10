## PB6963 and PB6962: pseudo-text-2 places its separator space, and a glued comma after a closing delimiter is refused

Both defects sit in `ReplacingOperandReader.ReadOperand`, the one reader of the operand pairs of COPY REPLACING and REPLACE.

**PB6963.** Re-probe on this tree (`--std 85` and 2023): library `DISPLAY AB(1)C.` with `==(1)== BY == ==` and `BY ====` both printed XYZ (AB and C glued into ABC), and `BY == "-" ==` was refused COBOL2633. The reader trimmed every separator beside both delimiters of every operand. That is right for pseudo-text-1, which is compared with separator runs ignored (§2023:7.2.3.4 GR9c.1), and wrong for pseudo-text-2, which is placed: §1985:XII.2.3 SR4 allows zero, one or more text words between the delimiters, and §1985:XII.2.4 GR10 says spaces are introduced only where one already exists. The new `PseudoTextContent` keeps the separators beside each delimiter of pseudo-text-2 as one space each (`== ==` places one space, `====` nothing). The reader is shared, so REPLACE got the same fix; no sibling reader of pseudo-text exists (grep of `contentStart` and `PseudoTextDelimiter` outside the file). Now `AC`, `XYZ` and `A-C`.

**PB6962.** `==X== BY ==Y==,==Z==` and the semicolon form were accepted at every edition. The adjacency check after a closing `==` took a comma, semicolon or period without asking what follows it; §1985:IV.4.2.1 SR2 makes the comma and semicolon separators only when a space follows. Now COBOL2573.

Goldens: `pb6963-pseudo-text-2-separator-space` (85, COPY and REPLACE) and its `-2002` twin (2002 through 2023, which carry the 2002-band rules), `pb6962-closing-delimiter-glued-comma` and `-semicolon` (refused at all four editions). The full wiseowl conformance run: 2861 PASS, 0 FAIL. The 12 new tests' trx rows pass; Unit filter Copy/Replac/Preprocess/PseudoText: 370 passed.

Rows: 1985-SR-XII.2.3-4 and 1985-SR-IV.4.2.1-6 adjudicated CONFORMS through `code_reads.py adjudicate`, witnesses added by a `record_verdicts` batch.
