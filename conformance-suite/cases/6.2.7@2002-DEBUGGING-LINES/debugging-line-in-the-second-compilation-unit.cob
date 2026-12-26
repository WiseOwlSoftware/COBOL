      *>--- conformance-case
      *> id: debugging-line-in-the-second-compilation-unit
      *> rules: [2002-SR-6.2.7-p2]
      *> flag: {kind: syntax, at: [2002]}
      *> control: debugging-line-in-the-second-compilation-unit-control
      *> source-format: fixed
      *>---
      *> §2002:6.2.7: "A debugging line is permitted anywhere in a
      *> compilation unit after the SOURCE-COMPUTER paragraph." The
      *> group has two compilation units. The marked debugging line
      *> stands after the paragraph of the first, and before the
      *> paragraph of its own compilation unit. What it holds is a
      *> paragraph in its place, so that nothing else is wrong. Fails
      *> if the paragraph of the first compilation unit serves the
      *> second.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FXSDBG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "FIRST".
           CALL "FXSDBG2".
           STOP RUN.
       END PROGRAM FXSDBG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FXSDBG2.
<<    D OPTIONS. ARITHMETIC IS NATIVE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       P2.
           DISPLAY "SECOND".
           EXIT PROGRAM.
       END PROGRAM FXSDBG2.
