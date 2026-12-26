      *>--- conformance-case
      *> id: debugging-line-in-the-second-compilation-unit-control
      *> rules: [2002-SR-6.2.7-p2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of
      *> debugging-line-in-the-second-compilation-unit: the debugging
      *> line of the second compilation unit stands after the
      *> SOURCE-COMPUTER paragraph of that unit (§2002:6.2.7).
      *> Neither program has a DEBUGGING MODE clause, so the line is
      *> like a comment line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FXSDBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "FIRST".
           CALL "FXSDBK2".
           STOP RUN.
       END PROGRAM FXSDBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FXSDBK2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
<<    D OBJECT-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       P2.
           DISPLAY "SECOND".
           EXIT PROGRAM.
       END PROGRAM FXSDBK2.
