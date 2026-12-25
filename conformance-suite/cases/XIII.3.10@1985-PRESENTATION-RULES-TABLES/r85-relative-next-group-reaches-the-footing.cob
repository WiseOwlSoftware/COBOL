      *>--- conformance-case
      *> id: r85-relative-next-group-reaches-the-footing
      *> rules: [1985-GR-XIII.3.10.8-6]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.10.8 GR6 b: "If the sum is equal to or greater than
      *> the line number specified by the FOOTING phrase of the PAGE
      *> clause, then the RWCS places the line number specified by the
      *> FOOTING phrase of the PAGE clause into LINE-COUNTER as the final
      *> LINE-COUNTER setting."
      *> DE-1 is on line 5 and its NEXT GROUP is PLUS 13: the sum is 18,
      *> the FOOTING line. LINE-COUNTER is 18. DE-2 is relative and LAST
      *> DETAIL is 17, so it is on the first detail line of page 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ERNG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R7ERNG.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  PG   PIC 9.
       01  PG-X REDEFINES PG PIC X.
       01  LN   PIC 99.
       01  LN-X REDEFINES LN PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 5
               LAST DETAIL 17 FOOTING 18.
       01  DE-1 TYPE DE LINE PLUS 1 NEXT GROUP PLUS 13.
           02  COLUMN 1 PIC X VALUE "A".
       01  DE-2 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           MOVE PAGE-COUNTER TO PG.
           MOVE LINE-COUNTER TO LN.
           DISPLAY "DE-1 PAGE " PG-X " LINE " LN-X.
           GENERATE DE-2.
           MOVE PAGE-COUNTER TO PG.
           MOVE LINE-COUNTER TO LN.
           DISPLAY "DE-2 PAGE " PG-X " LINE " LN-X.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
