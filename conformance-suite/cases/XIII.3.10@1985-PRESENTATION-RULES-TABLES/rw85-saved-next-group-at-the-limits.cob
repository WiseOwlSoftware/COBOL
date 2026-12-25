      *>--- conformance-case
      *> id: rw85-saved-next-group-at-the-limits
      *> rules: [1985-GR-XIII.3.10.8-3, 1985-GR-XIII.3.10.8-4]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.10.8 GR3 b.: after a saved next group integer
      *> "The trial sum is computed by adding the content of
      *> LINE-COUNTER to the integer one and the integers of all but
      *> the first LINE NUMBER clause of the body group."
      *> DA is on line 14, not before its NEXT GROUP integer 13, so
      *> 13 is saved and LINE-COUNTER is FOOTING 18 (GR6 a.). DB does
      *> not fit after line 18. On page 2 LINE-COUNTER is 13 and the
      *> trial sum is 13 + 1 + 1 = 15, not greater than LAST DETAIL
      *> 15: DB is on this page, its first line on line 14, the line
      *> after LINE-COUNTER (GR4 b.), its second line on line 15.
      *> Fails if the integer 3 of its first LINE NUMBER clause is
      *> added: 17 gives page 3.
      *> GR4 b.: "If the value in LINE-COUNTER is equal to or greater
      *> than the line number specified by the FIRST DETAIL phrase of
      *> the PAGE clause, and if no body group has previously been
      *> presented on the page", the first line is the one after
      *> LINE-COUNTER. DC is on line 5, FIRST DETAIL, and its NEXT
      *> GROUP integer 5 is saved. On page 2 LINE-COUNTER is 5, equal
      *> to FIRST DETAIL, so DD is on line 6. Fails if only a greater
      *> value counts: DD is on line 5 then.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607SNG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M607SNG.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R1 R2.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       01  WS-PG   PIC 9.
       01  WS-PG-X REDEFINES WS-PG PIC X.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 5
           LAST DETAIL 15 FOOTING 18.
       01  DA TYPE DE LINE 14 NEXT GROUP 13.
           02  COLUMN 1 PIC X VALUE "A".
       01  DB TYPE DE.
           02  LINE PLUS 3.
               03  COLUMN 1 PIC X VALUE "B".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "B".
       RD  R2 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 5
           LAST DETAIL 15 FOOTING 18.
       01  DC TYPE DE LINE PLUS 1 NEXT GROUP 5.
           02  COLUMN 1 PIC X VALUE "C".
       01  DD TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1 R2.
           GENERATE DA.
           GENERATE DB.
           MOVE PAGE-COUNTER OF R1 TO WS-PG.
           MOVE LINE-COUNTER OF R1 TO WS-LC.
           DISPLAY "DB PAGE " WS-PG-X " LINE " WS-LC-X.
           GENERATE DC.
           GENERATE DD.
           MOVE PAGE-COUNTER OF R2 TO WS-PG.
           MOVE LINE-COUNTER OF R2 TO WS-LC.
           DISPLAY "DD PAGE " WS-PG-X " LINE " WS-LC-X.
           TERMINATE R1 R2.
           CLOSE PRT.
           STOP RUN.
