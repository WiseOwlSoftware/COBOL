      *>--- conformance-case
      *> id: debugging-line-after-source-computer-control
      *> rules: [2002-SR-6.2.7-p2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of pb7450-debugging-line-before-source-computer:
      *> the debugging line stands after the SOURCE-COMPUTER paragraph
      *> (§2002:6.2.7). The program has no DEBUGGING MODE clause, so the
      *> line is like a comment line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7450E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
<<    D OBJECT-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
           DISPLAY "MAIN".
           STOP RUN.
