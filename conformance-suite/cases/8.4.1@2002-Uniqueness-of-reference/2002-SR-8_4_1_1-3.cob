      *>--- conformance-case
      *> id: 2002-SR-8_4_1_1-3
      *> rules: [2002-SR-8.4.1.1-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.1.1 SR3 (Uniqueness of reference). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK: SR3:
      *> a name is unique 'within the context of a VARYING clause'. The
      *> test declares no other K, so SR1 ('No other name has the
      *> identical spelling') already makes K unique; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARYWIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "VARYRPT".
           SELECT IN-FILE ASSIGN TO "VARYRPT".
       DATA DIVISION.
       FILE SECTION.
       FD RPT-FILE
           REPORT IS R1.
       FD IN-FILE.
       01 IN-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 W-GRP.
          05 K PIC 9 VALUE 7.
       REPORT SECTION.
       RD R1.
       01 DET TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC 9 OCCURS 3 STEP 2
                VARYING K FROM 1 BY 1 SOURCE K.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE R1
           GENERATE DET
           TERMINATE R1
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           READ IN-FILE
           DISPLAY IN-REC
           CLOSE IN-FILE
           STOP RUN.
