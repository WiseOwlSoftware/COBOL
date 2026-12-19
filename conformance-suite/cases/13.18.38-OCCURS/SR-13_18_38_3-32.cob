      *>--- conformance-case
      *> id: SR-13_18_38_3-32
      *> rules: [SR-13.18.38.3-32]
      *> accept: {from: 2023}
      *> requires: [A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.38.3 SR32 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.38.3 SR32) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNCAP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELT OCCURS DYNAMIC CAPACITY IN CNT
                   FROM 1 TO 10 PIC X.
       01  WS-N    PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           SET CNT TO 5
           MOVE "B" TO ELT (5)
           DISPLAY ELT (5)
           MOVE CNT TO WS-N
           IF WS-N = 5
               DISPLAY "CAP OK"
           ELSE
               DISPLAY "CAP BAD"
           END-IF
           STOP RUN.
