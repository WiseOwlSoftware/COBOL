      *>--- conformance-case
      *> id: RV-15_26_4-2
      *> rules: [RV-15.26.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.26.4 RV2 (DISPLAY-OF function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOFSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC N(3) VALUE N"ABC".
       01 WS-X PIC X(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION DISPLAY-OF(WS-N "?") TO WS-X
           DISPLAY WS-X
           IF FUNCTION DISPLAY-OF(WS-N "?") =
              FUNCTION DISPLAY-OF(WS-N)
              DISPLAY "SAME"
           ELSE
              DISPLAY "DIFF"
           END-IF
           STOP RUN.
