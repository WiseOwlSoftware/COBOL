      *>--- conformance-case
      *> id: 2002-SR-6_2_4-p6-legal
      *> rules: [2002-SR-6.2.4-p6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2.4 p6 (Fixed-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 6.2.4 p6: national literals may be continued only with a
      *> floating literal continuation indicator; but the test DISPLAYs
      *> WS-LEN, an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NLCONT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAT PIC N(4) VALUE N"AB"-
           "CD".
       01 WS-LEN PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           IF WS-NAT = N"ABCD"
              DISPLAY "CONTINUED OK"
           ELSE
              DISPLAY "CONTINUED BAD"
           END-IF
           MOVE FUNCTION LENGTH(N"WX"-
              "YZ") TO WS-LEN
           IF WS-LEN = 4
              DISPLAY "LENGTH OK"
           ELSE
              DISPLAY "LENGTH BAD"
           END-IF
           STOP RUN.
