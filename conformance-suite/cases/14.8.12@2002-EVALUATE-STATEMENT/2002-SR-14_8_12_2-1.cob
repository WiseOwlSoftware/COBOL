      *>--- conformance-case
      *> id: 2002-SR-14_8_12_2-1
      *> rules: [2002-SR-14.8.12.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.12.2 SR1 (EVALUATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVTHRU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 99 VALUE 5.
       01 WS-M PIC 99 VALUE 12.
       PROCEDURE DIVISION.
       MAIN-PARA.
           EVALUATE WS-N
               WHEN 1 THRU 4
                   DISPLAY "A-LOW"
               WHEN 5 THROUGH 9
                   DISPLAY "A-MID"
               WHEN OTHER
                   DISPLAY "A-HIGH"
           END-EVALUATE
           EVALUATE WS-M
               WHEN 1 THROUGH 10
                   DISPLAY "B-LOW"
               WHEN 11 THRU 20
                   DISPLAY "B-MID"
               WHEN OTHER
                   DISPLAY "B-HIGH"
           END-EVALUATE
           EVALUATE WS-N
               WHEN 6 THROUGH 9
                   DISPLAY "C-WRONG"
               WHEN 0 THRU 5
                   DISPLAY "C-OK"
           END-EVALUATE
           STOP RUN.
