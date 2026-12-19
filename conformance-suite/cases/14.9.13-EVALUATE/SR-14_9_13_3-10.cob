      *>--- conformance-case
      *> id: SR-14_9_13_3-10
      *> rules: [SR-14.9.13.3-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.13.3 SR10 (EVALUATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9 VALUE 3.
       01 WS-B PIC 9 VALUE 4.
       PROCEDURE DIVISION.
           EVALUATE WS-A
             WHEN 2 DISPLAY "A2"
             WHEN 3 DISPLAY "A3"
             WHEN OTHER DISPLAY "AX"
           END-EVALUATE
           EVALUATE 4
             WHEN WS-A DISPLAY "L3"
             WHEN WS-B DISPLAY "L4"
             WHEN OTHER DISPLAY "LX"
           END-EVALUATE
           EVALUATE WS-A + WS-B
             WHEN 1 THRU 5 DISPLAY "R1"
             WHEN 6 THRU 9 DISPLAY "R2"
             WHEN OTHER DISPLAY "RX"
           END-EVALUATE
           EVALUATE TRUE ALSO WS-A
             WHEN WS-A > WS-B ALSO ANY DISPLAY "C1"
             WHEN WS-A < WS-B ALSO NOT 3 DISPLAY "C2"
             WHEN WS-A < WS-B ALSO 3 DISPLAY "C3"
             WHEN OTHER DISPLAY "CX"
           END-EVALUATE
           STOP RUN.
