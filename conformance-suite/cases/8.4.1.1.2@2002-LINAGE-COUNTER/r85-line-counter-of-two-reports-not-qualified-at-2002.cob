      *>--- conformance-case
      *> id: r85-line-counter-of-two-reports-not-qualified-at-2002
      *> rules: [2002-SR-8.4.1.1.2-7, 2014-SR-8.4.1.1.2-9,
      *>    SR-8.4.2.2.3-9]
      *> requires: [A.4.11]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: r85-line-counter-of-two-reports-not-qualified-control-at-2002
      *>---
      *> §1985:IV.4.3.8.1 SRL2.9: "LINE-COUNTER must be qualified each
      *> time it is referenced in the Procedure Division if more than
      *> one report description entry is specified in the source
      *> program." The first MOVE statement has the qualifier; the
      *> second does not say whose LINE-COUNTER it reads. A compiler
      *> that takes the report of the first reference fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINCNT85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "lincna85.txt".
           SELECT P2 ASSIGN TO "lincnb85.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  P1
           REPORT IS R1.
       FD  P2
           REPORT IS R2.
       WORKING-STORAGE SECTION.
       01  N PIC 99 VALUE 0.
       REPORT SECTION.
       RD  R1
           PAGE LIMIT IS 30 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE N.
       RD  R2
           PAGE LIMIT IS 30 LINES.
       01  D2 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE N.
       PROCEDURE DIVISION.
       M.
           OPEN OUTPUT P1 P2.
           INITIATE R1 R2.
           MOVE LINE-COUNTER OF R1 TO N.
<<         MOVE LINE-COUNTER TO N.
           TERMINATE R1 R2.
           CLOSE P1 P2.
           DISPLAY "OK".
           STOP RUN.
