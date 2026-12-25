      *>--- conformance-case
      *> id: 2002-SR-8_4_1_1-3
      *> rules: [2002-SR-8.4.1.1-3, 2014-SR-8.4.1.1-3,
      *>    2002-SR-8.10-T1.49]
      *> accept: [2002, 2014]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:8.4.1.1 SR3 (Uniqueness of reference). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 13.16.62.2 SR2: data-name-1 shall not be defined elsewhere in
      *> the source element except as data-name-1 in another VARYING
      *> clause; K is also a WORKING-STORAGE item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARYWIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "VARYRPT".
       DATA DIVISION.
       FILE SECTION.
       FD RPT-FILE
           REPORT IS R1.
       REPORT SECTION.
       RD R1.
       01 DET TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC 9 OCCURS 3 STEP 2
                VARYING K FROM 1 BY 1 SOURCE K.
          05 COLUMN 10 PIC 9 OCCURS 2 STEP 2
                VARYING K FROM 4 BY 1 SOURCE K.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE R1
           GENERATE DET
           TERMINATE R1
           CLOSE RPT-FILE
           DISPLAY "GENERATED"
           STOP RUN.
