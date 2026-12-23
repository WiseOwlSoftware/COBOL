      *>--- conformance-case
      *> id: 2002-RV-15_40-p2
      *> rules: [2002-RV-15.40-p2, 2014-RV-15.47-p2]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.40 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-R PIC X(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-COMPARE("ABC" "ABC") TO WS-R
           DISPLAY "[" WS-R "]"
           IF FUNCTION LOCALE-COMPARE("ABC" "ABC")(1:1) = "="
               DISPLAY "FIRST CHARACTER ="
           END-IF
           IF FUNCTION LOCALE-COMPARE("ABC" "ABC") = "="
               DISPLAY "ALPHANUMERIC EQUAL"
           END-IF
           STOP RUN.
