      *>--- conformance-case
      *> id: 2002-SR-12_3_4_10_2-1
      *> rules: [2002-SR-12.3.4.10.2-1]
      *> flag: {kind: syntax, at: [2002]}
      *> control: 2002-SR-12_3_4_10_2-1-control
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.10.2 SR1 - "Literal-1 shall be a one-character
      *> alphanumeric literal": the literal has two characters. The
      *> clause is obsolete at 2002, so the control marks its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "PADOUT"
               ORGANIZATION IS SEQUENTIAL
<<             PADDING CHARACTER IS "AB".
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
