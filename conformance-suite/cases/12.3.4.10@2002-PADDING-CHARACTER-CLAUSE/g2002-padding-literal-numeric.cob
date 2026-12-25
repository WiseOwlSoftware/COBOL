      *>--- conformance-case
      *> id: g2002-padding-literal-numeric
      *> rules: [2002-SR-12.3.4.10.2-1]
      *> flag: {kind: syntax, at: [2002]}
      *> control: g2002-padding-literal-numeric-control
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.10.2 SR1 - "Literal-1 shall be a one-character
      *> alphanumeric literal": the literal is numeric. The clause is
      *> obsolete at 2002, so the control marks its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADTESTE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "PADOUT"
               ORGANIZATION IS SEQUENTIAL
<<             PADDING CHARACTER IS 5.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
