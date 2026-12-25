      *>--- conformance-case
      *> id: rw85-body-next-group-before-first-detail
      *> rules: [1985-GR-XIII.3.10.8-5]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the integers of the PAGE clause, the LINE NUMBER
      *>    clauses and the NEXT GROUP clauses are in the source"}
      *> control: rw85-body-and-footing-next-group-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.10.8 GR5: the integer of the absolute NEXT GROUP
      *> clause of a body group "must specify a line number that is not
      *> less than that specified in the FIRST DETAIL phrase of the
      *> PAGE clause, and that is not greater than that specified in
      *> the FOOTING phrase of the PAGE clause." FIRST DETAIL is 8, and
      *> the integer is 7. Fails if the marked line is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85RC01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85RC01.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 8
           LAST DETAIL 12 FOOTING 14.
       01  DE-1 TYPE DE LINE PLUS 1
           NEXT GROUP 14.
           02  COLUMN 1 PIC XX VALUE "DE".
       01  DE-2 TYPE DE LINE PLUS 1
<<         NEXT GROUP 7.
           02  COLUMN 1 PIC XX VALUE "D2".
       01  TYPE PF LINE 16
           NEXT GROUP 20.
           02  COLUMN 1 PIC XX VALUE "PF".
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           MOVE LINE-COUNTER TO WS-LC.
           DISPLAY "LINE-COUNTER " WS-LC-X.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
