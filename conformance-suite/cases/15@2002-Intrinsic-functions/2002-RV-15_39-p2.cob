      *>--- conformance-case
      *> id: 2002-RV-15_39-p2
      *> rules: [2002-RV-15.39-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.39 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNINT39.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-TEXT    PIC X(10) VALUE "ABCDEFGHIJ".
       01  WS-SHORT   PIC X(3)  VALUE "XYZ".
       01  WS-N       PIC 9(3)  VALUE ZERO.
       01  WS-M       PIC 9(3)  VALUE ZERO.
       01  WS-N-E PIC ZZ9.
       01  WS-M-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LENGTH (WS-TEXT) TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           COMPUTE WS-M = FUNCTION LENGTH (WS-SHORT) * 2
           MOVE WS-M TO WS-M-E
           DISPLAY WS-M-E
           DISPLAY WS-TEXT (1:FUNCTION LENGTH (WS-SHORT))
           IF FUNCTION LENGTH (WS-TEXT) = 10
               DISPLAY "INTEGER 10"
           ELSE
               DISPLAY "WRONG"
           END-IF
           STOP RUN.
