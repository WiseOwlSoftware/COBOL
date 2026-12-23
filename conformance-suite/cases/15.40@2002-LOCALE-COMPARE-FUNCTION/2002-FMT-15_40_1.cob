      *>--- conformance-case
      *> id: 2002-FMT-15_40_1
      *> rules: [2002-FMT-15.40.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.40.1 (LOCALE-COMPARE function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCMPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       01 WS-B PIC X(5) VALUE "HELLO".
       01 WS-R PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-COMPARE (WS-A WS-B) TO WS-R
           DISPLAY WS-R
           IF FUNCTION LOCALE-COMPARE ("ABC" "ABC") = "="
               DISPLAY "LITERALS EQUAL"
           END-IF
           IF FUNCTION LOCALE-COMPARE (WS-A "HELLO") = "="
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
