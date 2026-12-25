      *>--- conformance-case
      *> id: pb712-write-before-after-page
      *> rules: [SR-14.9.51.3-17]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: write-before-after-refusal-control
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> ISO 14.9.51.3: "The BEFORE and AFTER phrases shall not both be
      *> specified if the PAGE phrase is specified." The marked line
      *> breaks it: BEFORE and AFTER both stand with PAGE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB712NEG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT L ASSIGN TO "PB712NEGL.dat".
       DATA DIVISION.
       FILE SECTION.
       FD L LINAGE IS 20 LINES.
       01 L-REC PIC X(4).
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT L.
           MOVE "AAAA" TO L-REC.
<<         WRITE L-REC BEFORE AFTER ADVANCING PAGE.
           CLOSE L.
           DISPLAY "OK".
           STOP RUN.
