      *>--- conformance-case
      *> id: r85-page-clause-integers-equal
      *> rules: [1985-SR-XIII.3.8.3-2, 1985-SR-XIII.3.8.3-4,
      *>    1985-SR-XIII.3.8.3-5, 1985-SR-XIII.3.8.3-7]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.8.3 SR2: "Integer-1 must not exceed three
      *> significant digits in length." 0020 has four digits and two
      *> significant ones. SR4: integer-3 must be "greater than or equal
      *> to" integer-2; SR5: integer-4 so to integer-3; SR7: integer-1 so
      *> to integer-5. Each pair is equal here: HEADING 5 and FIRST
      *> DETAIL 5, FIRST DETAIL 5 and LAST DETAIL 5, FOOTING 20 and the
      *> page limit 20.
      *> Line 5 is the only line of a detail, so each detail has a page
      *> of its own: DE-1 is on line 5 of page 1, then of page 2. Fails
      *> if one of the equal integers or 0020 is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7EPCE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R7EPCE.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  PG   PIC 9.
       01  PG-X REDEFINES PG PIC X.
       01  LN   PIC 99.
       01  LN-X REDEFINES LN PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 0020 LINES HEADING 5 FIRST DETAIL 5
               LAST DETAIL 5 FOOTING 20.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           MOVE PAGE-COUNTER TO PG.
           MOVE LINE-COUNTER TO LN.
           DISPLAY "FIRST PAGE " PG-X " LINE " LN-X.
           GENERATE DE-1.
           MOVE PAGE-COUNTER TO PG.
           MOVE LINE-COUNTER TO LN.
           DISPLAY "SECOND PAGE " PG-X " LINE " LN-X.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
