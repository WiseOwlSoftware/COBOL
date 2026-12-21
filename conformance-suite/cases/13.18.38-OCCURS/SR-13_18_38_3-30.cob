      *>--- conformance-case
      *> id: SR-13_18_38_3-30
      *> rules: [SR-13.18.38.3-30]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.38.3 SR30 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:13.18.38.3 SR30) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNCAP2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-TAB TYPEDEF.
           05  E PIC X OCCURS DYNAMIC CAPACITY IN TCAP
                   FROM 1 TO 10 INITIALIZED.
       01  G1 TYPE T-TAB.
       01  G2 TYPE T-TAB.
       01  WS-N PIC 9(4).
       PROCEDURE DIVISION.
           MOVE "A" TO E OF G1 (5)
           MOVE "B" TO E OF G2 (2)
           MOVE TCAP OF G1 TO WS-N
           IF WS-N = 5
               DISPLAY "G1 OK"
           ELSE
               DISPLAY "G1 BAD"
           END-IF
           MOVE TCAP OF G2 TO WS-N
           IF WS-N = 2
               DISPLAY "G2 OK"
           ELSE
               DISPLAY "G2 BAD"
           END-IF
           DISPLAY E OF G1 (5)
           DISPLAY E OF G2 (2)
           STOP RUN.
