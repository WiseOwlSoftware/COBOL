      *>--- conformance-case
      *> id: GR-13_18_38_4-15
      *> rules: [GR-13.18.38.4-15,
      *>    2014-GR-13.18.38.3-15]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.4 GR15 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL-GRP.
           05  TBL-ENT PIC X(2) OCCURS DYNAMIC CAPACITY IN TBL-CAP
                   FROM 3 TO 10.
       01  WS-D PIC 9(3).
       01  WS-D-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE TBL-CAP TO WS-D
           MOVE WS-D TO WS-D-E
           DISPLAY WS-D-E
           IF TBL-CAP = 3
               DISPLAY "CAP OK"
           ELSE
               DISPLAY "CAP BAD"
           END-IF
           STOP RUN.
