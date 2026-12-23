      *>--- conformance-case
      *> id: AR-15_23_3-3
      *> rules: [AR-15.23.3-3, RV-15.23.1-p1, 2014-AR-15.20.2-3,
      *>    2014-FMT-15.20.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.23.3 AR3 (DATE-TO-YYYYMMDD function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DTYDEF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ARG PIC 9(6).
       01 WS-I   PIC 999.
       01 WS-D50 PIC 999 VALUE 0.
       01 WS-D49 PIC 999 VALUE 0.
       01 WS-D51 PIC 999 VALUE 0.
       01  WS-D50-E PIC ZZ9.
       01  WS-D49-E PIC ZZ9.
       01  WS-D51-E PIC ZZ9.
       PROCEDURE DIVISION.
           PERFORM VARYING WS-I FROM 0 BY 1 UNTIL WS-I > 99
             COMPUTE WS-ARG = WS-I * 10000 + 1231
             IF FUNCTION DATE-TO-YYYYMMDD (WS-ARG) NOT =
                FUNCTION DATE-TO-YYYYMMDD (WS-ARG 50)
                ADD 1 TO WS-D50
             END-IF
             IF FUNCTION DATE-TO-YYYYMMDD (WS-ARG) NOT =
                FUNCTION DATE-TO-YYYYMMDD (WS-ARG 49)
                ADD 1 TO WS-D49
             END-IF
             IF FUNCTION DATE-TO-YYYYMMDD (WS-ARG) NOT =
                FUNCTION DATE-TO-YYYYMMDD (WS-ARG 51)
                ADD 1 TO WS-D51
             END-IF
           END-PERFORM
           MOVE WS-D50 TO WS-D50-E
           DISPLAY "D50 " WS-D50-E
           MOVE WS-D49 TO WS-D49-E
           DISPLAY "D49 " WS-D49-E
           MOVE WS-D51 TO WS-D51-E
           DISPLAY "D51 " WS-D51-E
           STOP RUN.
