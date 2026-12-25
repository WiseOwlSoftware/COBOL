      *>--- conformance-case
      *> id: sum-counter-second-addend-with-upon-85
      *> rules: [1985-SR-XIII.3.19.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: sum-counter-second-addend-with-upon-85-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.19.3 SR1: "If the UPON phrase is specified, any
      *> identifiers in the associated SUM clause must not be sum
      *> counters."
      *> The first addend, WS-A, is an item of the Working-Storage
      *> Section; the second, K-SUM, is a sum counter. Fails if only
      *> the first addend of the list is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUM2UP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "SUM2UP.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 99 VALUE 7.
       01  WS-B PIC 99 VALUE 8.
       01  WS-K PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R-1 CONTROLS ARE FINAL WS-K PAGE LIMIT 20.
       01  DET-A TYPE DE LINE PLUS 1.
           02  D-A COLUMN 1 PIC 99 SOURCE WS-A.
       01  TYPE CF WS-K LINE PLUS 1.
           02  K-SUM COLUMN 1 PIC 999 SUM WS-A.
       01  TYPE CF FINAL LINE PLUS 1.
<<         02  COLUMN 1 PIC 999 SUM WS-A K-SUM UPON DET-A.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
