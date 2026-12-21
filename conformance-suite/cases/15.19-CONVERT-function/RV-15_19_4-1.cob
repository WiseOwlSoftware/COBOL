      *>--- conformance-case
      *> id: RV-15_19_4-1
      *> rules: [RV-15.19.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.19.4 RV1 (CONVERT function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONVANUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC N(3) VALUE N"ABC".
       01 WS-A PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
           MOVE FUNCTION CONVERT(WS-N NATIONAL ANUM) TO WS-A
           DISPLAY WS-A
           IF WS-A = "ABC"
               DISPLAY "ANUM OK"
           ELSE
               DISPLAY "ANUM WRONG"
           END-IF
           IF WS-A = FUNCTION DISPLAY-OF(WS-N)
               DISPLAY "SAME AS DISPLAY-OF"
           ELSE
               DISPLAY "DIFFERS"
           END-IF
           STOP RUN.
