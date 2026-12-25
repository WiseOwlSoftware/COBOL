      *>--- conformance-case
      *> id: pb1029-string-all-literal
      *> rules: [2014-SR-14.9.39.2-2, SR-14.9.43.3-2,
      *>    2002-SR-14.8.39.2-2, 1985-SR-VI.6.25.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb1029-string-all-literal-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.43.3 SR2. Literal-1 of the marked STRING statement
      *> is a figurative constant that begins with the word ALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1029NSA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO WS-A
<<         STRING ALL "A" DELIMITED BY SIZE INTO WS-A
           END-STRING
           DISPLAY WS-A
           STOP RUN.
