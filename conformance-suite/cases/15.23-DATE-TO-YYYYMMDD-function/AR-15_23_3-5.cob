      *>--- conformance-case
      *> id: AR-15_23_3-5
      *> rules: [AR-15.23.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.23.3 AR5 (DATE-TO-YYYYMMDD function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.23.3 AR5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DTYMD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-Y PIC 9(4).
       01 WS-A PIC 9(8).
       01 WS-B PIC 9(8).
       01 WS-C PIC 9(8).
       01 WS-D PIC 9(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION CURRENT-DATE (1:4) TO WS-Y
           COMPUTE WS-A = FUNCTION DATE-TO-YYYYMMDD (850315, 50)
           COMPUTE WS-B = FUNCTION DATE-TO-YYYYMMDD (850315, 50, WS-Y)
           IF WS-A = WS-B
               DISPLAY "SAME1"
           ELSE
               DISPLAY "DIFF1"
           END-IF
           COMPUTE WS-C = FUNCTION DATE-TO-YYYYMMDD (101231, 10)
           COMPUTE WS-D = FUNCTION DATE-TO-YYYYMMDD (101231, 10, WS-Y)
           IF WS-C = WS-D
               DISPLAY "SAME2"
           ELSE
               DISPLAY "DIFF2"
           END-IF
           DISPLAY WS-A (3:6)
           DISPLAY WS-C (3:6)
           STOP RUN.
