      *>--- conformance-case
      *> id: r85-report-footing-own-page-above-the-heading
      *> rules: [1985-GR-XIII.3.10.10-1, 1985-SR-XIII.3.8.3-8]
      *> flag: {kind: syntax, at: [85], why: "the clause and what it
      *>    conflicts with are written in the program"}
      *> control: r85-report-footing-own-page-above-the-heading-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.10.10 GR1 b, a report footing with the NEXT PAGE
      *> phrase: "The first line number on which the report footing
      *> report group can be presented, is the line number specified by
      *> the HEADING phrase of the PAGE clause." HEADING is 3 and the
      *> report footing is on line 2 of its page.
      *> The control has it on line 3: after the TERMINATE statement
      *> PAGE-COUNTER is 2 and LINE-COUNTER is 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7H08.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R7ERPT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  PG   PIC 9.
       01  PG-X REDEFINES PG PIC X.
       01  LN   PIC 99.
       01  LN-X REDEFINES LN PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 3 FIRST DETAIL 5
               LAST DETAIL 12 FOOTING 15.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  RF-1 TYPE RF.
<<         02  LINE 2 ON NEXT PAGE.
               03  COLUMN 1 PIC X VALUE "R".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           TERMINATE R1.
           MOVE PAGE-COUNTER TO PG.
           MOVE LINE-COUNTER TO LN.
           DISPLAY "END PAGE " PG-X " LINE " LN-X.
           CLOSE PRT.
           STOP RUN.
