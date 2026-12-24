      *>--- conformance-case
      *> id: 2014-GR-13_18_41_3-3-2
      *> rules: [2014-GR-13.18.41.3-3]
      *> accept: [2014]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.41.3 GR3 (PRESENT WHEN clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWG3G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PWG3GOUT".
           SELECT CHK ASSIGN TO "PWG3GOUT".
       DATA DIVISION.
       FILE SECTION.
       FD PRT REPORT IS R.
       FD CHK.
       01 CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01 AMT PIC 9 VALUE 3.
       01 SHOW PIC X VALUE "N".
       01 EOF-SW PIC X VALUE "N".
       01 SEVENS PIC 9 VALUE 0.
       01 THREES PIC 9 VALUE 0.
       01 E1 PIC 9.
       REPORT SECTION.
       RD R CONTROL IS FINAL.
       01 DET TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "D".
       01 TYPE CONTROL FOOTING FINAL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "T".
          05 S1 COLUMN 3 PIC 9 SUM AMT PRESENT WHEN SHOW = "Y".
          05 S2 COLUMN 5 PIC 9 SUM AMT PRESENT WHEN SHOW = "N".
       PROCEDURE DIVISION.
           OPEN OUTPUT PRT
           INITIATE R
           GENERATE DET
           ADD 4 TO S1
           TERMINATE R
           CLOSE PRT
           OPEN INPUT CHK
           PERFORM UNTIL EOF-SW = "Y"
               READ CHK
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END
                       IF CHK-REC = "7" ADD 1 TO SEVENS END-IF
                       IF CHK-REC = "3" ADD 1 TO THREES END-IF
               END-READ
           END-PERFORM
           CLOSE CHK
           DISPLAY "ABSENT SUM " SEVENS " PRESENT SUM " THREES
           STOP RUN.
