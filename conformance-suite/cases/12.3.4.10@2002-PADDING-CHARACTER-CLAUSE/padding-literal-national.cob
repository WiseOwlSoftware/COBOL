      *>--- conformance-case
      *> id: padding-literal-national
      *> rules: [2002-SR-12.3.4.10.2-1]
      *> flag: {kind: syntax, at: [2002]}
      *> control: g2002-padding-literal-numeric-control
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.10.2 SR1: "Literal-1 shall be a one-character
      *> alphanumeric literal." The literal has one character and is
      *> national. The clause is obsolete at 2002, so the control marks
      *> its own. Fails if any nonnumeric literal of one character is
      *> taken.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADNAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "PADNAT.DAT"
               ORGANIZATION IS SEQUENTIAL
<<             PADDING CHARACTER IS N"*".
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
