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
      *> from the confirmation pass's redraft (WEAK original) by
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
