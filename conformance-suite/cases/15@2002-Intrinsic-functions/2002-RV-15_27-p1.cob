      *>--- conformance-case
      *> id: 2002-RV-15_27-p1
      *> rules: [2002-RV-15.27-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.27 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCSTMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A     PIC 9(2) VALUE 99.
       01  WS-B     PIC 9(2) VALUE 0.
       01  WS-NAME  PIC X(7).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-B = WS-A + 1
               ON SIZE ERROR
                   MOVE FUNCTION EXCEPTION-STATEMENT TO WS-NAME
                   DISPLAY WS-NAME
               NOT ON SIZE ERROR
                   DISPLAY "NO SIZE ERROR"
           END-COMPUTE
           STOP RUN.
