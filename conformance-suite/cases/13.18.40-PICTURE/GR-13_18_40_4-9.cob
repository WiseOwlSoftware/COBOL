      *>--- conformance-case
      *> id: GR-13_18_40_4-9
      *> rules: [GR-13.18.40.4-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.4 GR9 (PICTURE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N-ITEM   PIC N(5) VALUE N"ABCDE".
       01  N-LEN    PIC 99.
       01  N-LEN-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(N-ITEM) TO N-LEN
           MOVE N-LEN TO N-LEN-E
           DISPLAY "LEN=" N-LEN-E
           IF N-ITEM = N"ABCDE"
               DISPLAY "INIT-EQUAL"
           ELSE
               DISPLAY "INIT-DIFF"
           END-IF
           MOVE N"AB" TO N-ITEM
           IF N-ITEM = N"AB   "
               DISPLAY "PADDED"
           ELSE
               DISPLAY "NOT-PADDED"
           END-IF
           STOP RUN.
