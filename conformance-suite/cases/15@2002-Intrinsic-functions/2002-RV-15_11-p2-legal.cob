      *>--- conformance-case
      *> id: 2002-RV-15_11-p2-legal
      *> rules: [2002-RV-15.11-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.11 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-B           PIC 1(4).
       01  WS-C           PIC 1(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION BOOLEAN-OF-INTEGER (5, 4) TO WS-B
           DISPLAY WS-B
           IF WS-B = B"0101"
               DISPLAY "BOOLEAN EQUAL"
           ELSE
               DISPLAY "BOOLEAN NOT EQUAL"
           END-IF
           MOVE FUNCTION BOOLEAN-OF-INTEGER (200, 8) TO WS-C
           DISPLAY WS-C
           STOP RUN.
