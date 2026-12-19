      *>--- conformance-case
      *> id: SR-14_9_37_3-4
      *> rules: [SR-14.9.37.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.37.3 SR4 (SEARCH statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHEND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL-DATA VALUE "ABCDE".
          05 TBL-ENT PIC X OCCURS 5 TIMES INDEXED BY IX.
       01 WS-POS PIC 9.
       01  WS-POS-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX TO 1
           SEARCH TBL-ENT
               AT END DISPLAY "NOT FOUND"
               WHEN TBL-ENT (IX) = "C"
                   SET WS-POS TO IX
                   MOVE WS-POS TO WS-POS-E
                   DISPLAY "FOUND " WS-POS-E
           END-SEARCH
           DISPLAY "AFTER SEARCH"
           SET IX TO 1
           SEARCH TBL-ENT
               AT END DISPLAY "NOT FOUND"
               WHEN TBL-ENT (IX) = "Z"
                   DISPLAY "FOUND Z"
           END-SEARCH
           DISPLAY "END"
           STOP RUN.
