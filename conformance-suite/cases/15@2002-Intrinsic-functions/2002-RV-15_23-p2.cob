      *>--- conformance-case
      *> id: 2002-RV-15_23-p2
      *> rules: [2002-RV-15.23-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.23 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(31) VALUE ALL "Z".
       PROCEDURE DIVISION.
           MOVE FUNCTION EXCEPTION-STATEMENT TO WS-TEXT
           IF WS-TEXT = SPACES
               DISPLAY "MOVED SPACES"
           ELSE
               DISPLAY "NOT SPACES"
           END-IF
           IF FUNCTION EXCEPTION-STATEMENT (1:1) = SPACE
               DISPLAY "REFMOD OK"
           ELSE
               DISPLAY "REFMOD BAD"
           END-IF
           IF FUNCTION EXCEPTION-LOCATION (1:1) = SPACE
               DISPLAY "LOCATION OK"
           ELSE
               DISPLAY "LOCATION BAD"
           END-IF
           STOP RUN.
